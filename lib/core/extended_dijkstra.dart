// lib/core/extended_dijkstra.dart

import 'cost_calculator.dart';
import 'metro_models.dart';

/// Kullanıcının rota tercih modu
enum RoutePreferenceMode {
  /// Algılanan seyahat süresini ve konforu optimize eden standart mod
  fastestPerceived,

  /// Aktarma cezalarını yükselterek tek hatta kalmaya öncelik veren mod
  fewestTransfers,

  /// Yalnızca başlangıç hattındaki duraklara izin veren aktarmasız mod
  noTransfers,
}

/// Dijkstra kuyruğunda tutulan durum düğümü
class _DijkstraState {
  final String stationId;
  final double perceivedCost;
  final double actualMinutes;
  final ConnectionType? lastConnectionType;
  final MetroLine? lastLine;

  const _DijkstraState({
    required this.stationId,
    required this.perceivedCost,
    required this.actualMinutes,
    this.lastConnectionType,
    this.lastLine,
  });
}

/// Sıfır harici paket bağımlılığı için hafif Min-Heap (Öncelik Kuyruğu)
class _PriorityQueue {
  final List<_DijkstraState> _heap = [];

  bool get isNotEmpty => _heap.isNotEmpty;

  void add(_DijkstraState item) {
    _heap.add(item);
    _siftUp(_heap.length - 1);
  }

  _DijkstraState removeFirst() {
    if (_heap.isEmpty) {
      throw StateError('Queue is empty');
    }
    final first = _heap.first;
    final last = _heap.removeLast();
    if (_heap.isNotEmpty) {
      _heap[0] = last;
      _siftDown(0);
    }
    return first;
  }

  void _siftUp(int index) {
    while (index > 0) {
      final parent = (index - 1) >> 1;
      if (_heap[index].perceivedCost >= _heap[parent].perceivedCost) break;
      _swap(index, parent);
      index = parent;
    }
  }

  void _siftDown(int index) {
    final length = _heap.length;
    while (true) {
      var smallest = index;
      final left = (index << 1) + 1;
      final right = left + 1;

      if (left < length &&
          _heap[left].perceivedCost < _heap[smallest].perceivedCost) {
        smallest = left;
      }
      if (right < length &&
          _heap[right].perceivedCost < _heap[smallest].perceivedCost) {
        smallest = right;
      }
      if (smallest == index) break;
      _swap(index, smallest);
      index = smallest;
    }
  }

  void _swap(int i, int j) {
    final temp = _heap[i];
    _heap[i] = _heap[j];
    _heap[j] = temp;
  }
}

/// Genişletilmiş Dijkstra Arama Motoru
class ExtendedDijkstraRouter {
  final Map<String, Station> stations;
  final Map<String, List<Connection>> adjacencyList;
  final CostCalculator costCalculator;

  ExtendedDijkstraRouter({
    required this.stations,
    required this.adjacencyList,
    this.costCalculator = const CostCalculator(),
  });

