import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:se7ty/appointment_model.dart';
import 'package:se7ty/core/appcolors.dart';
import 'package:se7ty/doctor_model.dart';

String formatDate(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return "$y-$m-$d";
}

class BookingPage extends StatefulWidget {
  final DoctorModel doctor;

  const BookingPage({super.key, required this.doctor});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  final formKey = GlobalKey<FormState>();

  final patientNameController = TextEditingController();
  final phoneController = TextEditingController();
  final conditionController = TextEditingController();

  DateTime? selectedDate;
  String? selectedTime;
  bool loading = false;

  final List<String> timeSlots = const [
    "14:00",
    "15:00",
    "16:00",
    "17:00",
    "18:00",
    "19:00",
  ];

  @override
  void dispose() {
    patientNameController.dispose();
    phoneController.dispose();
    conditionController.dispose();
    super.dispose();
  }

  Future<void> pickDate() async {
    final now = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Future<void> confirmBooking() async {
    if (!formKey.currentState!.validate()) return;

    if (selectedDate == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("اختر تاريخ الحجز")));
      return;
    }

    if (selectedTime == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("اختر وقت الحجز")));
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    setState(() {
      loading = true;
    });

    try {
      final appointment = AppointmentModel(
        id: "",
        userId: user.uid,
        doctorId: widget.doctor.id,
        doctorName: widget.doctor.name,
        doctorSpecialty: widget.doctor.specialty,
        patientName: patientNameController.text.trim(),
        phone: phoneController.text.trim(),
        condition: conditionController.text.trim(),
        date: formatDate(selectedDate!),
        time: selectedTime!,
        address: widget.doctor.address,
      );

      await FirebaseFirestore.instance
          .collection("appointments")
          .add(appointment.toMap());

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("تم تأكيد الحجز بنجاح")));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("حدث خطأ: $e")));
      }
    }

    if (mounted) {
      setState(() {
        loading = false;
      });
    }
  }

  InputDecoration decoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final doctor = widget.doctor;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          centerTitle: true,
          title: const Text(
            "احجز مع دكتورك",
            style: TextStyle(color: Colors.white, fontFamily: "Cairo"),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  elevation: 0,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(10),
                    leading: CircleAvatar(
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
                      style: const TextStyle(
                        fontFamily: "Cairo",
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      doctor.specialty,
                      style: const TextStyle(fontFamily: "Cairo"),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(doctor.rating.toStringAsFixed(0)),
                        const SizedBox(width: 4),
                        const Icon(Icons.star, color: Colors.amber, size: 18),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),
                const Text(
                  "-- ادخل بيانات الحجز --",
                  style: TextStyle(fontFamily: "Cairo", color: Colors.black54),
                ),
                const SizedBox(height: 16),

                const Text("اسم المريض", style: TextStyle(fontFamily: "Cairo")),
                const SizedBox(height: 6),
                TextFormField(
                  controller: patientNameController,
                  decoration: decoration("اسم المريض"),
                  validator: (value) =>
                      (value == null || value.isEmpty) ? "الاسم مطلوب" : null,
                ),

                const SizedBox(height: 16),
                const Text("رقم الهاتف", style: TextStyle(fontFamily: "Cairo")),
                const SizedBox(height: 6),
                TextFormField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: decoration("رقم الهاتف"),
                  validator: (value) => (value == null || value.isEmpty)
                      ? "رقم الهاتف مطلوب"
                      : null,
                ),

                const SizedBox(height: 16),
                const Text("وصف الحالة", style: TextStyle(fontFamily: "Cairo")),
                const SizedBox(height: 6),
                TextFormField(
                  controller: conditionController,
                  maxLines: 4,
                  decoration: decoration("وصف الحالة"),
                  validator: (value) => (value == null || value.isEmpty)
                      ? "وصف الحالة مطلوب"
                      : null,
                ),

                const SizedBox(height: 16),
                const Text(
                  "تاريخ الحجز",
                  style: TextStyle(fontFamily: "Cairo"),
                ),
                const SizedBox(height: 6),
                InkWell(
                  onTap: pickDate,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_today,
                          color: AppColors.primary,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          selectedDate == null
                              ? "اختر تاريخ الحجز"
                              : formatDate(selectedDate!),
                          style: const TextStyle(fontFamily: "Cairo"),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),
                const Text("وقت الحجز", style: TextStyle(fontFamily: "Cairo")),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: timeSlots.map((slot) {
                    final isSelected = selectedTime == slot;

                    return ChoiceChip(
                      label: Text(slot),
                      selected: isSelected,
                      selectedColor: AppColors.primary,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black87,
                      ),
                      onSelected: (_) {
                        setState(() {
                          selectedTime = slot;
                        });
                      },
                    );
                  }).toList(),
                ),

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
                    onPressed: loading ? null : confirmBooking,
                    child: loading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            "تأكيد الحجز",
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.white,
                              fontFamily: "Cairo",
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
