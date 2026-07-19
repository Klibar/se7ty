import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:se7ty/core/appcolors.dart';
import 'package:se7ty/doctor_model.dart';
import 'package:se7ty/screens/doctor_details_page.dart';
import 'package:se7ty/screens/search_doctors_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  final List<Map<String, dynamic>> specialties = const [
    {"label": "دكتور قلب", "icon": Icons.favorite, "color": AppColors.coral},
    {"label": "قراءة عامة", "icon": Icons.medical_services, "color": AppColors.skyBlue},
    {"label": "عظام", "icon": Icons.accessibility_new, "color": AppColors.mint},
  ];

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final displayName = user?.displayName ?? "";

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          centerTitle: true,
          title: const Text(
            "صحتي",
            style: TextStyle(color: Colors.white, fontFamily: "Cairo"),
          ),
          actions: const [
            Padding(
              padding: EdgeInsets.only(left: 12),
              child: Icon(Icons.notifications_none, color: Colors.white),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              displayName.isNotEmpty ? "مرحبا، $displayName" : "مرحبا بك",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: "Cairo",
              ),
            ),

            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "احجز الآن وكن جزءًا من رحلتك الصحية.",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: "Cairo",
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const SearchDoctorsPage()),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.search, color: AppColors.primary),
                          const SizedBox(width: 10),
                          Text(
                            "ابحث عن دكتور",
                            style: TextStyle(color: Colors.grey.shade600, fontFamily: "Cairo"),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              "التخصصات",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: "Cairo"),
            ),

            const SizedBox(height: 12),

            SizedBox(
              height: 130,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: specialties.length,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final specialty = specialties[index];

                  return InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => SearchDoctorsPage(
                            initialQuery: specialty["label"],
                          ),
                        ),
                      );
                    },
                    child: Container(
                      width: 110,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: specialty["color"],
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(specialty["icon"], color: Colors.white, size: 32),
                          const SizedBox(height: 10),
                          Text(
                            specialty["label"],
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontFamily: "Cairo",
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              "الأعلى تقييماً",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: "Cairo"),
            ),

            const SizedBox(height: 12),

            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("doctors")
                  .orderBy("rating", descending: true)
                  .limit(5)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                if (snapshot.hasError) {
                  return const Text("حدث خطأ أثناء تحميل الدكاترة");
                }

                final docs = snapshot.data?.docs ?? [];

                if (docs.isEmpty) {
                  return const Text(
                    "لا يوجد دكاترة مضافين حاليًا",
                    style: TextStyle(fontFamily: "Cairo"),
                  );
                }

                final doctors = docs
                    .map((d) => DoctorModel.fromMap(
                          d.id,
                          d.data() as Map<String, dynamic>,
                        ))
                    .toList();

                return Column(
                  children: doctors.map((doctor) {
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
                          radius: 26,
                          backgroundColor: AppColors.white2,
                          backgroundImage: doctor.imageUrl.isNotEmpty
                              ? NetworkImage(doctor.imageUrl)
                              : null,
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
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
