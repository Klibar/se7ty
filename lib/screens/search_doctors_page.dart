import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:se7ty/core/appcolors.dart';
import 'package:se7ty/doctor_model.dart';
import 'package:se7ty/screens/doctor_details_page.dart';

class SearchDoctorsPage extends StatefulWidget {
  final String initialQuery;

  const SearchDoctorsPage({super.key, this.initialQuery = ""});

  @override
  State<SearchDoctorsPage> createState() => _SearchDoctorsPageState();
}

class _SearchDoctorsPageState extends State<SearchDoctorsPage> {
  final searchController = TextEditingController();
  String query = "";

  @override
  void initState() {
    super.initState();
    searchController.text = widget.initialQuery;
    query = widget.initialQuery;
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<DoctorModel> filterDoctors(List<DoctorModel> doctors) {
    if (query.trim().isEmpty) return doctors;

    final q = query.trim();

    return doctors.where((doctor) {
      return doctor.name.contains(q) || doctor.specialty.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          centerTitle: true,
          title: const Text(
            "ابحث عن دكتور",
            style: TextStyle(color: Colors.white, fontFamily: "Cairo"),
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: searchController,
                onChanged: (value) {
                  setState(() {
                    query = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: "البحث",
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection("doctors")
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return const Center(child: Text("حدث خطأ أثناء تحميل البيانات"));
                  }

                  final docs = snapshot.data?.docs ?? [];

                  final doctors = docs
                      .map((d) => DoctorModel.fromMap(
                            d.id,
                            d.data() as Map<String, dynamic>,
                          ))
                      .toList();

                  final filtered = filterDoctors(doctors);

                  if (filtered.isEmpty) {
                    return const Center(child: Text("لا يوجد نتائج"));
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final doctor = filtered[index];
                      return _DoctorTile(doctor: doctor);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DoctorTile extends StatelessWidget {
  final DoctorModel doctor;

  const _DoctorTile({required this.doctor});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(10),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DoctorDetailsPage(doctor: doctor),
            ),
          );
        },
        leading: CircleAvatar(
          radius: 28,
          backgroundColor: AppColors.white2,
          backgroundImage:
              doctor.imageUrl.isNotEmpty ? NetworkImage(doctor.imageUrl) : null,
          child: doctor.imageUrl.isEmpty
              ? const Icon(Icons.person, color: AppColors.primary)
              : null,
        ),
        title: Text(
          doctor.name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: "Cairo"),
        ),
        subtitle: Text(doctor.specialty, style: const TextStyle(fontFamily: "Cairo")),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(doctor.rating.toStringAsFixed(0)),
            const SizedBox(width: 4),
            const Icon(Icons.star, color: Colors.amber, size: 18),
          ],
        ),
      ),
    );
  }
}
