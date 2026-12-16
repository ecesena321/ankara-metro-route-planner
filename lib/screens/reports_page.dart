import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  String station = "Kızılay";
  String reportType = "Yoğunluk";

  bool isLoading = false;

  final List<String> stations = [
    "Kızılay",
    "Ulus",
    "Batıkent",
    "Demetevler",
    "ODTÜ",
    "AŞTİ",
  ];

  final List<String> types = [
    "Yoğunluk",
    "Arıza",
    "Gecikme",
  ];

  final TextEditingController descriptionController =
      TextEditingController();

  @override
  void dispose() {
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> sendReport() async {
    try {
      setState(() {
        isLoading = true;
      });

      await FirebaseFirestore.instance
          .collection("reports")
          .add({
        "station": station,
        "type": reportType,
        "description": descriptionController.text.trim(),
        "timestamp": Timestamp.now(),
      });

      descriptionController.clear();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Bildirim başarıyla gönderildi ✅",
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Bildirim gönderilirken hata oluştu ❌",
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  IconData getReportIcon(String type) {
    switch (type) {
      case "Arıza":
        return Icons.build;
      case "Gecikme":
        return Icons.schedule;
      default:
        return Icons.people;
    }
  }

  Color getReportColor(String type) {
    switch (type) {
      case "Arıza":
        return Colors.red;
      case "Gecikme":
        return Colors.orange;
      default:
        return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Bildirim Merkezi"),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  value: station,
                  decoration: const InputDecoration(
                    labelText: "İstasyon",
                    border: OutlineInputBorder(),
                  ),
                  items: stations.map((item) {
                    return DropdownMenuItem(
                      value: item,
                      child: Text(item),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        station = value;
                      });
                    }
                  },
                ),

                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  value: reportType,
                  decoration: const InputDecoration(
                    labelText: "Bildirim Türü",
                    border: OutlineInputBorder(),
                  ),
                  items: types.map((item) {
                    return DropdownMenuItem(
                      value: item,
                      child: Text(item),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        reportType = value;
                      });
                    }
                  },
                ),

                const SizedBox(height: 16),

                TextField(
                  controller: descriptionController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: "Açıklama",
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton.icon(
                    onPressed:
                        isLoading ? null : sendReport,
                    icon: const Icon(Icons.send),
                    label: Text(
                      isLoading
                          ? "Gönderiliyor..."
                          : "BİLDİRİM GÖNDER",
                    ),
                  ),
                ),
              ],
            ),
          ),

          const Divider(),

          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text(
              "Son Bildirimler",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("reports")
                  .orderBy(
                    "timestamp",
                    descending: true,
                  )
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(
                    child: Text(
                      "Veriler yüklenemedi",
                    ),
                  );
                }

                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final reports = snapshot.data!.docs;

                if (reports.isEmpty) {
                  return const Center(
                    child: Text(
                      "Henüz bildirim bulunmuyor",
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: reports.length,
                  itemBuilder: (context, index) {
                    final data =
                        reports[index].data()
                            as Map<String, dynamic>;

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      child: ListTile(
                        leading: Icon(
                          getReportIcon(data["type"]),
                          color: getReportColor(
                            data["type"],
                          ),
                        ),
                        title: Text(
                          data["station"] ?? "",
                        ),
                        subtitle: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              data["type"] ?? "",
                            ),
                            Text(
                              data["description"] ?? "",
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}