// lib/data/ankara_metro_data.dart

import '../core/metro_models.dart';

class AnkaraMetroNetwork {
  final Map<String, Station> stations;
  final Map<String, List<Connection>> adjacencyList;

  AnkaraMetroNetwork({required this.stations, required this.adjacencyList});

  /// Ankara'nın tüm resmi metro ağını OpenStreetMap (OSM) gerçek koordinatlarıyla kurar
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
    addStation('a1_asti', 'AŞTİ', 39.9182467, 32.8143741, [MetroLine.a1]);
    addStation('a1_emek', 'Emek', 39.9232031, 32.8148986, [MetroLine.a1]);
    addStation('a1_bahcelievler', 'Bahçelievler', 39.9311256, 32.8199646, [
      MetroLine.a1,
    ]);
    addStation('a1_besevler', 'Beşevler', 39.9326548, 32.8288782, [
      MetroLine.a1,
    ]);
    addStation('a1_anadolu', 'Anadolu (Tandoğan)', 39.9347287, 32.8373663, [
      MetroLine.a1,
    ]);
    addStation('a1_maltepe', 'Maltepe', 39.9323856, 32.8426667, [MetroLine.a1]);
    addStation('a1_demirtepe', 'Demirtepe', 39.9257178, 32.8476875, [
      MetroLine.a1,
    ]);
    addStation('a1_kizilay', '15 Temmuz Kızılay (A1)', 39.9206870, 32.8540508, [
      MetroLine.a1,
    ]);
    addStation('a1_kolej', 'Kolej', 39.9234186, 32.8614410, [MetroLine.a1]);
    addStation('a1_kurtulus', 'Kurtuluş', 39.9283131, 32.8684395, [
      MetroLine.a1,
    ]);
    addStation('a1_dikimevi', 'Dikimevi', 39.9325882, 32.8780219, [
      MetroLine.a1,
    ]);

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
    // 2. M2 ÇAYYOLU METROSU (KORU - KIZILAY) - 12 İstasyon, 16.6 km
    // =========================================================================
    addStation('m2_koru', 'Koru', 39.8868495, 32.6863368, [MetroLine.m2]);
    addStation('m2_cayyolu', 'Çayyolu', 39.8978291, 32.6910711, [MetroLine.m2]);
    addStation('m2_umitkoy', 'Ümitköy', 39.9053491, 32.7078663, [MetroLine.m2]);
    addStation('m2_beytepe', 'Beytepe', 39.9062214, 32.7332714, [MetroLine.m2]);
    addStation(
      'm2_koy_hizmetleri',
      'Tarım Bakanlığı / Danıştay',
      39.9069407,
      32.7500840,
      [MetroLine.m2],
    );
    addStation('m2_bilkent', 'Bilkent', 39.9075520, 32.7654021, [MetroLine.m2]);
    addStation('m2_odtu', 'ODTÜ', 39.9083599, 32.7845691, [MetroLine.m2]);
    addStation('m2_mta', 'MTA', 39.9088993, 32.7963315, [MetroLine.m2]);
    addStation('m2_sogutozu', 'Söğütözü', 39.9106380, 32.8081227, [
      MetroLine.m2,
    ]);
    addStation(
      'm2_milli_kutuphane',
      'Milli Kütüphane',
      39.9152297,
      32.8272158,
      [MetroLine.m2],
    );
    addStation('m2_necatibey', 'Necatibey', 39.9150973, 32.8443864, [
      MetroLine.m2,
    ]);
    addStation(
      'm1_m2_kizilay',
      '15 Temmuz Kızılay (M1-M2)',
      39.9205370,
      32.8539508,
      [MetroLine.m1, MetroLine.m2],
    );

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
    addStation('m1_sihhiye', 'Sıhhiye', 39.9281643, 32.8550777, [MetroLine.m1]);
    addStation('m1_ulus', 'Ulus', 39.9392197, 32.8506708, [MetroLine.m1]);
    addStation('m1_akm', 'AKM (M1 Peronu)', 39.9435727, 32.8451553, [
      MetroLine.m1,
    ]);
    addStation('m1_akkopru', 'Akköprü', 39.9515913, 32.8341680, [MetroLine.m1]);
    addStation('m1_ivedik', 'İvedik', 39.9572395, 32.8170492, [MetroLine.m1]);
    addStation('m1_yenimahalle', 'Yenimahalle', 39.9619089, 32.8045448, [
      MetroLine.m1,
    ]);
    addStation('m1_demetevler', 'Demetevler', 39.9655294, 32.7938351, [
      MetroLine.m1,
    ]);
    addStation('m1_hastane', 'Hastane', 39.9691716, 32.7834458, [MetroLine.m1]);
    addStation('m1_macunkoy', 'Macunköy', 39.9718746, 32.7666244, [
      MetroLine.m1,
    ]);
    addStation('m1_ostim', 'Ostim', 39.9702293, 32.7449331, [MetroLine.m1]);
    addStation('m1_m3_batikent', 'Batıkent (M1-M3)', 39.9681734, 32.7267398, [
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
    addStation('m3_bati_merkez', 'Batı Merkez', 39.9677059, 32.7153974, [
      MetroLine.m3,
    ]);
    addStation('m3_mesa', 'Mesa', 39.9716935, 32.7030788, [MetroLine.m3]);
    addStation('m3_botanik', 'Botanik', 39.9807579, 32.6941504, [MetroLine.m3]);
    addStation('m3_istanbul_yolu', 'İstanbul Yolu', 39.9796442, 32.6627671, [
      MetroLine.m3,
    ]);
    addStation('m3_eryaman_1_2', 'Eryaman 1-2', 39.9805004, 32.6478121, [
      MetroLine.m3,
    ]);
    addStation('m3_eryaman_5', 'Eryaman 5', 39.9811090, 32.6274057, [
      MetroLine.m3,
    ]);
    addStation('m3_devlet_mah', 'Devlet Mahallesi', 39.9815285, 32.6132533, [
      MetroLine.m3,
    ]);
    addStation('m3_harikalar', 'Harikalar Diyarı', 39.9822637, 32.5984079, [
      MetroLine.m3,
    ]);
    addStation('m3_fatih', 'Fatih', 39.9840727, 32.5853008, [MetroLine.m3]);
    addStation('m3_gop', 'GOP', 39.9855529, 32.5743392, [MetroLine.m3]);
    addStation('m3_torekent', 'OSB Törekent', 39.9876684, 32.5587016, [
      MetroLine.m3,
    ]);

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
    addStation('m4_kizilay', '15 Temmuz Kızılay (M4)', 39.9203870, 32.8538508, [
      MetroLine.m4,
    ]);
    addStation('m4_adliye', 'Adliye', 39.9305582, 32.8503940, [MetroLine.m4]);
    addStation('m4_gar', 'Gar (M4)', 39.9339453, 32.8425824, [MetroLine.m4]);
    addStation('m4_akm', 'AKM (M4 Peronu)', 39.9437727, 32.8453553, [
      MetroLine.m4,
    ]);
    addStation('m4_aski', 'ASKİ', 39.9477975, 32.8504836, [MetroLine.m4]);
    addStation('m4_diskapi', 'Dışkapı', 39.9554587, 32.8586755, [MetroLine.m4]);
    addStation('m4_meteoroloji', 'Meteoroloji', 39.9663951, 32.8639206, [
      MetroLine.m4,
    ]);
    addStation('m4_belediye', 'Belediye', 39.9779993, 32.8682013, [
      MetroLine.m4,
    ]);
    addStation('m4_mecidiye', 'Mecidiye', 39.9837526, 32.8752968, [
      MetroLine.m4,
    ]);
    addStation('m4_kuyubasi', 'Kuyubaşı', 39.9903649, 32.8753538, [
      MetroLine.m4,
    ]);
    addStation('m4_dutluk', 'Dutluk', 39.9997261, 32.8703472, [MetroLine.m4]);
    addStation('m4_sehitler', 'Şehitler', 39.9962226, 32.8609972, [
      MetroLine.m4,
    ]);

    final m4Seq = [
      'm4_kizilay',
      'm4_adliye',
      'm4_gar',
      'm4_akm',
      'm4_aski',
      'm4_diskapi',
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
