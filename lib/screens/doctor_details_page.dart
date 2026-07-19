import 'package:flutter/material.dart';
import 'package:se7ty/core/appcolors.dart';
import 'package:se7ty/doctor_model.dart';
import 'package:se7ty/screens/booking_page.dart';

class DoctorDetailsPage extends StatelessWidget {
  final DoctorModel doctor;

  const DoctorDetailsPage({super.key, required this.doctor});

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
            "بيانات الدكتور",
            style: TextStyle(color: Colors.white, fontFamily: "Cairo"),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: AppColors.white2,
                  backgroundImage: doctor.imageUrl.isNotEmpty
                      ? NetworkImage(doctor.imageUrl)
                      : null,
                  child: doctor.imageUrl.isEmpty
                      ? const Icon(Icons.person, size: 40, color: AppColors.primary)
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doctor.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          fontFamily: "Cairo",
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        doctor.specialty,
                        style: const TextStyle(color: Colors.black54, fontFamily: "Cairo"),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(doctor.rating.toStringAsFixed(0)),
                          const SizedBox(width: 4),
                          const Icon(Icons.star, color: Colors.amber, size: 18),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _callNumber(context, doctor.phone2),
                  icon: const CircleAvatar(
                    backgroundColor: AppColors.primary,
                    child: Icon(Icons.phone, color: Colors.white, size: 18),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => _callNumber(context, doctor.phone1),
                  icon: const CircleAvatar(
                    backgroundColor: AppColors.primary,
                    child: Icon(Icons.phone, color: Colors.white, size: 18),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            if (doctor.bio.isNotEmpty) ...[
              const Text(
                "نبذة تعريفية",
                style: TextStyle(fontWeight: FontWeight.bold, fontFamily: "Cairo", fontSize: 16),
              ),
              const SizedBox(height: 8),
              Text(
                doctor.bio,
                style: const TextStyle(fontFamily: "Cairo", height: 1.6, color: Colors.black87),
              ),
              const SizedBox(height: 20),
            ],

            if (doctor.workingHours.isNotEmpty || doctor.address.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    if (doctor.workingHours.isNotEmpty)
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(Icons.access_time, color: AppColors.primary, size: 20),
                            const SizedBox(width: 6),
                            Text(doctor.workingHours, style: const TextStyle(fontFamily: "Cairo")),
                          ],
                        ),
                      ),
                    if (doctor.address.isNotEmpty)
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(Icons.location_on, color: AppColors.primary, size: 20),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                doctor.address,
                                style: const TextStyle(fontFamily: "Cairo"),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),

            const SizedBox(height: 20),

            const Text(
              "معلومات الاتصال",
              style: TextStyle(fontWeight: FontWeight.bold, fontFamily: "Cairo", fontSize: 16),
            ),
            const SizedBox(height: 8),

            if (doctor.email.isNotEmpty)
              _ContactTile(icon: Icons.email, label: doctor.email),
            if (doctor.phone1.isNotEmpty)
              _ContactTile(icon: Icons.phone, label: doctor.phone1),
            if (doctor.phone2.isNotEmpty)
              _ContactTile(icon: Icons.phone, label: doctor.phone2),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BookingPage(doctor: doctor),
                    ),
                  );
                },
                child: const Text(
                  "احجز موعد الآن",
                  style: TextStyle(fontSize: 18, color: Colors.white, fontFamily: "Cairo"),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _callNumber(BuildContext context, String number) {
    if (number.isEmpty) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("رقم الهاتف: $number")),
    );
  }
}

class _ContactTile extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ContactTile({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(width: 10),
          Text(label, style: const TextStyle(fontFamily: "Cairo")),
        ],
      ),
    );
  }
}
