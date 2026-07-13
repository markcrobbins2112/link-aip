// Normalize URLs to prevent minor mismatches (like trailing slashes or hash anchors)
function normalizeUrl(urlStr) {
  try {
    const url = new URL(urlStr);
    // Remove trailing slash from the path name and clear hash fragments
    let path = url.pathname.replace(/\/$/, "");
    return `${url.protocol}//${url.hostname}${url.port ? ':' + url.port : ''}${path}${url.search}`;
  } catch (e) {
    return urlStr;
  }
}

chrome.tabs.onUpdated.addListener((tabId, changeInfo, tab) => {
  // Only execute when the URL has finished loading or updating
  if (changeInfo.url) {
    const targetUrl = normalizeUrl(changeInfo.url);

    // Skip special browser management internal pages
    if (targetUrl.startsWith('edge://') || targetUrl.startsWith('chrome://')) {
      return;
    }

    // Query all open tabs across all browser windows
    chrome.tabs.query({}, (tabs) => {
      for (let existingTab of tabs) {
        // Ensure we aren't comparing the tab against itself
        if (existingTab.id !== tabId && normalizeUrl(existingTab.url) === targetUrl) {
          
          // 1. Focus the window housing the original tab
          chrome.windows.update(existingTab.windowId, { focused: true });
          
          // 2. Activate/Highlight the original tab
          chrome.tabs.update(existingTab.id, { active: true });
          
          // 3. Destructively close the newly opened duplicate tab
          chrome.tabs.remove(tabId);
          break;
        }
      }
    });
  }
});
