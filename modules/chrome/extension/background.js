// One native connection shared by all supported website tabs and PWAs.
const clients = new Set();
let native = null;
let palette = null;
let retry = null;

function connect() {
  if (native || retry || !clients.size) return;
  const port = chrome.runtime.connectNative("local.noctalia.web_theme");
  native = port;
  port.onMessage.addListener(message => {
    palette = message;
    for (const client of clients) client.postMessage(message);
  });
  port.onDisconnect.addListener(() => {
    if (native !== port) return;
    native = null;
    if (chrome.runtime.lastError) console.debug(chrome.runtime.lastError.message);
    if (clients.size) retry = setTimeout(() => {
      retry = null;
      connect();
    }, 5000);
  });
}

chrome.runtime.onConnect.addListener(client => {
  if (client.name !== "palette") return;
  clients.add(client);
  if (palette) client.postMessage(palette);
  client.onDisconnect.addListener(() => {
    clients.delete(client);
    if (!clients.size) {
      clearTimeout(retry);
      retry = null;
      const port = native;
      native = null;
      if (port) port.disconnect();
      palette = null;
    }
  });
  connect();
});
