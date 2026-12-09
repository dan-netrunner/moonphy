(() => {
  // Never pollute production GA4 metrics while previewing on localhost.
  const host = window.location.hostname;
  if (host === 'localhost' || host === '127.0.0.1' || host === '0.0.0.0') {
    return;
  }

  const GA_ID = 'G-S3QB824CNH';
  const GTAG_SRC = `https://www.googletagmanager.com/gtag/js?id=${GA_ID}`;
  let loaded = false;

  window.dataLayer = window.dataLayer || [];
  function gtag() {
    window.dataLayer.push(arguments);
  }
  window.gtag = window.gtag || gtag;

  window.gtag('js', new Date());
  window.gtag('config', GA_ID, {
    anonymize_ip: true,
    transport_type: 'beacon',
    content_group: 'moonphy',
    cookie_domain: 'auto',
  });

  function loadGtag() {
    if (loaded) return;
    loaded = true;
    for (const evt of triggerEvents) {
      window.removeEventListener(evt, loadGtag);
    }
    document.removeEventListener('visibilitychange', onVisibilityChange);
    const s = document.createElement('script');
    s.async = true;
    s.src = GTAG_SRC;
    document.head.appendChild(s);
  }

  function onVisibilityChange() {
    if (document.visibilityState === 'hidden') loadGtag();
  }

  // Defer gtag.js download/evaluation until real user interaction or tab hide
  // so initial FCP/LCP/TBT remain completely unblocked (same pattern as netdan.dev).
  const triggerEvents = ['scroll', 'pointerdown', 'keydown', 'touchstart'];
  for (const evt of triggerEvents) {
    window.addEventListener(evt, loadGtag, { once: true, passive: true });
  }
  document.addEventListener('visibilitychange', onVisibilityChange, { passive: true });
})();
