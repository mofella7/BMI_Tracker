class UserModel {
  final String uid;
  final String email;
  final String name;
  final int age;
  final String sex; // 'male' or 'female'
  final double heightCm;

  UserModel({
    required this.uid,
    required this.email,
    required this.name,
    required this.age,
    required this.sex,
    required this.heightCm,
  });

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'age': age,
      'sex': sex,
      'heightCm': heightCm,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] ?? '',
      email: json['email'] ?? '',
      name: json['name'] ?? '',
      age: json['age'] ?? 0,
      sex: json['sex'] ?? 'male',
      heightCm: (json['heightCm'] ?? 0).toDouble(),
    );
  }
}
