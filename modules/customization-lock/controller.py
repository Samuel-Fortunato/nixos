"""Manage temporary write access to one configuration checkout."""

import argparse
import datetime as dt
import os
from pathlib import Path
import pwd
import re
import select
import socket
import struct
import subprocess
import sys
import time

SOCKET = "/run/customization-lock/control"
WAIT_SECONDS = 4 * 60
MAX_MINUTES = 90
WARNINGS = (10, 5)
RETRY_SECONDS = 2


def boottime():
    return time.clock_gettime(time.CLOCK_BOOTTIME)


def log(message):
    print(message, flush=True)


def unescape_mountinfo(field):
    return re.sub(r"\\([0-7]{3})", lambda match: chr(int(match[1], 8)), field)


class Checkout:
    def __init__(self, path, mount):
        self.path = Path(path)
        self.mount = mount

    def inspect(self):
        if not self.path.is_dir() or self.path.resolve() != self.path:
            raise RuntimeError(f"Expected a real directory at {self.path}")
        entries = []
        for line in Path("/proc/self/mountinfo").read_text().splitlines():
            fields = line.split()
            device = fields[2]
            root, target = (Path(unescape_mountinfo(field)) for field in fields[3:5])
            entries.append((device, root, target, set(fields[5].split(","))))

        ancestor = max(
            (entry for entry in entries if entry[2] in self.path.parents),
            key=lambda entry: len(entry[2].parts),
        )
        expected = ancestor[0], ancestor[1] / self.path.relative_to(ancestor[2])
        exact = [entry for entry in entries if entry[2] == self.path]
        if len(exact) > 1 or any(self.path in entry[2].parents for entry in entries):
            raise RuntimeError(f"Unexpected stacked or nested mount at {self.path}")
        if exact and exact[0][:2] != expected:
            raise RuntimeError(f"Unexpected mount source at {self.path}")
        return exact[0][3] if exact else None

    def set_readonly(self, readonly):
        flags = self.inspect()
        if flags is None:
            if not readonly:
                raise RuntimeError("The checkout bind mount is missing")
            self.run_mount("--bind", self.path, self.path)
            flags = self.inspect()
        desired = "ro" if readonly else "rw"
        if desired not in flags:
            preserve = flags & {
                "nosuid", "nodev", "noexec", "noatime", "nodiratime",
                "relatime", "strictatime", "nosymfollow",
            }
            options = ",".join(["remount", "bind", desired, *sorted(preserve)])
            self.run_mount("-o", options, self.path)
        if desired not in (self.inspect() or ()):
            raise RuntimeError(f"Could not verify {desired} on {self.path}")

    def run_mount(self, *args):
        result = subprocess.run(
            [self.mount, *args], capture_output=True, text=True, timeout=3
        )
        if result.returncode:
            raise RuntimeError(result.stderr.strip() or f"mount exited {result.returncode}")


def parse_window(value):
    match = re.fullmatch(r"([01][0-9]|2[0-3]):([0-5][0-9])-([01][0-9]|2[0-4]):([0-5][0-9])", value)
    if not match:
        raise ValueError(f"Invalid authorization window: {value}")
    start_hour, start_minute, end_hour, end_minute = map(int, match.groups())
    start, end = start_hour * 60 + start_minute, end_hour * 60 + end_minute
    if not start < end <= 1440:
        raise ValueError(f"Invalid authorization window: {value}")
    return start, end


def window_end(windows, now, seconds_required):
    local = dt.datetime.fromtimestamp(now)
    minute = local.hour * 60 + local.minute
    midnight = dt.datetime.combine(local.date(), dt.time())
    ends = (
        (midnight + dt.timedelta(minutes=end)).timestamp()
        for start, end in windows if start <= minute < end
    )
    return max((end for end in ends if now + seconds_required <= end), default=None)


