const host = "org.noctalia.music_artwork";
const sent = new Map();

chrome.runtime.onMessage.addListener((message, sender) => {
    if (message.type !== "refresh-artwork" || !sender.tab?.id ||
        !sender.url?.startsWith("https://music.youtube.com/")) return;
    refresh(sender.tab.id).catch(error => console.debug("Artwork bridge:", error));
});

chrome.tabs.onRemoved.addListener(tabId => sent.delete(tabId));

async function refresh(tabId) {
    const [{ result }] = await chrome.scripting.executeScript({
        target: { tabId },
        world: "MAIN",
        func: () => {
            const metadata = navigator.mediaSession?.metadata;
            const media = document.querySelector("video, audio");
            if (!metadata?.title || !media || media.paused || media.ended) return null;
            const urls = metadata.artwork.map(image => image.src);
            // The player bar can expose a larger album image than Media Session.
            const image = document.querySelector("ytmusic-player-bar img.image");
            if (image?.currentSrc) urls.push(image.currentSrc);
            return { title: metadata.title, artist: metadata.artist, urls: [...new Set(urls)] };
        }
    });
    if (!result?.urls.length) return;
    const value = JSON.stringify(result);
    const previous = sent.get(tabId);
    if (previous?.value === value && Date.now() - previous.time < 10000) return;
    // Update before awaiting so overlapping polls do not spawn duplicate hosts.
    sent.set(tabId, { value, time: Date.now() });
    try {
        const response = await chrome.runtime.sendNativeMessage(host, result);
        if (!response?.ok) throw new Error("Native host rejected artwork");
    } catch (error) {
        sent.delete(tabId);
        throw error;
    }
}
