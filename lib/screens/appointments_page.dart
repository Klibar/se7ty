import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:se7ty/appointment_model.dart';
import 'package:se7ty/core/appcolors.dart';

class AppointmentsPage extends StatelessWidget {
  const AppointmentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          centerTitle: true,
          title: const Text(
            "مواعيد الحجز",
            style: TextStyle(color: Colors.white, fontFamily: "Cairo"),
          ),
        ),
        body: user == null
            ? const SizedBox.shrink()
            : StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection("appointments")
                    .where("userId", isEqualTo: user.uid)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return const Center(
                      child: Text("حدث خطأ أثناء تحميل الحجوزات"),
                    );
                  }

                  final docs = snapshot.data?.docs ?? [];

                  if (docs.isEmpty) {
                    return const Center(
                      child: Text(
                        "لا يوجد مواعيد محجوزة",
                        style: TextStyle(fontFamily: "Cairo"),
                      ),
                    );
                  }

                  final appointments = docs
                      .map(
                        (d) => AppointmentModel.fromMap(
                          d.id,
                          d.data() as Map<String, dynamic>,
                        ),
                      )
                      .toList();

                  appointments.sort((a, b) => a.date.compareTo(b.date));

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: appointments.length,
                    itemBuilder: (context, index) {
                      return _AppointmentCard(appointment: appointments[index]);
                    },
                  );
                },
              ),
      ),
    );
  }
}

class _AppointmentCard extends StatefulWidget {
  final AppointmentModel appointment;

  const _AppointmentCard({required this.appointment});

  @override
  State<_AppointmentCard> createState() => _AppointmentCardState();
}

class _AppointmentCardState extends State<_AppointmentCard> {
  bool expanded = true;
  bool deleting = false;

  Future<void> deleteAppointment() async {
    setState(() {
      deleting = true;
    });

    try {
      await FirebaseFirestore.instance
          .collection("appointments")
          .doc(widget.appointment.id)
          .delete();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("تعذر حذف الحجز: $e")));
      }
    }

    if (mounted) {
      setState(() {
        deleting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final appointment = widget.appointment;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    "د. ${appointment.doctorName}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontFamily: "Cairo",
                      fontSize: 16,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      expanded = !expanded;
                    });
                  },
                  icon: Icon(expanded ? Icons.expand_less : Icons.expand_more),
                ),
              ],
            ),

            if (expanded) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    appointment.date,
                    style: const TextStyle(fontFamily: "Cairo"),
                  ),
                  const SizedBox(width: 16),
                  const Icon(
                    Icons.access_time,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    appointment.time,
                    style: const TextStyle(fontFamily: "Cairo"),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                "اسم المريض: ${appointment.patientName}",
                style: const TextStyle(fontFamily: "Cairo"),
              ),
              if (appointment.address.isNotEmpty) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        appointment.address,
                        style: const TextStyle(fontFamily: "Cairo"),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 45,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.danger,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  onPressed: deleting ? null : deleteAppointment,
                  child: deleting
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "حذف الحجز",
                          style: TextStyle(
                            color: Colors.white,
                            fontFamily: "Cairo",
                          ),
                        ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
