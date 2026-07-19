import 'package:cloud_firestore/cloud_firestore.dart';

class AppointmentModel {
  final String id;
  final String userId;
  final String doctorId;
  final String doctorName;
  final String doctorSpecialty;
  final String patientName;
  final String phone;
  final String condition;
  final String date;
  final String time;
  final String address;
  final Timestamp? createdAt;

  const AppointmentModel({
    required this.id,
    required this.userId,
    required this.doctorId,
    required this.doctorName,
    required this.doctorSpecialty,
    required this.patientName,
    required this.phone,
    required this.condition,
    required this.date,
    required this.time,
    required this.address,
    this.createdAt,
  });

  factory AppointmentModel.fromMap(String id, Map<String, dynamic> map) {
    return AppointmentModel(
      id: id,
      userId: map['userId'] ?? '',
      doctorId: map['doctorId'] ?? '',
      doctorName: map['doctorName'] ?? '',
      doctorSpecialty: map['doctorSpecialty'] ?? '',
      patientName: map['patientName'] ?? '',
      phone: map['phone'] ?? '',
      condition: map['condition'] ?? '',
      date: map['date'] ?? '',
      time: map['time'] ?? '',
      address: map['address'] ?? '',
      createdAt: map['createdAt'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'doctorId': doctorId,
      'doctorName': doctorName,
      'doctorSpecialty': doctorSpecialty,
      'patientName': patientName,
      'phone': phone,
      'condition': condition,
      'date': date,
      'time': time,
      'address': address,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
