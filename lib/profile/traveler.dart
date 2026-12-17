import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../core/metro_models.dart';
import '../core/report_insights.dart';
import '../data/ankara_metro_data.dart';
import '../services/firestore_service.dart';
import 'browser_stub.dart'
    if (dart.library.js_interop) 'browser_web.dart'
    as store;

String turkish(String tr, String en) => tr;
typedef Words = String Function(String tr, String en);

class Journey {
  final String from, to;
  final DateTime time;
  final double km, minutes;
  Journey(this.from, this.to, this.time, this.km, this.minutes);
  factory Journey.fromJson(Map<String, dynamic> m) => Journey(
    m['from'],
    m['to'],
    DateTime.parse(m['time']).toLocal(),
    (m['km'] as num).toDouble(),
    (m['min'] as num).toDouble(),
  );
  factory Journey.fromRoute(RouteResult r) => Journey(
    r.startStationId,
    r.targetStationId,
    DateTime.now(),
    r.totalDistanceKm,
    r.totalActualMinutes,
  );
  Map<String, dynamic> toJson() => {
    'from': from,
    'to': to,
    'time': time.toUtc().toIso8601String(),
    'km': km,
    'min': minutes,
  };
  bool matches(RouteResult r) =>
      from == r.startStationId && to == r.targetStationId;
}

class Traveler extends ChangeNotifier {
  final stations = AnkaraMetroNetwork.build().stations;
  final String? Function(String) _read;
  final void Function(String, String?) _write;
  Traveler({
    String? Function(String)? read,
    void Function(String, String?)? write,
  }) : _read = read ?? store.readStore,
       _write = write ?? store.writeStore {
    _restore();
  }
  User? _user;
  User? get user => _user;
  String get storageKey => 'metro.profile.v1.${_user?.uid ?? "guest"}';
  bool get verified => _user?.emailVerified ?? false;
  bool get signedIn => _user != null;
  String get email => _user?.email ?? _localEmail;
  String get displayName => name.isNotEmpty
      ? name
      : (_user?.displayName?.trim().isNotEmpty == true
            ? _user!.displayName!
            : (signedIn
                  ? text('Metro yolcusu', 'Metro rider')
                  : text('Misafir yolcu', 'Guest rider')));
  String name = '', _localEmail = '', photo = '';
  bool dark = false, english = false, record = true, storageError = false;
  List<Journey> history = [], saved = [];
  Set<String> favorites = {}, muted = {};
  List<String> recentStations = [];

  void rememberStation(String id) {
    if (!stations.containsKey(id)) return;
    recentStations = [id, ...recentStations.where((value) => value != id)].take(5).toList();
    save();
  }
  List<Map<String, String>> reports = [];
  String text(String tr, String en) => english ? en : tr;
  String typeName(String type) => switch (type) {
    'Yoğunluk' => text(type, 'Crowding'),
    'Arıza' => text(type, 'Fault'),
    'Gecikme' => text(type, 'Delay'),
    _ => type,
  };
  String number(double v) =>
      v.toStringAsFixed(1).replaceAll('.', english ? '.' : ',');
  String date(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    final months =
        (english
                ? 'Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec'
                : 'Oca Şub Mar Nis May Haz Tem Ağu Eyl Eki Kas Ara')
            .split(' ');
    return '${d.day} ${months[d.month - 1]} ${d.year} · ${two(d.hour)}:${two(d.minute)}';
  }

  double get distance => history.fold<double>(0, (sum, j) => sum + j.km);
  String station(String id) => stations[id]?.name ?? id;
  bool isSaved(RouteResult route) => saved.any((j) => j.matches(route));
  void toggleSaved(RouteResult route) {
    if (isSaved(route)) {
      saved.removeWhere((j) => j.matches(route));
    } else {
      saved.insert(0, Journey.fromRoute(route));
    }
    save();
  }

  Journey? complete(RouteResult route) {
    if (!record || route.steps.isEmpty) return null;
    final j = Journey.fromRoute(route);
    history.insert(0, j);
    save();
    return j;
  }

