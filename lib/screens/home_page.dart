import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import 'route_result_page.dart';
import '../core/metro_service.dart';
import '../core/metro_models.dart';


class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? startStation;
  String? endStation;

  final service = FirestoreService();
  final metroService = MetroService();

  List<Station> stations = [];

  int totalReports = 0;
  int densityReports = 0;
  int faultReports = 0;

  @override
void initState() {
  super.initState();

  stations = metroService.getAllStations();

  loadData();
}

  Future<void> loadData() async {
    totalReports = await service.getTotalReports();
    densityReports = await service.getDensityReports();
    faultReports = await service.getFaultReports();

    if (mounted) {
      setState(() {});
    }
  }

  Widget statCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 15,
            horizontal: 5,
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: color,
                size: 28,
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Metro Asistanı",
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.notifications_outlined,
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // ÜST KART
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF14213D),
                      Color(0xFF1B3358),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.train,
                      color: Colors.white,
                      size: 70,
                    ),
                    SizedBox(height: 12),
                    Text(
                      "Akıllı Metro Asistanı",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "En uygun rotayı oluştur ve canlı bildirimleri takip et",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // İSTATİSTİKLER
              Row(
                children: [
                  statCard(
                    "Toplam",
                    totalReports.toString(),
                    Icons.assessment,
                    Colors.blue,
                  ),
                  const SizedBox(width: 10),
                  statCard(
                    "Yoğunluk",
                    densityReports.toString(),
                    Icons.people,
                    Colors.orange,
                  ),
                  const SizedBox(width: 10),
                  statCard(
                    "Arıza",
                    faultReports.toString(),
                    Icons.build,
                    Colors.red,
                  ),
                ],
              ),

              const SizedBox(height: 25),

              // BAŞLANGIÇ
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: "Başlangıç İstasyonu",
                  prefixIcon: Icon(Icons.location_on),
                  border: OutlineInputBorder(),
                ),
                items: stations.map((station) {
  return DropdownMenuItem<String>(
    value: station.id,
    child: Text(station.name),
  );
}).toList(),
                onChanged: (value) {
                  setState(() {
                    startStation = value;
                  });
                },
              ),

              const SizedBox(height: 15),

              // VARIŞ
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: "Varış İstasyonu",
                  prefixIcon: Icon(Icons.flag),
                  border: OutlineInputBorder(),
                ),
                items: stations.map((station) {
  return DropdownMenuItem<String>(
    value: station.id,
    child: Text(station.name),
  );
}).toList(),
                onChanged: (value) {
                  setState(() {
                    endStation = value;
                  });
                },
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF14213D),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: () {
                      if (startStation == null || endStation == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          "Lütfen başlangıç ve varış istasyonlarını seçiniz.",
        ),
      ),
    );
    return;
  }

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => RouteResultPage(
        startStation: startStation!,
        endStation: endStation!,
      ),
    ),
  );
                  },
                  icon: const Icon(Icons.search),
                  label: const Text(
                    "ROTA BUL",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              // ÖNERİLEN ROTA
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(
                          Icons.route,
                          color: Colors.indigo,
                        ),
                        title: Text("Önerilen Rota"),
                        subtitle: Text(
                          "Kızılay → Ulus → Batıkent",
                        ),
                      ),
                      Divider(),
                      ListTile(
                        leading: Icon(Icons.access_time),
                        title: Text("Tahmini Süre"),
                        subtitle: Text("27 dk"),
                      ),
                      ListTile(
                        leading: Icon(Icons.swap_horiz),
                        title: Text("Aktarma"),
                        subtitle: Text("1 Aktarma"),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // UYARI
              Card(
                color: Colors.orange.shade50,
                child: const ListTile(
                  leading: Icon(
                    Icons.warning_amber,
                    color: Colors.orange,
                  ),
                  title: Text("Akıllı Rota Uyarısı"),
                  subtitle: Text(
                    "Canlı kullanıcı bildirimleri ilerleyen sürümlerde rota hesaplamalarına dahil edilecektir.",
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // GRAFİK ALANI
              Card(
                child: SizedBox(
                  height: 180,
                  child: Column(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: const [
                      Icon(
                        Icons.bar_chart,
                        size: 60,
                        color: Colors.indigo,
                      ),
                      SizedBox(height: 10),
                      Text(
                        "Saatlik Yoğunluk Grafiği",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text("Yakında eklenecek"),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Card(
                child: SizedBox(
                  height: 180,
                  child: Column(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: const [
                      Icon(
                        Icons.pie_chart,
                        size: 60,
                        color: Colors.green,
                      ),
                      SizedBox(height: 10),
                      Text(
                        "İstasyon Yoğunluk Analizi",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text("Yakında eklenecek"),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}