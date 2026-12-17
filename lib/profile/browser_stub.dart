String? readStore(String key) => null;
void writeStore(String key, String? data) {}
Future<String> pickPhoto() async => '';
Future<List<double>> metroPosition() async => throw UnsupportedError('Web location only');
Future<List<double>> metroGeocode(String query) async => throw UnsupportedError('Web search only');

void setPageTheme(bool dark) {}
