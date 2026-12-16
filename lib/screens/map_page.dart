import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../core/metro_service.dart';
import '../core/metro_models.dart';

class MapPage extends StatelessWidget {
  final List<String> routeIds;

const MapPage({
  super.key,
  this.routeIds = const [],
});

  @override
  Widget build(BuildContext context) {
    final metroService = MetroService();

    final List<Station> stations =
        metroService.getAllStations();
    final routePoints = routeIds.map((id) {
  final station =
      stations.firstWhere((s) => s.id == id);

  return LatLng(
    station.latitude,
    station.longitude,
  );
}).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Ankara Metro Haritası"),
      ),
      body: FlutterMap(
        options: const MapOptions(
          initialCenter: LatLng(
            39.9208,
            32.8541,
          ),
          initialZoom: 11,
        ),
        children: [
          TileLayer(
            urlTemplate:
                'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName:
                'com.example.metro',
          ),

          PolylineLayer(
  polylines: [
    // ANKARAY (Kırmızı)
    Polyline(
      points: const [
        LatLng(39.9168, 32.8130),
        LatLng(39.9192, 32.8198),
        LatLng(39.9231, 32.8256),
        LatLng(39.9292, 32.8335),
        LatLng(39.9324, 32.8465),
        LatLng(39.9268, 32.8504),
        LatLng(39.9211, 32.8541),
        LatLng(39.9234, 32.8631),
        LatLng(39.9281, 32.8702),
        LatLng(39.9332, 32.8781),
      ],
      color: Colors.red,
      strokeWidth: 5,
    ),

    // M1 (Mavi)
    Polyline(
      points: const [
        LatLng(39.9208, 32.8540),
        LatLng(39.9298, 32.8552),
        LatLng(39.9412, 32.8545),
        LatLng(39.9478, 32.8435),
        LatLng(39.9535, 32.8321),
        LatLng(39.9592, 32.8210),
        LatLng(39.9658, 32.8095),
        LatLng(39.9689, 32.7981),
        LatLng(39.9715, 32.7865),
        LatLng(39.9745, 32.7712),
        LatLng(39.9768, 32.7535),
        LatLng(39.9752, 32.7385),
      ],
      color: Colors.blue,
      strokeWidth: 5,
    ),

    // M2 (Yeşil)
    Polyline(
      points: const [
        LatLng(39.8856, 32.6985),
        LatLng(39.8921, 32.7092),
        LatLng(39.8995, 32.7238),
        LatLng(39.9056, 32.7482),
        LatLng(39.9092, 32.7661),
        LatLng(39.9102, 32.7798),
        LatLng(39.9118, 32.7981),
        LatLng(39.9125, 32.8105),
        LatLng(39.9135, 32.8198),
        LatLng(39.9172, 32.8335),
        LatLng(39.9189, 32.8465),
        LatLng(39.9208, 32.8540),
      ],
      color: Colors.green,
      strokeWidth: 5,
    ),

    // M3 (Turuncu)
    Polyline(
      points: const [
        LatLng(39.9752, 32.7385),
        LatLng(39.9765, 32.7265),
        LatLng(39.9821, 32.7121),
        LatLng(39.9875, 32.6995),
        LatLng(39.9925, 32.6845),
        LatLng(39.9985, 32.6685),
        LatLng(40.0056, 32.6495),
        LatLng(40.0125, 32.6315),
        LatLng(40.0195, 32.6125),
        LatLng(40.0256, 32.5955),
        LatLng(40.0315, 32.5785),
        LatLng(40.0385, 32.5615),
      ],
      color: Colors.orange,
      strokeWidth: 5,
    ),

    // M4 (Mor)
    Polyline(
      points: const [
        LatLng(39.9215, 32.8543),
        LatLng(39.9325, 32.8532),
        LatLng(39.9368, 32.8445),
        LatLng(39.9482, 32.8438),
        LatLng(39.9565, 32.8465),
        LatLng(39.9635, 32.8545),
        LatLng(39.9725, 32.8615),
        LatLng(39.9795, 32.8665),
        LatLng(39.9865, 32.8715),
        LatLng(39.9925, 32.8765),
        LatLng(39.9985, 32.8815),
        LatLng(40.0055, 32.8865),
      ],
      color: Colors.purple,
      strokeWidth: 5,
    ),
    if (routePoints.length > 1)
    Polyline(
  points: routePoints,
  color: Colors.black,
  strokeWidth: 8,
),
  ],
),

          MarkerLayer(
            markers: stations.map((station) {
              return Marker(
                point: LatLng(
                  station.latitude,
                  station.longitude,
                ),
                width: 40,
                height: 40,
                child: Tooltip(
                  message: station.name,
                  child: const Icon(
                    Icons.train,
                    color: Colors.red,
                    size: 20,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}