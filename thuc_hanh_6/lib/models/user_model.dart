import 'package:firebase_database/firebase_database.dart';

class UserModel {
  final String id, fullName, email, phone, role, status, createdAt;

  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.createdAt,
    this.role = 'User',
    this.status = 'Active',
  });

  factory UserModel.fromSnapshot(DataSnapshot snapshot) {
    final data = Map<String, dynamic>.from(snapshot.value as Map);
    return UserModel(
      id: snapshot.key!,
      fullName: data['fullName'],
      email: data['email'],
      phone: data['phone'],
      role: data['role'],
      status: data['status'],
      createdAt: data['createdAt'],
    );
  }

  Map<String, String> toMap() => {
    'fullName': fullName,
    'email': email,
    'phone': phone,
    'role': role,
    'status': status,
    'createdAt': createdAt,
  };
}
