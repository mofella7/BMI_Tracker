import 'package:cloud_firestore/cloud_firestore.dart';

class BmiEntry {
  final String id;
  final String userId;
  final String sex; // 'male' or 'female'
  final int age;
  final double heightCm;
  final double weightKg;
  final double bmi;
  final String category;
  final DateTime createdAt;

  BmiEntry({
    required this.id,
    required this.userId,
    required this.sex,
    required this.age,
    required this.heightCm,
    required this.weightKg,
    required this.bmi,
    required this.category,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'sex': sex,
      'age': age,
      'heightCm': heightCm,
      'weightKg': weightKg,
      'bmi': bmi,
      'category': category,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory BmiEntry.fromJson(Map<String, dynamic> json) {
    return BmiEntry(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      sex: json['sex'] ?? 'male',
      age: json['age'] ?? 0,
      heightCm: (json['heightCm'] ?? 0).toDouble(),
      weightKg: (json['weightKg'] ?? 0).toDouble(),
      bmi: (json['bmi'] ?? 0).toDouble(),
      category: json['category'] ?? 'Unknown',
      createdAt: (json['createdAt'] as Timestamp).toDate(),
    );
  }
}
