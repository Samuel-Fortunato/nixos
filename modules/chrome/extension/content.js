(() => {
  // Google account, mail and other services are intentionally excluded.
  const google = location.hostname !== "web.whatsapp.com";
  if (google && !["/", "/search", "/webhp", "/imghp"].includes(location.pathname)) return;

  const roles = ["surface", "text", "panel", "accent", "onAccent", "error"];
  function rgb(hex) {
    return hex.slice(1).match(/../g).map(x => parseInt(x, 16));
  }
  function mix(a, b, ratio) {
    return "#" + rgb(a).map((v, i) => Math.round(v * (1-ratio) + rgb(b)[i] * ratio).toString(16).padStart(2, "0")).join("");
  }
  function apply(palette) {
    if (!palette || !roles.every(role => /^#[0-9a-f]{6}$/i.test(palette[role]))) return;
    const root = document.documentElement;
    if (!root) return;
    const colors = {
      ...palette,
      muted: mix(palette.surface, palette.text, 0.72),
      border: mix(palette.surface, palette.text, 0.22),
      highlight: mix(palette.panel, palette.text, 0.10),
      bubble: mix(palette.panel, palette.accent, 0.18),
      link: palette.accent,
    };
    for (const [role, color] of Object.entries(colors)) {
      root.style.setProperty("--noctalia-" + role, color);
      root.style.setProperty("--noctalia-" + role + "-rgb", rgb(color).join(", "));
    }
    const [r, g, b] = rgb(palette.surface);
    root.dataset.noctaliaWeb = (0.2126*r + 0.7152*g + 0.0722*b < 128) ? "dark" : "light";
  }
  function connect() {
    try {
      const port = chrome.runtime.connect({name: "palette"});
      port.onMessage.addListener(apply);
      port.onDisconnect.addListener(() => {
        if (chrome.runtime.lastError) console.debug(chrome.runtime.lastError.message);
        setTimeout(connect, 5000);
      });
    } catch {
      // Extension was disabled/reloaded; a page reload will reconnect.
    }
  }
  connect();
})();