  /// Başlangıç ve hedef istasyon arasında en ideal rotayı bulur
  RouteResult? findRoute({
    required String startStationId,
    required String targetStationId,
    RoutePreferenceMode mode = RoutePreferenceMode.fastestPerceived,
  }) {
    // 1. Temel Doğrulamalar
    if (stations[startStationId]?.isActive != true ||
        stations[targetStationId]?.isActive != true) {
      return null;
    }

    if (startStationId == targetStationId) {
      return RouteResult(
        startStationId: startStationId,
        targetStationId: targetStationId,
        steps: const [],
        totalActualMinutes: 0.0,
        totalPerceivedCost: 0.0,
        totalDistanceKm: 0.0,
        transferCount: 0,
      );
    }

    // 2. Tabloların ve Kuyruğun Hazırlanması
    final minCost = <String, double>{
      for (final id in stations.keys) id: double.infinity,
    };
    final parentSteps = <String, RouteStep>{};
    final queue = _PriorityQueue();

    minCost[startStationId] = 0.0;
    queue.add(
      _DijkstraState(
        stationId: startStationId,
        perceivedCost: 0.0,
        actualMinutes: 0.0,
      ),
    );

    // 3. Dijkstra Arama Döngüsü
    while (queue.isNotEmpty) {
      final current = queue.removeFirst();

      // Hedefe ulaşıldıysa rotayı geriye doğru topla
      if (current.stationId == targetStationId) {
        return _reconstructRoute(
          startId: startStationId,
          targetId: targetStationId,
          parentSteps: parentSteps,
        );
      }

      // Daha önce daha düşük bir maliyetle işlendiyse atla
      final currentBestCost = minCost[current.stationId] ?? double.infinity;
      if (current.perceivedCost > currentBestCost) {
        continue;
      }

      final neighbors = adjacencyList[current.stationId] ?? <Connection>[];

      for (final connection in neighbors) {
        final targetStation = stations[connection.toStationId];
        if (targetStation == null) continue;

        // FİLTRE 1: Ardışık Yürümeyi Engelleme (walking -> walking engeli)
        if (current.lastConnectionType == ConnectionType.walkingTransfer &&
            connection.type == ConnectionType.walkingTransfer) {
          continue;
        }

        // FİLTRE 2: Aktarmasız Rota Modu Seçildiyse Aktarmaları Engelle
        if (mode == RoutePreferenceMode.noTransfers) {
          if (connection.type != ConnectionType.rail) continue;
          if (current.lastLine != null && connection.line != current.lastLine) {
            continue;
          }
        }

        // Maliyet Hesabı (Algılanan ve Gerçek Süre)
        final cost = costCalculator.calculateEdgeCost(
          connection: connection,
          targetStation: targetStation,
        );

        if (cost.perceivedCost == double.infinity) continue;

        // Mod Cezası: En az aktarmalı mod seçildiyse hat değişimlerine ekstra caydırıcı puan ekle
        double extraModePenalty = 0.0;
        if (mode == RoutePreferenceMode.fewestTransfers &&
            connection.type != ConnectionType.rail) {
          extraModePenalty = 1000.0;
        }

        final newPerceivedCost =
            current.perceivedCost + cost.perceivedCost + extraModePenalty;
        final neighborBestCost =
            minCost[connection.toStationId] ?? double.infinity;

        // Gevşetme (Relaxation): Daha iyi bir yol bulundu mu?
        if (newPerceivedCost < neighborBestCost) {
          minCost[connection.toStationId] = newPerceivedCost;

          final step = RouteStep(
            fromStationId: current.stationId,
            toStationId: connection.toStationId,
            connection: connection,
            actualMinutes: cost.actualMinutes,
            perceivedCost: cost.perceivedCost,
          );
          parentSteps[connection.toStationId] = step;

          queue.add(
            _DijkstraState(
              stationId: connection.toStationId,
              perceivedCost: newPerceivedCost,
              actualMinutes: current.actualMinutes + cost.actualMinutes,
              lastConnectionType: connection.type,
              lastLine: connection.line != MetroLine.none
                  ? connection.line
                  : current.lastLine,
            ),
          );
        }
      }
    }

    // Hedefe ulaşılamadı (yol yok veya arıza nedeniyle kesilmiş)
    return null;
  }

  /// parentSteps haritasından geriye doğru yolu toplayıp RouteResult üretir
  RouteResult _reconstructRoute({
    required String startId,
    required String targetId,
    required Map<String, RouteStep> parentSteps,
  }) {
    final steps = <RouteStep>[];
    String? currentId = targetId;

    double totalActualMinutes = 0.0;
    double totalPerceivedCost = 0.0;
    double totalDistanceKm = 0.0;
    int transferCount = 0;

    while (currentId != null && currentId != startId) {
      final step = parentSteps[currentId];
      if (step == null) break;

      steps.add(step);
      totalActualMinutes += step.actualMinutes;
      totalPerceivedCost += step.perceivedCost;
      totalDistanceKm += step.connection.distanceKm;

      if (step.connection.type != ConnectionType.rail) {
        transferCount++;
      }

      currentId = step.fromStationId;
    }

    final orderedSteps = steps.reversed.toList();

    return RouteResult(
      startStationId: startId,
      targetStationId: targetId,
      steps: orderedSteps,
      totalActualMinutes: totalActualMinutes,
      totalPerceivedCost: totalPerceivedCost,
      totalDistanceKm: totalDistanceKm,
      transferCount: transferCount,
    );
  }
}