  void addReport(String station, String kind, String description, {ReportDensity? density}) {
    reports.insert(0, {
      'station': station,
      'type': kind,
      'description': description,
      if (density != null) 'densityLevel': '${density.value}',
      'time': DateTime.now().toUtc().toIso8601String(),
    });
    save();
  }

  void updateInfo(String fullName, String address, String picture) {
    name = fullName.trim();
    _localEmail = signedIn ? '' : address.trim();
    photo = picture;
    save();
  }

  void toggleFavorite(String id) {
    if (!stations.containsKey(id)) return;
    if (!favorites.add(id)) {
      favorites.remove(id);
    }
    save();
  }

  void _restore() {
    name = _localEmail = photo = '';
    history = [];
    saved = [];
    favorites = {};
    recentStations = [];
    muted = {};
    reports = [];
    dark = english = storageError = false;
    record = true;
    try {
      final m = jsonDecode(_read(storageKey) ?? '{}') as Map<String, dynamic>;
      name = m['name'] ?? '';
      _localEmail = m['email'] ?? '';
      photo = m['photo'] ?? '';
      english = m['en'] == true;
      dark = m['dark'] == true;
      record = m['record'] != false;
      List<Journey> journeys(String key) => (m[key] as List? ?? [])
          .map((e) => Journey.fromJson(e))
          .where(
            (j) => stations.containsKey(j.from) && stations.containsKey(j.to),
          )
          .toList();
      history = journeys('history');
      saved = journeys('saved');
      favorites = Set<String>.from(m['favorites'] ?? [])
          .where(stations.containsKey)
          .toSet();
      recentStations = (m['recentStations'] as List? ?? []).whereType<String>().where(stations.containsKey).toSet().take(5).toList();
      muted = Set<String>.from(m['muted'] ?? []);
      reports = (m['reports'] as List? ?? [])
          .map((r) => Map<String, String>.from(r))
          .toList();
    } catch (_) {
      storageError = true;
    }
  }

  void save() {
    try {
      _write(
        storageKey,
        jsonEncode({
          'name': name,
          'email': _localEmail,
          'photo': photo,
          'dark': dark,
          'en': english,
          'record': record,
          'history': history,
          'saved': saved,
          'favorites': favorites.toList(),
          'recentStations': recentStations,
          'reports': reports,
          'muted': muted.toList(),
        }),
      );
      storageError = false;
    } catch (_) {
      storageError = true;
    }
    notifyListeners();
  }

  void clearLocal() {
    try {
      _write(storageKey, null);
      _restore();
    } catch (_) {
      storageError = true;
    }
    notifyListeners();
  }

  StreamSubscription<User?>? _subscription;
  bool _disposed = false;
  Future<FirebaseAuth> connect() async {
    await FirestoreService.initialize();
    final auth = FirebaseAuth.instance;
    if (!_disposed) {
      _subscription ??= auth.userChanges().listen(_sync, onError: (_) {});
    }
    return auth;
  }

  Future<void> restoreSession() async {
    try {
      await connect();
    } catch (_) {
      /* Rota ve yerel profil çevrimdışı çalışır. */
    }
  }

  void _sync(User? next) {
    if (_disposed) return;
    final changed = _user?.uid != next?.uid;
    _user = next;
    if (changed) {
      _restore();
    }
    notifyListeners();
  }

  Future<void> login(String mail, String password, bool create) async {
    final auth = await connect();
    final credential = create
        ? await auth.createUserWithEmailAndPassword(
            email: mail,
            password: password,
          )
        : await auth.signInWithEmailAndPassword(
            email: mail,
            password: password,
          );
    _sync(credential.user);
  }

  Future<void> refresh() async {
    await _user?.reload();
    _sync(FirebaseAuth.instance.currentUser);
  }

  Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
    _sync(null);
  }

  Future<void> deleteAccount() async {
    final key = storageKey;
    await _user!.delete();
    _sync(null);
    _write(key, null);
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    super.dispose();
  }
}