class Controller:
    def __init__(self, checkout, windows, notify, now=time.time, elapsed=boottime):
        self.checkout = checkout
        self.windows = windows
        self.notify = notify
        self.now = now
        self.elapsed = elapsed
        self.pending = None
        self.active = None
        self.fault = None
        self.retry_at = 0

    def lock(self):
        self.pending = None
        self.active = None
        try:
            self.checkout.set_readonly(True)
        except (RuntimeError, OSError, subprocess.SubprocessError) as error:
            if self.fault is None:
                self.notify(f"Bloqueio falhou. Fecha os ficheiros abertos para escrita. {error}")
            self.fault = str(error)
            self.retry_at = self.elapsed() + RETRY_SECONDS
            return False
        if self.fault is not None:
            self.notify("Bloqueio reposto.")
        self.fault = None
        return True

    def tick(self):
        elapsed, now = self.elapsed(), self.now()
        if self.fault is not None:
            if elapsed >= self.retry_at:
                self.lock()
            return
        if self.pending is not None:
            start, minutes = self.pending
            if elapsed >= start:
                self.pending = None
                duration = minutes * 60
                if window_end(self.windows, now, duration) is None:
                    self.notify("Pedido cancelado. A sessão já não cabe no horário autorizado.")
                    return
                try:
                    self.checkout.set_readonly(False)
                except (RuntimeError, OSError, subprocess.SubprocessError) as error:
                    self.notify(f"Desbloqueio falhou. {error}")
                    self.lock()
                    return
                warnings = {warning for warning in WARNINGS if warning < minutes}
                self.active = (elapsed + duration, now + duration, warnings)
                self.notify(f"Configuração desbloqueada durante {minutes} min.")
        if self.active is not None:
            end, wall_end, warnings = self.active
            remaining = min(end - elapsed, wall_end - now)
            if remaining <= 0 or window_end(self.windows, now, 0) is None:
                if self.lock():
                    self.notify("Sessão terminada. Configuração bloqueada.")
                return
            due = {warning for warning in warnings if remaining <= warning * 60}
            if due:
                warnings.difference_update(due)
                self.notify(f"Faltam {min(due)} min ou menos. Guarda o trabalho.")

    def timeout(self):
        if self.fault is not None:
            return max(0, self.retry_at - self.elapsed())
        if self.pending is not None or self.active is not None:
            return 1
        return None

    def request(self, command):
        if command == "lock":
            ok = self.lock()
            return ok, "Configuração bloqueada." if ok else self.fault
        self.tick()
        if command == "status":
            if self.fault is not None:
                return False, f"Estado de bloqueio incerto: {self.fault}"
            flags = self.checkout.inspect() or set()
            if self.active is not None and "rw" in flags:
                end, wall_end, _ = self.active
                return True, f"Desbloqueado até {dt.datetime.fromtimestamp(wall_end):%H:%M:%S} (máx. {max(0, int(end - self.elapsed()))} s)."
            if "ro" not in flags:
                return False, "Bloqueio não confirmado pela montagem."
            if self.pending is not None:
                start, minutes = self.pending
                return True, f"Bloqueado. Pedido de {minutes} min abre dentro de {max(0, int(start - self.elapsed()))} s."
            return True, "Configuração bloqueada."
        match = re.fullmatch(r"unlock ([1-9][0-9]?)m", command)
        if not match or int(match[1]) > MAX_MINUTES:
            return False, f"Indica uma duração entre 1m e {MAX_MINUTES}m."
        if self.fault is not None or self.pending is not None or self.active is not None:
            return False, "Já existe um pedido, uma sessão ativa ou uma falha de bloqueio."
        if "ro" not in (self.checkout.inspect() or ()):
            self.lock()
            return False, "O estado da montagem mudou. Verifica-o antes de voltar a pedir."
        minutes = int(match[1])
        if window_end(self.windows, self.now(), WAIT_SECONDS + minutes * 60) is None:
            return False, "A espera e a sessão pedida têm de caber numa janela autorizada."
        self.pending = self.elapsed() + WAIT_SECONDS, minutes
        return True, f"Pedido de {minutes} min aceite. Abertura após 4 min. Usa config-lock para cancelar."


def notifier(args):
    user = pwd.getpwnam(args.user)

    def send(message):
        log(message)
        runtime = f"/run/user/{user.pw_uid}"
        if args.notify and Path(runtime, "bus").exists():
            try:
                # The desktop client runs as the session owner, with no inherited root environment.
                subprocess.Popen(
                    [args.notify, "--app-name=Bloqueio de configuração", "Configuração Linux", message],
                    user=user.pw_uid, group=user.pw_gid, extra_groups=[],
                    env={"XDG_RUNTIME_DIR": runtime,
                         "DBUS_SESSION_BUS_ADDRESS": f"unix:path={runtime}/bus",
                         "LC_ALL": "C.UTF-8"},
                )
            except OSError as error:
                log(f"Falha ao iniciar a notificação: {error}")

    return send


def serve(args, checkout):
    if int(os.environ.get("LISTEN_PID", "0")) != os.getpid() or os.environ.get("LISTEN_FDS") != "1":
        raise RuntimeError("Expected one systemd socket")
    controller = Controller(checkout, list(map(parse_window, args.window)), notifier(args))
    allowed_users = {0, pwd.getpwnam(args.user).pw_uid}
    with socket.socket(fileno=3) as listener:
        while True:
            controller.tick()
            readable, _, _ = select.select([listener], [], [], controller.timeout())
            if not readable:
                continue
            with listener.accept()[0] as connection:
                connection.settimeout(0.25)
                try:
                    credentials = connection.getsockopt(socket.SOL_SOCKET, socket.SO_PEERCRED, 12)
                    _, uid, _ = struct.unpack("3i", credentials)
                    if uid not in allowed_users:
                        continue
                    request = connection.recv(64).decode("ascii")
                    ok, message = controller.request(request)
                except (RuntimeError, OSError, UnicodeError, subprocess.SubprocessError) as error:
                    ok, message = False, str(error)
                try:
                    connection.sendall(f"{int(ok)} {message}".encode())
                except OSError:
                    pass


def client(action, arguments):
    if (action == "unlock" and len(arguments) != 1) or (action != "unlock" and arguments):
        raise RuntimeError(f"Uso: config-{action}" + (" DURAÇÃO (ex.: 30m)" if action == "unlock" else ""))
    with socket.socket(socket.AF_UNIX, socket.SOCK_SEQPACKET) as connection:
        connection.settimeout(6)
        connection.connect(SOCKET)
        connection.sendall(" ".join([action, *arguments]).encode("ascii"))
        status, _, message = connection.recv(4096).decode().partition(" ")
        if status not in {"0", "1"}:
            raise RuntimeError("Resposta inválida do serviço de bloqueio.")
        print(message, file=sys.stdout if status == "1" else sys.stderr)
        return int(status != "1")


def main():
    if len(sys.argv) >= 2 and sys.argv[1] in {"lock", "unlock", "status"}:
        return client(sys.argv[1], sys.argv[2:])
    parser = argparse.ArgumentParser()
    parser.add_argument("action", choices=["serve", "ensure-locked"])
    parser.add_argument("--path", required=True)
    parser.add_argument("--mount", required=True)
    parser.add_argument("--user")
    parser.add_argument("--notify")
    parser.add_argument("--window", action="append", default=[])
    args = parser.parse_args()
    checkout = Checkout(args.path, args.mount)
    if args.action == "ensure-locked":
        checkout.set_readonly(True)
    else:
        serve(args, checkout)
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (RuntimeError, ValueError, OSError, subprocess.SubprocessError) as error:
        print(error, file=sys.stderr)
        sys.exit(1)
