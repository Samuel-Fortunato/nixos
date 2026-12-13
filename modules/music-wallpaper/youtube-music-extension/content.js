// The service worker reads only the current media session, not browser history.
function refreshArtwork() {
    chrome.runtime.sendMessage({ type: "refresh-artwork" }).catch(() => {});
}
refreshArtwork();
setInterval(refreshArtwork, 2000);
