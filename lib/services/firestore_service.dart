import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../core/metro_models.dart';
import '../core/report_insights.dart';
import '../firebase_options.dart';
import '../profile/browser_stub.dart'
    if (dart.library.js_interop) '../profile/browser_web.dart' as store;

class FirestoreService {
  static Future<FirebaseApp>? _initialization;
  static String? _guestId;

  static Future<void> initialize() async {
    final init = _initialization ??= Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    try {
      await init.timeout(const Duration(seconds: 12));
    } catch (_) {
      if (identical(init, _initialization)) _initialization = null;
      rethrow;
    }
  }

  Future<CollectionReference<Map<String, dynamic>>> _reports() async {
    await initialize();
    return FirebaseFirestore.instance.collection('reports');
  }

  Future<List<int>> counts() async {
    final reports = await _reports();
    return Future.wait(
      [
        reports,
        reports.where('type', isEqualTo: 'Yoğunluk'),
        reports.where('type', isEqualTo: 'Arıza'),
      ].map((query) async => (await query.count().get()).count ?? 0),
    ).timeout(const Duration(seconds: 12));
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> recent() async* {
    final reports = await _reports();
    yield* reports.orderBy('timestamp', descending: true).limit(50).snapshots();
  }

  /// One timestamp range, no new composite index or 50-report sampling cap.
  Stream<QuerySnapshot<Map<String, dynamic>>> since(DateTime cutoff) async* {
    final reports = await _reports();
    yield* reports.where('timestamp', isGreaterThanOrEqualTo: Timestamp.fromDate(cutoff))
        .orderBy('timestamp', descending: true)
        .snapshots(includeMetadataChanges: true);
  }

  static String _guestIdentifier() {
    if (_guestId != null) return _guestId!;
    const key = 'metro.report.guest.v1';
    try {
      final existing = store.readStore(key);
      if (existing != null && RegExp(r'^guest:[a-f0-9]{32}$').hasMatch(existing)) {
        return _guestId = existing;
      }
    } catch (_) { /* private browsing / storage disabled */ }
    final random = Random.secure();
    final id = 'guest:${List.generate(16, (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0')).join()}';
    try { store.writeStore(key, id); } catch (_) { /* session-only fallback */ }
    return _guestId = id;
  }

  Future<void> send(Station station, String type, String description,
      {ReportDensity? density}) async {
    if (type == 'Yoğunluk' && density == null) {
      throw ArgumentError('Crowding reports require a level.');
    }
    final note = description.trim();
    if (note.length > 250) throw ArgumentError('Description too long.');
    final reports = await _reports();
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final lines = station.lines.where((line) => line != MetroLine.none)
        .map((line) => line.name.toUpperCase()).toList();
    await reports.add({
      // Existing clients continue to read these four fields.
      'station': station.name,
      'type': type,
      'description': note,
      'timestamp': FieldValue.serverTimestamp(),
      'stationId': station.id,
      // A shared platform is a station-level observation, not a guess at a line.
      if (lines.length == 1) 'lineId': lines.single,
      'lineIds': lines,
      'userId': uid ?? _guestIdentifier(),
      if (type == 'Yoğunluk') 'densityLevel': density!.value,
    }).timeout(const Duration(seconds: 15));
  }
}
