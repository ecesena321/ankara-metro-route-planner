import 'package:flutter/material.dart';
import '../core/metro_service.dart';
import 'map_page.dart';

class RouteResultPage extends StatelessWidget {
  final String startStation;
  final String endStation;

  const RouteResultPage({
    super.key,
    required this.startStation,
    required this.endStation,
  });

  @override
  Widget build(BuildContext context) {
    final metroService = MetroService();

final stations = metroService.getAllStations();

final startName = stations
    .firstWhere((s) => s.id == startStation)
    .name;

final endName = stations
    .firstWhere((s) => s.id == endStation)
    .name;

final result = metroService.findRoute(
  startStationId: startStation,
  targetStationId: endStation,
);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Rota Sonucu"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: result == null
            ? const Center(
                child: Text(
                  "Rota bulunamadı.",
                  style: TextStyle(fontSize: 18),
                ),
              )
            : Column(
                children: [
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.route,
                            size: 60,
                            color: Color(0xFF14213D),
                          ),

                          const SizedBox(height: 15),

                          Text(
                            "$startName ➜ $endName",
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 20),

                          ListTile(
                            leading: const Icon(Icons.train),
                            title: const Text("Toplam Adım"),
                            trailing: Text(
                              "${result.steps.length}",
                            ),
                          ),

                          ListTile(
                            leading: const Icon(Icons.access_time),
                            title: const Text("Gerçek Süre"),
                            trailing: Text(
                              "${result.totalActualMinutes.toStringAsFixed(1)} dk",
                            ),
                          ),

                          ListTile(
                            leading: const Icon(Icons.swap_horiz),
                            title: const Text("Aktarma"),
                            trailing: Text(
                              "${result.transferCount}",
                            ),
                          ),

                          ListTile(
                            leading: const Icon(Icons.straighten),
                            title: const Text("Mesafe"),
                            trailing: Text(
                              "${result.totalDistanceKm.toStringAsFixed(2)} km",
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

SizedBox(
  width: double.infinity,
  child: ElevatedButton.icon(
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MapPage(
  routeIds: [
    startStation,
    ...result.steps.map(
      (e) => e.toStationId,
    ),
  ],
),

        ),
      );
    },
    icon: const Icon(Icons.map),
    label: const Text(
      "HARİTADA GÖSTER",
    ),
  ),
),

const SizedBox(height: 15),



                  Expanded(
                    child: Card(
                      child: ListView.builder(
                        itemCount: result.steps.length,
                        itemBuilder: (context, index) {
                          final step = result.steps[index];

                          return ListTile(
                            leading: const Icon(Icons.train),
                            title: Text(
  metroService
          .getAllStations()
          .firstWhere(
            (s) => s.id == step.toStationId,
          )
          .name,
),    
                            subtitle: Text(
                              step.connection.line.displayName,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}