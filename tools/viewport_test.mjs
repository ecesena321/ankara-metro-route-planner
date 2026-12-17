import { createRequire } from 'node:module';
import assert from 'node:assert/strict';
const { measure } = createRequire(import.meta.url)('../web/metro-viewport.js');
const size = (visibleHeight, editing = false, extra = {}) => ({
  width: 402, layoutHeight: 740, visibleWidth: 402,
  visibleHeight, scale: 1, editing, ...extra,
});
let state = measure(null, size(740));
assert.equal(state.height, 740);
state = measure(state, size(820)); // toolbar collapses; layoutHeight is stale
assert.equal(state.height, 820);
assert.equal(state.inset, 0);
state = measure(state, size(740)); // toolbar expands again
assert.equal(state.height, 740);
assert.equal(state.inset, 0);
state = measure(state, size(420, true, {offsetTop: 24}));
assert.equal(state.height, 740);
assert.equal(state.inset, 320);
assert.equal(state.top, 24);
state = measure(state, size(740, false));
assert.equal(state.inset, 0);
assert.equal(state.top, 0);
const zoomed = measure(state, size(300, false, {scale: 2, visibleWidth: 201}));
assert.equal(zoomed, state);
state = measure(state, {width: 740, layoutHeight: 350, visibleWidth: 402, visibleHeight: 740, scale: 1});
assert.equal(state.height, 350);
assert.equal(state.inset, 0);
state = measure(null, size(820, false, {layoutHeight: 900}));
state = measure(state, size(610, false, {layoutHeight: 900}));
assert.equal(state.height, 610); // large toolbar changes without focus are not keyboards
assert.equal(state.inset, 0);
state = measure(state, size(610, false, {offsetTop: 12}));
assert.equal(state.top, 12);
console.log('Viewport regression checks passed: toolbar, keyboard, zoom, rotation.');
