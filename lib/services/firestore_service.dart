import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {

  final FirebaseFirestore firestore =
      FirebaseFirestore.instance;

  Future<int> getTotalReports() async {

    final snapshot =
        await firestore
            .collection("reports")
            .get();

    return snapshot.docs.length;
  }

  Future<int> getDensityReports() async {

    final snapshot =
        await firestore
            .collection("reports")
            .where(
              "type",
              isEqualTo: "Yoğunluk",
            )
            .get();

    return snapshot.docs.length;
  }

  Future<int> getFaultReports() async {

    final snapshot =
        await firestore
            .collection("reports")
            .where(
              "type",
              isEqualTo: "Arıza",
            )
            .get();

    return snapshot.docs.length;
  }
}