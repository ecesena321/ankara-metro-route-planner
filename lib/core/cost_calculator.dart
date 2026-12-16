// lib/core/cost_calculator.dart

import 'metro_models.dart';

/// Algoritmanın bir adım için hesapladığı ikili süre çıktısı
class CostBreakdown {
  final double perceivedCost; // Dijkstra kuyruğunda kullanılan cezalı maliyet
  final double actualMinutes; // Kullanıcıya gösterilen net gerçek süre

  const CostBreakdown({
    required this.perceivedCost,
    required this.actualMinutes,
  });

  /// Arızalı durumlar için sonsuz maliyet
  static const CostBreakdown unreachable = CostBreakdown(
    perceivedCost: double.infinity,
    actualMinutes: double.infinity,
  );
}

/// Maliyet denklemi parametreleri (Literatür sabitleri)
class CostConfig {
  /// Wardman (2001): Araç içine göre yürümenin psikolojik zorluk katsayısı (+%65)
  final double wardmanWalkMultiplier;

  /// Guo & Wilson (2011): İstasyon içi aktarma baz cezası (eşdeğer dakika)
  final double inStationTransferPenalty;

  /// İstasyon dışı aktarmada turnike/çıkış baz cezası (varsayılan: 0.0)
  final double interStationBasePenalty;

  const CostConfig({
    this.wardmanWalkMultiplier = 1.65,
    this.inStationTransferPenalty = 4.9,
    this.interStationBasePenalty = 0.0,
  });
}

class CostCalculator {
  final CostConfig config;

  const CostCalculator({this.config = const CostConfig()});

  /// İki istasyon arasındaki bir bağlantının maliyetini hesaplar
  CostBreakdown calculateEdgeCost({
    required Connection connection,
    required Station targetStation,
  }) {
    // 1. Arıza Kontrolü: İstasyon veya hat kapalıysa geçişe izin verilmez
    if (!connection.isLineActive || !targetStation.isActive) {
      return CostBreakdown.unreachable;
    }

    switch (connection.type) {
      // DURUM 1: Raylı Metro Seyahati (Duraktan Durağa)
      case ConnectionType.rail:
        final speed = connection.line.commercialSpeedKmh;
        if (speed <= 0) return CostBreakdown.unreachable;

        // Gerçek Seyahat Süresi = (Mesafe / Hız) * 60 dakika
        final realTravelMinutes = (connection.distanceKm / speed) * 60.0;

        // Algılanan Maliyet = Gerçek Süre * Yoğunluk Çarpanı (1.00, 1.16, 1.50, 1.85)
        final perceived = realTravelMinutes * connection.crowding.multiplier;

        return CostBreakdown(
          actualMinutes: realTravelMinutes,
          perceivedCost: perceived,
        );

      // DURUM 2: İstasyon İçi Aktarma (Örn: Kızılay M1 <-> A1)
      case ConnectionType.inStationTransfer:
        // Gerçek süre: Merdiven / tünel yürüme süresi (varsayılan 2.0 - 2.5 dk)
        final realTransferMinutes = connection.fixedWalkingMinutes > 0
            ? connection.fixedWalkingMinutes
            : 2.5;

        // Algılanan Maliyet: Guo & Wilson (4.9 dk) * Peron Yoğunluk Çarpanı
        final perceived =
            config.inStationTransferPenalty *
            targetStation.platformCrowding.multiplier;

        return CostBreakdown(
          actualMinutes: realTransferMinutes,
          perceivedCost: perceived,
        );

      // DURUM 3: İstasyonlar Arası Yürümeli Aktarma (Örn: Maltepe <-> Gar, AKM <-> AKM)
      case ConnectionType.walkingTransfer:
        // Gerçek süre: Sabit yürüme süresi (T_yürüme)
        final realWalkingMinutes = connection.fixedWalkingMinutes;

        // Algılanan Maliyet: (T_yürüme * 1.65) + İstasyon Dışı Baz Ceza
        final perceivedWalking =
            (realWalkingMinutes * config.wardmanWalkMultiplier) +
            config.interStationBasePenalty;

        return CostBreakdown(
          actualMinutes: realWalkingMinutes,
          perceivedCost: perceivedWalking,
        );
    }
  }
}
