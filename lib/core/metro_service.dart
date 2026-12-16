// metro_service.dart

import '../data/ankara_metro_data.dart';
import 'extended_dijkstra.dart';
import 'metro_models.dart';

class MetroService {
  late final Map<String, Station> _stations;
  late final Map<String, List<Connection>> _adjacencyList;
  late ExtendedDijkstraRouter _router;

  MetroService() {
    // Başlangıçta tüm resmi Ankara ağını kur
    final network = AnkaraMetroNetwork.build();
    _stations = network.stations;
    _adjacencyList = network.adjacencyList;
    _rebuildRouter();
  }

  void _rebuildRouter() {
    _router = ExtendedDijkstraRouter(
      stations: _stations,
      adjacencyList: _adjacencyList,
    );
  }

  // =========================================================================
  // 1. ASYA'NIN MODÜLÜ İÇİN: ARIZA VE BAKIM YÖNETİMİ
  // =========================================================================

  /// Bir istasyonu tamamen arızalı/kapalı yapar veya tekrar açar
  void setStationActive(String stationId, bool isActive) {
    final station = _stations[stationId];
    if (station == null) return;

    _stations[stationId] = station.copyWith(isActive: isActive);
    _rebuildRouter();
  }

  /// İki durak arasındaki hattı veya yürüyüş yolunu kapatır/açar
  void setConnectionActive(
    String fromStationId,
    String toStationId,
    bool isActive,
  ) {
    _updateEdge(
      fromStationId,
      toStationId,
      (conn) => Connection(
        fromStationId: conn.fromStationId,
        toStationId: conn.toStationId,
        type: conn.type,
        line: conn.line,
        distanceKm: conn.distanceKm,
        fixedWalkingMinutes: conn.fixedWalkingMinutes,
        crowding: conn.crowding,
        isLineActive: isActive,
      ),
    );
    // Çift yönlü olarak karşı tarafı da güncelle
    _updateEdge(
      toStationId,
      fromStationId,
      (conn) => Connection(
        fromStationId: conn.fromStationId,
        toStationId: conn.toStationId,
        type: conn.type,
        line: conn.line,
        distanceKm: conn.distanceKm,
        fixedWalkingMinutes: conn.fixedWalkingMinutes,
        crowding: conn.crowding,
        isLineActive: isActive,
      ),
    );
    _rebuildRouter();
  }

  // =========================================================================
  // 2. ASYA'NIN MODÜLÜ İÇİN: YOĞUNLUK BİLDİRİMLERİ
  // =========================================================================

  /// Bir istasyonun peron yoğunluğunu günceller
  void setStationCrowding(String stationId, CrowdingLevel level) {
    final station = _stations[stationId];
    if (station == null) return;

    _stations[stationId] = station.copyWith(platformCrowding: level);
    _rebuildRouter();
  }

  /// İki durak arasındaki trenin yoğunluğunu günceller
  void setConnectionCrowding(
    String fromStationId,
    String toStationId,
    CrowdingLevel level,
  ) {
    _updateEdge(
      fromStationId,
      toStationId,
      (conn) => Connection(
        fromStationId: conn.fromStationId,
        toStationId: conn.toStationId,
        type: conn.type,
        line: conn.line,
        distanceKm: conn.distanceKm,
        fixedWalkingMinutes: conn.fixedWalkingMinutes,
        crowding: level,
        isLineActive: conn.isLineActive,
      ),
    );
    _rebuildRouter();
  }

  // =========================================================================
  // 3. ZELİHA'NIN (UI) MODÜLÜ İÇİN: ROTA BULMA
  // =========================================================================

  /// İki istasyon arasında rota arar
  RouteResult? findRoute({
    required String startStationId,
    required String targetStationId,
    RoutePreferenceMode mode = RoutePreferenceMode.fastestPerceived,
  }) {
    return _router.findRoute(
      startStationId: startStationId,
      targetStationId: targetStationId,
      mode: mode,
    );
  }

  /// Tüm istasyonların listesini döndürür (Arayüzde dropdown doldurmak için)
  List<Station> getAllStations() => _stations.values.toList();

  void _updateEdge(
    String from,
    String to,
    Connection Function(Connection) updater,
  ) {
    final edges = _adjacencyList[from];
    if (edges == null) return;
    for (int i = 0; i < edges.length; i++) {
      if (edges[i].toStationId == to) {
        edges[i] = updater(edges[i]);
      }
    }
  }
}
