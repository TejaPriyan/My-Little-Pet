(function () {
  var id = 'G-07LV67J78V';
  var host = location.hostname;
  if (!host || host === 'localhost' || host === '127.0.0.1' || host === '[::1]') return;

  var ua = navigator.userAgent || '';
  var isBot =
    navigator.webdriver === true ||
    window.__playwright ||
    window.__pw_manual ||
    window._phantom ||
    window.callPhantom ||
    window.__nightmare ||
    document.__selenium_unwrapped ||
    document.__webdriver_evaluate ||
    /HeadlessChrome|PhantomJS|Playwright|Puppeteer|Selenium|Googlebot|Bingbot|BingPreview|YandexBot|DuckDuckBot|Baiduspider|Bytespider|GPTBot|ClaudeBot|OAI-SearchBot|PerplexityBot|Meta-ExternalAgent|Amazonbot|Applebot|AhrefsBot|SemrushBot|MJ12bot|DotBot|DataForSeoBot|PetalBot|Lighthouse|PageSpeed|GTmetrix|Pingdom|UptimeRobot|Prerender|facebookexternalhit|Twitterbot|Discordbot|Slackbot|WhatsApp/i.test(ua);

  if (isBot) return;

  function boot() {
    window.dataLayer = window.dataLayer || [];
    function gtag() { window.dataLayer.push(arguments); }
    window.gtag = gtag;

    gtag('js', new Date());
    gtag('set', 'allow_google_signals', false);
    gtag('set', 'allow_ad_personalization_signals', false);
    gtag('config', id, { anonymize_ip: true });

    document.addEventListener('click', function (event) {
      var link = event.target && event.target.closest ? event.target.closest('a[href]') : null;
      if (!link) return;
      var href = link.getAttribute('href') || '';
      var dl = link.getAttribute('data-download') || '';

      if (dl === 'microsoft-store' || href.indexOf('apps.microsoft.com/detail/9PD69QVBF32D') !== -1) {
        gtag('event', 'microsoft_store_click', {
          event_category: 'download',
          event_label: link.textContent.trim().slice(0, 60),
          link_url: href
        });
      } else if (dl === 'plus-windows' || href.indexOf('tejapriyan.itch.io/mylittlepet') !== -1) {
        gtag('event', 'itch_download_click', {
          event_category: 'download',
          event_label: link.textContent.trim().slice(0, 60),
          link_url: href
        });
      } else if (dl === 'mobile-room' || href === 'app/' || href === './app/') {
        gtag('event', 'mobile_room_open', {
          event_category: 'engagement',
          event_label: link.textContent.trim().slice(0, 60)
        });
      } else if (href.indexOf('buymeacoffee.com/tejapriyan') !== -1) {
        gtag('event', 'support_coffee_click', {
          event_category: 'support',
          link_url: href
        });
      }
    });
  }

  if (document.prerendering) {
    document.addEventListener('prerenderingchange', boot, { once: true });
  } else {
    boot();
  }
})();
