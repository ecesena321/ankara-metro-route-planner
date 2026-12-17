import '../widgets/station_picker.dart';
import '../widgets/density_selector.dart';
import '../core/report_insights.dart';
import 'package:provider/provider.dart';

import '../profile/traveler.dart';
import '../services/firestore_service.dart';
import '../core/metro_service.dart';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  ReportDensity density = ReportDensity.low;
  String reportType = "Yoğunluk";

  bool isLoading = false;

  final service = FirestoreService();
  late Stream<QuerySnapshot<Map<String, dynamic>>> recent = service.recent();
  final stations = MetroService().getAllStations();
  String stationId = 'm1_m2_kizilay';
  String get station => stations.firstWhere((s) => s.id == stationId).name;
  final List<String> types = ["Yoğunluk", "Arıza", "Gecikme"];

  final TextEditingController descriptionController = TextEditingController();

  @override
  void dispose() {
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> sendReport() async {
    final profile = context.read<Traveler>();
    final owner = profile.storageKey;
    final t = profile.text;
    final selectedStation = stations.firstWhere((s) => s.id == stationId);
    final place = selectedStation.name,
        kind = reportType,
        note = descriptionController.text.trim();
    final level = kind == "Yoğunluk" ? density : null;
    try {
      setState(() {
        isLoading = true;
      });

      await service.send(selectedStation, kind, note, density: level);
      if (owner == profile.storageKey) {
        profile.addReport(place, kind, note, density: level);
      }
      if (!mounted) return;
      descriptionController.clear();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(t("Bildirim başarıyla gönderildi ✅", "Report sent")),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              t(
                "Gönderim doğrulanamadı. Tekrar göndermeden önce listeyi kontrol et.",
                "Delivery could not be confirmed. Check the list before retrying.",
              ),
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

  Widget pickerField(String label, String value, IconData icon, VoidCallback action) => Material(
    color: Theme.of(context).colorScheme.surface,
    borderRadius: BorderRadius.circular(18),
    child: ListTile(leading: Icon(icon), title: Text(value), subtitle: Text(label), trailing: const Icon(Icons.expand_more), onTap: isLoading ? null : action),
  );

  @override
  Widget build(BuildContext context) {
    final p = context.watch<Traveler>();
    final t = p.text;
    return Scaffold(
      appBar: AppBar(title: Text(t("Bildirim Merkezi", "Reports"))),
      body: SafeArea(
        top: false,
        bottom: false,
        child: ListView(
        padding: EdgeInsets.only(bottom: 108 + MediaQuery.viewPaddingOf(context).bottom),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                pickerField(t('İstasyon', 'Station'), station, Icons.train_outlined, () async {
                  final id = await showStationPicker(context, stations, stationId, p.english, routePicker: false);
                  if (!mounted || id == null) return;
                  setState(() => stationId = id);
                }),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: reportType,
                  decoration: InputDecoration(labelText: t('Bildirim Türü', 'Report type'), prefixIcon: Icon(getReportIcon(reportType)), border: OutlineInputBorder(borderRadius: BorderRadius.circular(18))),
                  isExpanded: true,
                  items: [for (final type in types) DropdownMenuItem(value: type, child: Text(p.typeName(type)))],
                  onChanged: isLoading ? null : (value) { if (value != null) { setState(() => reportType = value); } },
                ),
                const SizedBox(height: 16),

                if (reportType == 'Yoğunluk') ...[
                  DensitySelector(value: density, english: p.english, enabled: !isLoading,
                    onChanged: (value) => setState(() => density = value)),
                  const SizedBox(height: 20),
                ],
                TextField(
                  controller: descriptionController,
                  enabled: !isLoading,
                  maxLength: 250,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: t("Ek açıklama (isteğe bağlı)", "Additional note (optional)"),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                ),

                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton.icon(
                    onPressed: isLoading ? null : sendReport,
                    icon: const Icon(Icons.send),
                    label: Text(
                      isLoading
                          ? t("Gönderiliyor...", "Sending...")
                          : t("BİLDİRİM GÖNDER", "SEND REPORT"),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const Divider(),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              t("Son Bildirimler", "Recent reports"),
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),

          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: recent,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return TextButton(
                  onPressed: () => setState(() => recent = service.recent()),
                  child: Text(
                    t(
                      t(
                        "Veriler yüklenemedi. Tekrar dene",
                        "Could not load. Retry",
                      ),
                      "Could not load. Retry",
                    ),
                  ),
                );
              }

              if (!snapshot.hasData) {
                return Center(child: CircularProgressIndicator());
              }

              final reports = snapshot.data!.docs
                  .where((doc) => !p.muted.contains(doc.data()['type']))
                  .toList();

              if (reports.isEmpty) {
                return Center(
                  child: Text(
                    t("Henüz bildirim bulunmuyor", "No reports to show"),
                  ),
                );
              }

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: reports.length,
                itemBuilder: (context, index) {
                  final data = reports[index].data();
                  final type = data['type']?.toString() ?? '';
                  final level = type == 'Yoğunluk' ? ReportDensity.parse(data['densityLevel']) : null;
                  final note = data['description']?.toString().trim() ?? '';
                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      minLeadingWidth: 32,
                      horizontalTitleGap: 12,
                      leading: Icon(
                        getReportIcon(type),
                        color: level == null ? getReportColor(type) : densityColor(level),
                      ),
                      title: Text(data["station"]?.toString() ?? ""),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(level == null ? p.typeName(type) : '${level.label(p.english)} · ${p.typeName(type)}'),
                          if (note.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(note, maxLines: 4, overflow: TextOverflow.ellipsis),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
      ),
    );
  }
}
