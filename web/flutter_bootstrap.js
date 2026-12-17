{{flutter_js}}
{{flutter_build_config}}

// Keep the normal Flutter embedding on desktop/Android; only iOS receives the
// visual-viewport host. The single implicit Flutter view and runApp are retained.
const metroHost = document.getElementById('metro-flutter-host');
_flutter.loader.load({
  config: metroHost && metroHost.dataset.active === 'true'
    ? {hostElement: metroHost}
    : {},
});
