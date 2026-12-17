import 'dart:js_interop';

import 'package:web/web.dart' as web;

String? readStore(String key) => web.window.localStorage.getItem(key);
void writeStore(String key, String? data) {
  if (data == null) {
    web.window.localStorage.removeItem(key);
  } else {
    web.window.localStorage.setItem(key, data);
  }
}

@JS('metroPickPhoto')
external JSPromise<JSString> _pick();
Future<String> pickPhoto() async => (await _pick().toDart).toDart;
@JS('metroPosition')
external JSPromise<JSArray<JSNumber>> _position();
@JS('metroGeocode')
external JSPromise<JSArray<JSNumber>> _geocode(JSString query);
Future<List<double>> metroPosition() async => (await _position().toDart).toDart.map((n)=>n.toDartDouble).toList();
Future<List<double>> metroGeocode(String query) async => (await _geocode(query.toJS).toDart).toDart.map((n)=>n.toDartDouble).toList();

// Match the browser backdrop to the Flutter surface, including toolbar resize.
void setPageTheme(bool dark) {
  final color = dark ? '#121212' : '#f2f4f8';
  web.document.documentElement?.setAttribute('data-metro-theme', dark ? 'dark' : 'light');
  web.document.querySelector('meta[name="theme-color"]')?.setAttribute('content', color);
}
