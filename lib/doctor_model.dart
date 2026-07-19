class DoctorModel {
  final String id;
  final String name;
  final String specialty;
  final double rating;
  final String imageUrl;
  final String bio;
  final String phone1;
  final String phone2;
  final String email;
  final String address;
  final String workingHours;

  const DoctorModel({
    required this.id,
    required this.name,
    required this.specialty,
    required this.rating,
    required this.imageUrl,
    required this.bio,
    required this.phone1,
    required this.phone2,
    required this.email,
    required this.address,
    required this.workingHours,
  });

  factory DoctorModel.fromMap(String id, Map<String, dynamic> map) {
    return DoctorModel(
      id: id,
      name: map['name'] ?? '',
      specialty: map['specialty'] ?? '',
      rating: (map['rating'] ?? 0).toDouble(),
      imageUrl: map['imageUrl'] ?? '',
      bio: map['bio'] ?? '',
      phone1: map['phone1'] ?? '',
      phone2: map['phone2'] ?? '',
      email: map['email'] ?? '',
      address: map['address'] ?? '',
      workingHours: map['workingHours'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'specialty': specialty,
      'rating': rating,
      'imageUrl': imageUrl,
      'bio': bio,
      'phone1': phone1,
      'phone2': phone2,
      'email': email,
      'address': address,
      'workingHours': workingHours,
    };
  }
}
