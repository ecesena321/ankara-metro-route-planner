// lib/data/ankara_metro_data.dart

import '../core/metro_models.dart';

class AnkaraMetroNetwork {
  final Map<String, Station> stations;
  final Map<String, List<Connection>> adjacencyList;

  AnkaraMetroNetwork({required this.stations, required this.adjacencyList});

  /// Ankara'nın tüm resmi metro ağını eksiksiz kurup döndürür
  static AnkaraMetroNetwork build() {
    final stations = <String, Station>{};
    final adjacencyList = <String, List<Connection>>{};

    // Yardımcı: İstasyon Ekle
    void addStation(
      String id,
      String name,
      double lat,
      double lng,
      List<MetroLine> lines,
    ) {
      stations[id] = Station(
        id: id,
        name: name,
        latitude: lat,
        longitude: lng,
        lines: lines,
      );
    }

    // Yardımcı: Çift Yönlü Kenar Ekle
    void addEdge({
      required String from,
      required String to,
      required ConnectionType type,
      MetroLine line = MetroLine.none,
      double distanceKm = 0.0,
      double fixedWalkingMinutes = 0.0,
    }) {
      adjacencyList
          .putIfAbsent(from, () => [])
          .add(
            Connection(
              fromStationId: from,
              toStationId: to,
              type: type,
              line: line,
              distanceKm: distanceKm,
              fixedWalkingMinutes: fixedWalkingMinutes,
            ),
          );
      adjacencyList
          .putIfAbsent(to, () => [])
          .add(
            Connection(
              fromStationId: to,
              toStationId: from,
              type: type,
              line: line,
              distanceKm: distanceKm,
              fixedWalkingMinutes: fixedWalkingMinutes,
            ),
          );
    }

    // =========================================================================
    // 1. A1 ANKARAY (AŞTİ - DİKİMEVİ) - 11 İstasyon, 8.5 km
    // =========================================================================
    addStation('a1_asti', 'AŞTİ', 39.9168, 32.8130, [MetroLine.a1]);
    addStation('a1_emek', 'Emek', 39.9192, 32.8198, [MetroLine.a1]);
    addStation('a1_bahcelievler', 'Bahçelievler', 39.9231, 32.8256, [
      MetroLine.a1,
    ]);
    addStation('a1_besevler', 'Beşevler', 39.9292, 32.8335, [MetroLine.a1]);
    addStation('a1_anadolu', 'Anadolu (Tandoğan)', 39.9365, 32.8407, [
      MetroLine.a1,
    ]);
    addStation('a1_maltepe', 'Maltepe', 39.9324, 32.8465, [MetroLine.a1]);
    addStation('a1_demirtepe', 'Demirtepe', 39.9268, 32.8504, [MetroLine.a1]);
    addStation('a1_kizilay', '15 Temmuz Kızılay (A1)', 39.9211, 32.8541, [
      MetroLine.a1,
    ]);
    addStation('a1_kolej', 'Kolej', 39.9234, 32.8631, [MetroLine.a1]);
    addStation('a1_kurtulus', 'Kurtuluş', 39.9281, 32.8702, [MetroLine.a1]);
    addStation('a1_dikimevi', 'Dikimevi', 39.9332, 32.8781, [MetroLine.a1]);

    final ankaraySeq = [
      'a1_asti',
      'a1_emek',
      'a1_bahcelievler',
      'a1_besevler',
      'a1_anadolu',
      'a1_maltepe',
      'a1_demirtepe',
      'a1_kizilay',
      'a1_kolej',
      'a1_kurtulus',
      'a1_dikimevi',
    ];
    final ankarayDists = [
      0.85,
      0.75,
      0.90,
      0.95,
      0.80,
      0.75,
      0.70,
      0.90,
      0.85,
      1.05,
    ];
    for (int i = 0; i < ankaraySeq.length - 1; i++) {
      addEdge(
        from: ankaraySeq[i],
        to: ankaraySeq[i + 1],
        type: ConnectionType.rail,
        line: MetroLine.a1,
        distanceKm: ankarayDists[i],
      );
    }

    // =========================================================================
    // 2. M2 ÇAYYOLU METROSU (KORU - KIZILAY) - 11 İstasyon, 16.6 km
    // =========================================================================
    addStation('m2_koru', 'Koru', 39.8856, 32.6985, [MetroLine.m2]);
    addStation('m2_cayyolu', 'Çayyolu', 39.8921, 32.7092, [MetroLine.m2]);
    addStation('m2_umitkoy', 'Ümitköy', 39.8995, 32.7238, [MetroLine.m2]);
    addStation('m2_beytepe', 'Beytepe', 39.9056, 32.7482, [MetroLine.m2]);
    addStation(
      'm2_koy_hizmetleri',
      'Tarım Bakanlığı / Danıştay',
      39.9092,
      32.7661,
      [MetroLine.m2],
    );
    addStation('m2_bilkent', 'Bilkent', 39.9102, 32.7798, [MetroLine.m2]);
    addStation('m2_odtu', 'ODTÜ', 39.9118, 32.7981, [MetroLine.m2]);
    addStation('m2_mta', 'MTA', 39.9125, 32.8105, [MetroLine.m2]);
    addStation('m2_sogutozu', 'Söğütözü', 39.9135, 32.8198, [MetroLine.m2]);
    addStation('m2_milli_kutuphane', 'Milli Kütüphane', 39.9172, 32.8335, [
      MetroLine.m2,
    ]);
    addStation('m2_necatibey', 'Necatibey', 39.9189, 32.8465, [MetroLine.m2]);
    addStation('m1_m2_kizilay', '15 Temmuz Kızılay (M1-M2)', 39.9208, 32.8540, [
      MetroLine.m1,
      MetroLine.m2,
    ]);

    final m2Seq = [
      'm2_koru',
      'm2_cayyolu',
      'm2_umitkoy',
      'm2_beytepe',
      'm2_koy_hizmetleri',
      'm2_bilkent',
      'm2_odtu',
      'm2_mta',
      'm2_sogutozu',
      'm2_milli_kutuphane',
      'm2_necatibey',
      'm1_m2_kizilay',
    ];
    final m2Dists = [
      1.25,
      1.45,
      2.20,
      1.70,
      1.35,
      1.75,
      1.15,
      1.10,
      1.40,
      1.35,
      0.90,
    ];
    for (int i = 0; i < m2Seq.length - 1; i++) {
      addEdge(
        from: m2Seq[i],
        to: m2Seq[i + 1],
        type: ConnectionType.rail,
        line: MetroLine.m2,
        distanceKm: m2Dists[i],
      );
    }

    // =========================================================================
    // 3. M1 BATIKENT METROSU (KIZILAY - BATIKENT) - 12 İstasyon, 14.7 km
    // Not: M2 ve M1 Kızılay'da birleşiktir, trenler aktarmasız devam eder!
    // =========================================================================
    addStation('m1_sihhiye', 'Sıhhiye', 39.9298, 32.8552, [MetroLine.m1]);
    addStation('m1_ulus', 'Ulus', 39.9412, 32.8545, [MetroLine.m1]);
    addStation('m1_akm', 'AKM (M1 Peronu)', 39.9478, 32.8435, [MetroLine.m1]);
    addStation('m1_akkopru', 'Akköprü', 39.9535, 32.8321, [MetroLine.m1]);
    addStation('m1_ivedik', 'İvedik', 39.9592, 32.8210, [MetroLine.m1]);
    addStation('m1_yenimahalle', 'Yenimahalle', 39.9658, 32.8095, [
      MetroLine.m1,
    ]);
    addStation('m1_demetevler', 'Demetevler', 39.9689, 32.7981, [MetroLine.m1]);
    addStation('m1_hastane', 'Hastane', 39.9715, 32.7865, [MetroLine.m1]);
    addStation('m1_macunkoy', 'Macunköy', 39.9745, 32.7712, [MetroLine.m1]);
    addStation('m1_ostim', 'Ostim', 39.9768, 32.7535, [MetroLine.m1]);
    addStation('m1_m3_batikent', 'Batıkent (M1-M3)', 39.9752, 32.7385, [
      MetroLine.m1,
      MetroLine.m3,
    ]);

    final m1Seq = [
      'm1_m2_kizilay',
      'm1_sihhiye',
      'm1_ulus',
      'm1_akm',
      'm1_akkopru',
      'm1_ivedik',
      'm1_yenimahalle',
      'm1_demetevler',
      'm1_hastane',
      'm1_macunkoy',
      'm1_ostim',
      'm1_m3_batikent',
    ];
    final m1Dists = [
      1.05,
      1.30,
      1.35,
      1.15,
      1.20,
      1.25,
      1.10,
      1.15,
      1.45,
      1.65,
      1.55,
    ];
    for (int i = 0; i < m1Seq.length - 1; i++) {
      addEdge(
        from: m1Seq[i],
        to: m1Seq[i + 1],
        type: ConnectionType.rail,
        line: MetroLine.m1,
        distanceKm: m1Dists[i],
      );
    }

    // =========================================================================
    // 4. M3 TÖREKENT METROSU (BATIKENT - OSB TÖREKENT) - 11 İstasyon, 15.4 km
    // =========================================================================
    addStation('m3_bati_merkez', 'Batı Merkez', 39.9765, 32.7265, [
      MetroLine.m3,
    ]);
    addStation('m3_mesa', 'Mesa', 39.9821, 32.7121, [MetroLine.m3]);
    addStation('m3_botanik', 'Botanik', 39.9875, 32.6995, [MetroLine.m3]);
    addStation('m3_istanbul_yolu', 'İstanbul Yolu', 39.9925, 32.6845, [
      MetroLine.m3,
    ]);
    addStation('m3_eryaman_1_2', 'Eryaman 1-2', 39.9985, 32.6685, [
      MetroLine.m3,
    ]);
    addStation('m3_eryaman_5', 'Eryaman 5', 40.0056, 32.6495, [MetroLine.m3]);
    addStation('m3_devlet_mah', 'Devlet Mahallesi', 40.0125, 32.6315, [
      MetroLine.m3,
    ]);
    addStation('m3_harikalar', 'Harikalar Diyarı', 40.0195, 32.6125, [
      MetroLine.m3,
    ]);
    addStation('m3_fatih', 'Fatih', 40.0256, 32.5955, [MetroLine.m3]);
    addStation('m3_gop', 'GOP', 40.0315, 32.5785, [MetroLine.m3]);
    addStation('m3_torekent', 'OSB Törekent', 40.0385, 32.5615, [MetroLine.m3]);

    final m3Seq = [
      'm1_m3_batikent',
      'm3_bati_merkez',
      'm3_mesa',
      'm3_botanik',
      'm3_istanbul_yolu',
      'm3_eryaman_1_2',
      'm3_eryaman_5',
      'm3_devlet_mah',
      'm3_harikalar',
      'm3_fatih',
      'm3_gop',
      'm3_torekent',
    ];
    final m3Dists = [
      1.10,
      1.45,
      1.35,
      1.50,
      1.60,
      1.80,
      1.65,
      1.70,
      1.55,
      1.60,
      1.70,
    ];
    for (int i = 0; i < m3Seq.length - 1; i++) {
      addEdge(
        from: m3Seq[i],
        to: m3Seq[i + 1],
        type: ConnectionType.rail,
        line: MetroLine.m3,
        distanceKm: m3Dists[i],
      );
    }

    // =========================================================================
    // 5. M4 KEÇİÖREN METROSU (KIZILAY - ŞEHİTLER) - 12 İstasyon, 12.5 km
    // =========================================================================
    addStation('m4_kizilay', '15 Temmuz Kızılay (M4)', 39.9215, 32.8543, [
      MetroLine.m4,
    ]);
    addStation('m4_adliye', 'Adliye', 39.9325, 32.8532, [MetroLine.m4]);
    addStation('m4_gar', 'Gar (M4)', 39.9368, 32.8445, [MetroLine.m4]);
    addStation('m4_akm', 'AKM (M4 Peronu)', 39.9482, 32.8438, [MetroLine.m4]);
    addStation('m4_aski', 'ASKİ', 39.9565, 32.8465, [MetroLine.m4]);
    addStation('m4_diskapı', 'Dışkapı', 39.9635, 32.8545, [MetroLine.m4]);
    addStation('m4_meteoroloji', 'Meteoroloji', 39.9725, 32.8615, [
      MetroLine.m4,
    ]);
    addStation('m4_belediye', 'Belediye', 39.9795, 32.8665, [MetroLine.m4]);
    addStation('m4_mecidiye', 'Mecidiye', 39.9865, 32.8715, [MetroLine.m4]);
    addStation('m4_kuyubasi', 'Kuyubaşı', 39.9925, 32.8765, [MetroLine.m4]);
    addStation('m4_dutluk', 'Dutluk', 39.9985, 32.8815, [MetroLine.m4]);
    addStation('m4_sehitler', 'Şehitler', 40.0055, 32.8865, [MetroLine.m4]);

    final m4Seq = [
      'm4_kizilay',
      'm4_adliye',
      'm4_gar',
      'm4_akm',
      'm4_aski',
      'm4_diskapı',
      'm4_meteoroloji',
      'm4_belediye',
      'm4_mecidiye',
      'm4_kuyubasi',
      'm4_dutluk',
      'm4_sehitler',
    ];
    final m4Dists = [
      1.25,
      0.95,
      1.45,
      1.05,
      1.10,
      1.20,
      1.05,
      0.95,
      0.90,
      0.95,
      1.15,
    ];
    for (int i = 0; i < m4Seq.length - 1; i++) {
      addEdge(
        from: m4Seq[i],
        to: m4Seq[i + 1],
        type: ConnectionType.rail,
        line: MetroLine.m4,
        distanceKm: m4Dists[i],
      );
    }

    // =========================================================================
    // 6. KRİTİK AKTARMA NOKTALARI (ANKARA AĞININ KALBİ)
    // =========================================================================

    // A) KIZILAY İSTASYON İÇİ AKTARMALARI (A1 <-> M1/M2 <-> M4)
    addEdge(
      from: 'a1_kizilay',
      to: 'm1_m2_kizilay',
      type: ConnectionType.inStationTransfer,
      fixedWalkingMinutes: 2.5,
    );
    addEdge(
      from: 'a1_kizilay',
      to: 'm4_kizilay',
      type: ConnectionType.inStationTransfer,
      fixedWalkingMinutes: 3.0,
    );
    addEdge(
      from: 'm1_m2_kizilay',
      to: 'm4_kizilay',
      type: ConnectionType.inStationTransfer,
      fixedWalkingMinutes: 2.5,
    );

    // B) YÜRÜMELİ AKTARMA 1: Maltepe (A1) <-> Gar (M4) (350m, 4 dk)
    addEdge(
      from: 'a1_maltepe',
      to: 'm4_gar',
      type: ConnectionType.walkingTransfer,
      distanceKm: 0.35,
      fixedWalkingMinutes: 4.0,
    );

    // C) YÜRÜMELİ AKTARMA 2: AKM (M1) <-> AKM (M4) (300m Tünel, 4 dk)
    addEdge(
      from: 'm1_akm',
      to: 'm4_akm',
      type: ConnectionType.walkingTransfer,
      distanceKm: 0.30,
      fixedWalkingMinutes: 4.0,
    );

    return AnkaraMetroNetwork(stations: stations, adjacencyList: adjacencyList);
  }
}
