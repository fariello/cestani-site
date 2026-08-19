/**
 * Cestani Marketing & Gateway Interaction Handler
 */
document.addEventListener('DOMContentLoaded', () => {
  // --- Non-production environment marker (JS FALLBACK) ------------------------
  // There is ONE marketing page (index.html) and it is exactly what ships to
  // production. The AUTHORITATIVE "you are on dev/test" banner is injected
  // server-side by the dev/test nginx block (id="env-banner-server"), which
  // works without JavaScript and can never appear on production.
  //
  // This block is only a FALLBACK for the case where nginx sub_filter is not
  // active (e.g. local file preview). It is idempotent and defers entirely to
  // the server banner when present.
  (function markNonProdEnvironment() {
    // If the authoritative server-side banner already exists, do nothing.
    if (document.getElementById('env-banner-server')) return;
    if (document.getElementById('env-banner-js')) return; // already injected

    const host = window.location.hostname;
    let env = null;
    if (host.startsWith('dev.') || host.startsWith('app-dev.')) env = 'DEV';
    else if (host.startsWith('test.') || host.startsWith('app-test.')) env = 'TEST';
    else if (host === 'localhost' || host === '127.0.0.1' || host === '') env = 'LOCAL';
    if (!env) return; // production (or any unrecognized host): render nothing

    document.documentElement.setAttribute('data-env', env.toLowerCase());

    // Keep non-prod out of search indexes even though it serves the prod page.
    if (!document.querySelector('meta[name="robots"]')) {
      const robots = document.createElement('meta');
      robots.name = 'robots';
      robots.content = 'noindex, nofollow, noarchive, nosnippet';
      document.head.appendChild(robots);
    }

    const isTest = env === 'TEST';
    const banner = document.createElement('div');
    banner.id = 'env-banner-js';
    banner.setAttribute('role', 'status');
    banner.style.cssText =
      'position:sticky;top:0;z-index:2147483647;padding:8px 12px;text-align:center;' +
      'font:700 14px/1.4 -apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,Arial,sans-serif;' +
      'border-bottom:2px solid #00244B;' +
      (isTest ? 'background:#1F8266;color:#FFFFFF;' : 'background:#E6A52F;color:#00244B;');
    banner.textContent = '\u26A0 ' + env + ' \u2014 ' + host + ' \u00b7 NOT PRODUCTION';
    document.body.insertBefore(banner, document.body.firstChild);
  })();

  const tokenForm = document.getElementById('quick-token-form');
  const tokenInput = document.getElementById('quick-token-input');
  
  // --- Environment-aware app portal --------------------------------------------
  // The marketing pages hardcode links to https://app.cestani.com (production).
  // On the dev/test/local hosts we rewrite every app-portal link (and the token
  // form target) to the matching app tier, so the SAME page serves prod, dev,
  // and test correctly without maintaining separate copies.
  function appBaseUrl() {
    const host = window.location.hostname;
    if (host.startsWith('dev.') || host.startsWith('app-dev.')) return 'https://app-dev.cestani.com';
    if (host.startsWith('test.') || host.startsWith('app-test.')) return 'https://app-test.cestani.com';
    if (host === 'localhost' || host === '127.0.0.1' || host === '') return 'http://localhost:4002';
    return 'https://app.cestani.com';
  }

  (function rewriteAppPortalLinks() {
    const base = appBaseUrl();
    if (base === 'https://app.cestani.com') return; // production: links already correct
    document.querySelectorAll('a[href^="https://app.cestani.com"]').forEach((a) => {
      a.href = a.getAttribute('href').replace('https://app.cestani.com', base);
    });
  })();

  if (tokenForm && tokenInput) {
    tokenForm.addEventListener('submit', (e) => {
      e.preventDefault();
      const token = tokenInput.value.trim();
      if (!token) {
        tokenInput.focus();
        return;
      }

      // Redirect to the generic single-use link-code entry (survey, poll, ballot,
      // or evaluation) on the app tier matching the current environment.
      window.location.href = `${appBaseUrl()}/r/${encodeURIComponent(token)}`;
    });
  }
});
