/* Flutter 3.47 iOS full-page dimensions use documentElement.clientHeight.
 * A dedicated host lets the engine's ResizeObserver follow the visible area.
 * Keep the canvas height during text editing and report the keyboard inset
 * separately; do not confuse toolbar changes or pinch zoom with a keyboard. */
(function () {
  'use strict';
  function measure(previous, {width, layoutHeight, visibleWidth, visibleHeight, scale, offsetTop = 0, editing = false}) {
    if (scale < .98 || scale > 1.02) return previous;
    const valid = Math.abs(visibleWidth - width) <= 3 && visibleHeight > 0;
    const height = valid ? visibleHeight : layoutHeight;
    const rotated = !previous || Math.abs(previous.width - width) > 3;
    const baseline = rotated ? height : Math.max(previous.normalHeight, height);
    const gap = baseline - height;
    const keyboard = valid && !rotated && gap > Math.max(105, baseline * .17) && (editing || (previous.keyboard && gap > 180));
    return {
      width, normalHeight: keyboard ? baseline : height,
      height: keyboard ? baseline : height,
      keyboard, inset: keyboard ? Math.max(0, gap) : 0,
      top: Math.max(0, offsetTop),
    };
  }
  // Node-only export for deterministic regression tests.
  if (typeof module !== 'undefined' && module.exports) module.exports = {measure};
  if (typeof window === 'undefined') return;
  const ios = /iPad|iPhone|iPod/.test(navigator.userAgent) ||
    (navigator.platform === 'MacIntel' && navigator.maxTouchPoints > 1);
  const viewport = window.visualViewport;
  const host = document.getElementById('metro-flutter-host');
  const probe = document.getElementById('metro-safe-probe');
  if (!ios || !viewport || !host || !probe || !window.ResizeObserver) return;
  host.hidden = false;
  host.dataset.active = 'true';
  let previous = null, frame = 0, last = '';
  function isEditing() {
    let el = document.activeElement;
    while (el && el.shadowRoot && el.shadowRoot.activeElement) el = el.shadowRoot.activeElement;
    return Boolean(el && (el.matches('input:not([type=file]), textarea, [contenteditable=true]') || el.isContentEditable));
  }
  function update() {
    frame = 0;
    const root = document.documentElement;
    const width = root.clientWidth;
    const layoutHeight = root.clientHeight;
    if (width <= 0 || layoutHeight <= 0) return;
    const state = measure(previous, {
      width, layoutHeight, visibleWidth: viewport.width, visibleHeight: viewport.height,
      scale: viewport.scale, offsetTop: viewport.offsetTop, editing: isEditing(),
    });
    if (!state) return;
    previous = state;
    host.style.height = `${Math.round(state.height)}px`;
    host.style.top = `${Math.round(state.top)}px`;
    host.style.width = `${Math.round(state.width)}px`;
    root.style.setProperty('--metro-height', `${Math.round(state.height)}px`);
    const css = getComputedStyle(probe);
    const safe = ['Top', 'Right', 'Bottom', 'Left'].map(side => Math.max(0, parseFloat(css['padding' + side]) || 0));
    const metrics = [...safe, Math.round(state.inset)];
    const key = metrics.join(',');
    if (key !== last) {
      last = key;
      host.dataset.insets = key;
      window.dispatchEvent(new Event('metro-viewport-change'));
    }
  }
  function schedule() {
    if (!frame) frame = requestAnimationFrame(update);
  }
  viewport.addEventListener('resize', schedule, {passive: true});
  viewport.addEventListener('scroll', schedule, {passive: true});
  window.addEventListener('resize', schedule, {passive: true});
  window.addEventListener('orientationchange', schedule, {passive: true});
  window.addEventListener('pageshow', schedule);
  document.addEventListener('focusin', schedule);
  document.addEventListener('focusout', () => { schedule(); setTimeout(schedule, 350); });
  document.addEventListener('visibilitychange', schedule);
  window.addEventListener('orientationchange', () => setTimeout(schedule, 350));
  update();
}());
