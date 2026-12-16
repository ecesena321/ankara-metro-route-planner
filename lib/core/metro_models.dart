// metro_models.dart

/// 1. İstasyonlar arası bağlantı türleri
enum ConnectionType {
  /// Aynı hat üzerinde iki durak arası standart metro sürüşü
  rail,

  /// Aynı bina/kompleks içinde hat değişimi (Örn: Kızılay M1 <-> Ankaray)
  inStationTransfer,

  /// İki farklı istasyon binası arasında sokak/tünel yürüyüşü (Örn: Maltepe <-> Gar, AKM <-> AKM)
  walkingTransfer,
}

/// 2. Ankara metro hatları ve EGO resmi ticari hızları (km/saat)
enum MetroLine {
  m1('M1 Kızılay-Batıkent', 38.0),
  m2('M2 Kızılay-Koru', 40.0),
  m3('M3 Batıkent-Törekent', 40.0),
  m4('M4 Kızılay-Keçiören', 40.0),
  a1('A1 Ankaray (AŞTİ-Dikimevi)', 37.0),
  none('Yürüme / Aktarma', 0.0);

  final String displayName;
  final double commercialSpeedKmh;

  const MetroLine(this.displayName, this.commercialSpeedKmh);
}

/// 3. Literatür tabanlı 4 kademeli yoğunluk çarpanları
enum CrowdingLevel {
  low(1.00, 'Boş / Rahat (Oturacak yer var)'),
  medium(1.16, 'Orta (Koltuklar dolu, ayakta rahat)'),
  high(1.50, 'Yoğun (Ayakta kalabalık)'),
  extreme(1.85, 'Çok Yoğun (Sıkışık / Binmek güç)');

  final double multiplier;
  final String label;

  const CrowdingLevel(this.multiplier, this.label);
}

/// 4. Graf Düğümü: Metro İstasyonu
class Station {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final List<MetroLine> lines;
  final bool isActive;
  final CrowdingLevel platformCrowding;

  const Station({
    required this.id,
    required this.name,
    this.latitude = 0.0,
    this.longitude = 0.0,
    this.lines = const [],
    this.isActive = true,
    this.platformCrowding = CrowdingLevel.low,
  });

  Station copyWith({bool? isActive, CrowdingLevel? platformCrowding}) {
    return Station(
      id: id,
      name: name,
      latitude: latitude,
      longitude: longitude,
      lines: lines,
      isActive: isActive ?? this.isActive,
      platformCrowding: platformCrowding ?? this.platformCrowding,
    );
  }
}

/// 5. Graf Kenarı: İki istasyon arası bağlantı
class Connection {
  final String fromStationId;
  final String toStationId;
  final ConnectionType type;
  final MetroLine line;
  final double distanceKm;
  final double fixedWalkingMinutes;
  final CrowdingLevel crowding;
  final bool isLineActive;

  const Connection({
    required this.fromStationId,
    required this.toStationId,
    required this.type,
    this.line = MetroLine.none,
    this.distanceKm = 0.0,
    this.fixedWalkingMinutes = 0.0,
    this.crowding = CrowdingLevel.low,
    this.isLineActive = true,
  });
}

/// 6. Rota Üzerindeki Tekil Bir Adım
class RouteStep {
  final String fromStationId;
  final String toStationId;
  final Connection connection;
  final double actualMinutes;
  final double perceivedCost;

  const RouteStep({
    required this.fromStationId,
    required this.toStationId,
    required this.connection,
    required this.actualMinutes,
    required this.perceivedCost,
  });
}

/// 7. Algoritmanın Döndürdüğü Nihai Rota Çıktısı
class RouteResult {
  final String startStationId;
  final String targetStationId;
  final List<RouteStep> steps;
  final double totalActualMinutes;
  final double totalPerceivedCost;
  final double totalDistanceKm;
  final int transferCount;

  const RouteResult({
    required this.startStationId,
    required this.targetStationId,
    required this.steps,
    required this.totalActualMinutes,
    required this.totalPerceivedCost,
    required this.totalDistanceKm,
    required this.transferCount,
  });
}
