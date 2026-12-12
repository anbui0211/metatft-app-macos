// Landing page behaviour: EN/VI switch, latest-release download link, copy button.
(function () {
  'use strict';

  var REPO = 'anbui0211/metatft-app-macos';
  var LANG_KEY = 'metatft-site-lang';
  var VI = window.VI_TRANSLATIONS || {};
  // Strings that are not in the HTML markup; the rest of English is read from the page itself.
  var EN_EXTRA = {
    'meta.title': document.title,
    'install.copied': 'Copied',
    'shot.alt': document.getElementById('hero-shot').alt,
  };
  var english = {}; // data-i18n key -> original English markup, captured once
  var current = 'en';
  var dmg = null; // { url, label } of the latest release DMG, once loaded

  function str(key) {
    if (current === 'vi' && VI[key]) return VI[key];
    return EN_EXTRA[key] || english[key] || '';
  }

  // Local storage can be blocked (private mode, disabled site data); the page works without it.
  function readStoredLang() {
    try { return localStorage.getItem(LANG_KEY); } catch (e) { return null; }
  }
  function storeLang(lang) {
    try { localStorage.setItem(LANG_KEY, lang); } catch (e) { /* ignore */ }
  }

  function initialLang() {
    var fromUrl = new URLSearchParams(location.search).get('lang');
    if (fromUrl === 'vi' || fromUrl === 'en') return fromUrl;
    return readStoredLang() === 'vi' ? 'vi' : 'en';
  }

  function applyLang(lang) {
    current = lang;
    document.querySelectorAll('[data-i18n]').forEach(function (el) {
      var key = el.getAttribute('data-i18n');
      if (!(key in english)) english[key] = el.innerHTML;
      el.innerHTML = str(key);
    });
    document.documentElement.lang = lang;
    document.title = str('meta.title');
    var shot = document.getElementById('hero-shot');
    shot.src = 'assets/screenshot-comps-' + lang + '.webp';
    shot.alt = str('shot.alt');
    document.querySelectorAll('[data-lang]').forEach(function (b) {
      b.setAttribute('aria-pressed', String(b.getAttribute('data-lang') === lang));
    });
    var url = new URL(location.href);
    if (lang === 'vi') url.searchParams.set('lang', 'vi'); else url.searchParams.delete('lang');
    history.replaceState(null, '', url);
    applyDownload(); // translated markup recreates the in-text download links
  }

  function applyDownload() {
    if (!dmg) return;
    document.getElementById('download').href = dmg.url;
    document.getElementById('download-meta').textContent = dmg.label;
    document.querySelectorAll('.dl-link').forEach(function (a) { a.href = dmg.url; });
  }

  // Asset names carry the version (MetaTFT-v1.0.0-macos-arm64.dmg), so ask the API for the
  // latest one. On any failure the links keep pointing at the latest release page.
  function loadLatestRelease() {
    fetch('https://api.github.com/repos/' + REPO + '/releases/latest', { headers: { Accept: 'application/vnd.github+json' } })
      .then(function (r) { if (!r.ok) throw new Error('HTTP ' + r.status); return r.json(); })
      .then(function (rel) {
        var asset = (rel.assets || []).find(function (a) { return /\.dmg$/i.test(a.name); });
        if (!asset) return;
        var mb = Math.round(asset.size / 1048576);
        dmg = { url: asset.browser_download_url, label: rel.tag_name + (mb ? ' · ' + mb + ' MB' : '') };
        applyDownload();
      })
      .catch(function () { /* keep fallback links */ });
  }

  function setupCopy() {
    var btn = document.getElementById('copy');
    btn.addEventListener('click', function () {
      var text = document.getElementById('curl-cmd').textContent;
      var done = function () {
        btn.textContent = str('install.copied');
        setTimeout(function () { btn.textContent = str('install.copy'); }, 1600);
      };
      if (navigator.clipboard && navigator.clipboard.writeText) {
        navigator.clipboard.writeText(text).then(done, function () { selectCommand(); });
      } else {
        selectCommand();
      }
    });
  }

  // Fallback when the clipboard API is unavailable: select the command so the user can press ⌘C.
  function selectCommand() {
    var range = document.createRange();
    range.selectNodeContents(document.getElementById('curl-cmd'));
    var sel = window.getSelection();
    sel.removeAllRanges();
    sel.addRange(range);
  }

  document.querySelectorAll('[data-lang]').forEach(function (b) {
    b.addEventListener('click', function () {
      var lang = b.getAttribute('data-lang');
      storeLang(lang);
      applyLang(lang);
    });
  });
  setupCopy();
  applyLang(initialLang());
  loadLatestRelease();
})();
