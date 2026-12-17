{{flutter_js}}
{{flutter_build_config}}

// The landing page at "/" never starts Flutter, so it stays light.
// landing/route.js sets the view before this runs; see web/index.html.
if (document.documentElement.dataset.view !== 'landing') {
  _flutter.loader.load({
    serviceWorkerSettings: {
      serviceWorkerVersion: {{flutter_service_worker_version}},
    },
  });
}
