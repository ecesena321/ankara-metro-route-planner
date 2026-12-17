import 'metro_models.dart';

/// Public, three-level observations. Separate from routing cost multipliers.
enum ReportDensity {
  low(1), medium(2), high(3);

  const ReportDensity(this.value);
  final int value;

  static ReportDensity? parse(Object? value) {
    for (final level in values) {
      if (value == level.value) return level;
    }
    return null;
  }

  String label(bool english) => switch (this) {
    low => english ? 'Low' : 'Düşük',
    medium => english ? 'Medium' : 'Orta',
    high => english ? 'High' : 'Yüksek',
  };
}

class ReportObservation {
  const ReportObservation({required this.id, required this.stationId,
    required this.type, required this.description, required this.time,
    this.density, this.userId});

  final String id, stationId, type, description;
  final DateTime time;
  final ReportDensity? density;
  final String? userId;

  /// Match legacy names only when the match is unique. Never guess a line.
  static ReportObservation? decode(String id, Map<String, dynamic> data,
      DateTime? timestamp, Map<String, Station> stations) {
    if (timestamp == null) return null;
    String? stationId;
    final explicit = data['stationId'];
    if (explicit is String && explicit.isNotEmpty) {
      if (!stations.containsKey(explicit)) return null;
      stationId = explicit;
    } else {
      final name = data['station'];
      if (name is! String) return null;
      final matches = stations.values.where((s) => s.name == name).toList();
      if (matches.length != 1) return null;
      stationId = matches.single.id;
    }
    final kind = data['type'];
    if (kind is! String) return null;
    final user = data['userId'];
    final note = data['description'];
    return ReportObservation(id: id, stationId: stationId, type: kind,
      description: note is String ? note.trim() : '', time: timestamp,
      density: kind == 'Yoğunluk' ? ReportDensity.parse(data['densityLevel']) : null,
      userId: user is String && user.isNotEmpty ? user : null);
  }

  String get voter => userId == null ? 'legacy:$id' : 'user:$userId';
}

class StationDensity {
  const StationDensity(this.station, this.count, this.average);
  final Station station;
  final int count;
  final double? average;
  ReportDensity? get level => average == null ? null :
      ReportDensity.values[(average!.round() - 1).clamp(0, 2).toInt()];
}

/// Only committed, recent observations count. A rider contributes their latest
/// valid observation per station. Newer observations have a larger weight.
class ReportInsights {
  static const liveWindow = Duration(minutes: 30);

  static List<ReportObservation> inWindow(Iterable<ReportObservation> reports,
      DateTime now, Duration window, Set<String> stationIds) {
    final cutoff = now.subtract(window);
    return reports.where((r) => stationIds.contains(r.stationId) &&
        !r.time.isBefore(cutoff) && !r.time.isAfter(now)).toList()
      ..sort((a, b) {
        final order = b.time.compareTo(a.time);
        return order == 0 ? b.id.compareTo(a.id) : order;
      });
  }

  static List<ReportObservation> votes(Iterable<ReportObservation> reports) {
    final sorted = reports.where((r) => r.density != null).toList()
      ..sort((a, b) {
        final order = b.time.compareTo(a.time);
        return order == 0 ? b.id.compareTo(a.id) : order;
      });
    final seen = <(String, String)>{};
    return sorted.where((r) => seen.add((r.stationId, r.voter))).toList();
  }

  static List<StationDensity> byStation(List<Station> stations,
      Iterable<ReportObservation> reports, DateTime now) {
    final grouped = <String, List<ReportObservation>>{};
    for (final r in votes(inWindow(reports, now, liveWindow,
        stations.map((s) => s.id).toSet()))) {
      (grouped[r.stationId] ??= []).add(r);
    }
    return stations.map((s) {
      final list = grouped[s.id] ?? const <ReportObservation>[];
      double weightSum = 0, weighted = 0;
      for (final r in list) {
        final age = now.difference(r.time).inSeconds / liveWindow.inSeconds;
        final weight = 1.0 - 0.5 * age;
        weightSum += weight;
        weighted += weight * r.density!.value;
      }
      return StationDensity(s, list.length, list.isEmpty ? null : weighted / weightSum);
    }).toList();
  }
}
