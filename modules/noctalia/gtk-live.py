"""Apply Noctalia's palette through GTK's reloadable named themes."""
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path


def write_if_changed(path, content):
    path.parent.mkdir(parents=True, exist_ok=True)
    if path.exists() and path.read_text() == content:
        return
    if path.is_symlink():
        raise RuntimeError(f"Refusing to overwrite managed symlink: {path}")
    with tempfile.NamedTemporaryFile(mode="w", dir=path.parent, delete=False) as f:
        f.write(content)
        temporary = Path(f.name)
    try:
        temporary.chmod(0o644)
        temporary.replace(path)
    finally:
        temporary.unlink(missing_ok=True)


def update_user_css(directory, version):
    # Noctalia regenerates GTK themes on wallpaper/color changes. Keep the
    # Zathura blur import in GTK4 gtk.css so the effect survives those updates.
    # GTK3 does not support this GTK4 backdrop-filter rule.
    user_css = directory / "gtk.css"
    user = user_css.read_text() if user_css.exists() else ""
    # Remove old managed imports before prepending them again: avoids duplicates
    # across theme updates while preserving unrelated user-defined CSS.
    user = re.sub(
        r'^\s*@import\s+url\("(?:noctalia(?:-live)?|zathura-blur)\.css"\);[ \t]*\n?',
        "", user, flags=re.M,
    )
    if version == "4.0":
        # Libadwaita still needs the GTK4 user CSS; GTK3 must not retain
        # a higher-priority, cached copy of the palette.
        imports = '@import url("noctalia-live.css");\n'
        if (directory / "zathura-blur.css").is_file():
            imports += '@import url("zathura-blur.css");\n'
        user = imports + user
    write_if_changed(user_css, user)


def apply(base, mode):
    if mode not in ("light", "dark"):
        raise ValueError(f"Invalid theme mode: {mode}")
    home = Path.home()
    config = Path(os.environ.get("XDG_CONFIG_HOME") or home / ".config")
    data = Path(os.environ.get("XDG_DATA_HOME") or home / ".local/share")
    key = "/org/gnome/desktop/interface/gtk-theme"
    current = subprocess.check_output(["dconf", "read", key], text=True).strip().strip("'")
    suffix = "-dark" if mode == "dark" else ""
    names = [f"Noctalia-A{suffix}", f"Noctalia-B{suffix}"]
    target = names[1] if current == names[0] else names[0]
    base = base / "share/themes" / ("adw-gtk3" + suffix)
    styles = {}
    for version in ("3.0", "4.0"):
        directory = config / f"gtk-{version}"
        palette = directory / "noctalia-live.css"
        # Community GTK extensions may not have been generated yet.
        extensions = directory / "noctalia-extensions.css"
        if not extensions.exists():
            write_if_changed(extensions, "/* No Noctalia GTK extensions enabled. */\n")
        # Inline the palette to make it part of the reloadable theme and
        # resolve its relative extension import against the original directory.
        text = palette.read_text().replace(
            '@import url("noctalia-extensions.css");',
            f'@import url("{extensions.as_uri()}");',
        )
        styles[version] = f'@import url("{(base / f"gtk-{version}" / "gtk.css").as_uri()}");\n' + text
        update_user_css(directory, version)
    def theme_matches(name):
        theme = data / "themes" / name
        return all(
            (theme / f"gtk-{v}" / variant).is_file()
            and (theme / f"gtk-{v}" / variant).read_text() == css
            for v, css in styles.items()
            for variant in ("gtk.css", "gtk-dark.css")
        )
    if current in names and theme_matches(current):
        return
    theme = data / "themes" / target
    for v, css in styles.items():
        for variant in ("gtk.css", "gtk-dark.css"):
            write_if_changed(theme / f"gtk-{v}" / variant, css)
    write_if_changed(theme / "index.theme", f"[X-GNOME-Metatheme]\nName={target}\nType=X-GNOME-Metatheme\nGtkTheme={target}\n")
    subprocess.run(["dconf", "write", key, repr(target)], check=True)
    print(f"Applied GTK theme {target}")


if __name__ == "__main__":
    apply(Path(sys.argv[1]), sys.argv[2])
