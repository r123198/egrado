// Decides, before anything is drawn, whether this visit shows the landing
// page or starts the teacher web app. Plain script (not a module) so it runs
// synchronously in <head>; tested in test/web/landing.test.mjs.
(function () {
  function egradoViewFor(pathname, hash) {
    var isRoot = pathname === '/' || pathname === '/index.html';
    // Older links into the app used hash routes ("#/home"); any other hash
    // ("#get-app", "#pricing") is a place on the landing page.
    var isAppHash = !!hash && hash.indexOf('#/') === 0;
    return isRoot && !isAppHash ? 'landing' : 'app';
  }

  globalThis.egradoViewFor = egradoViewFor;

  if (typeof document !== 'undefined') {
    document.documentElement.dataset.view = egradoViewFor(location.pathname, location.hash);
  }
})();
