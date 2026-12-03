class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    this.phoneNumber = '',
    this.birthDate = '',
    this.gender = '',
    this.location = '',
    this.interests = const [],
  });

  final String id;
  final String name;
  final String email;
  final String phoneNumber;
  final String birthDate;
  final String gender;
  final String location;
  final List<String> interests;

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final rawInterests = json['interests'];

    return UserProfile(
      id: (json['id'] ?? '').toString(),
      name: (json['full_name'] ?? json['name'] ?? 'مستخدم ArtHub').toString(),
      email: (json['email'] ?? '').toString(),
      phoneNumber: (json['phone_number'] ?? json['phoneNumber'] ?? '').toString(),
      birthDate: (json['birth_date'] ?? json['birthDate'] ?? '').toString(),
      gender: (json['gender'] ?? '').toString(),
      location: (json['city'] ?? json['location'] ?? 'المدينة المنورة').toString(),
      interests: rawInterests is List
          ? rawInterests.map((item) => item.toString()).toList()
          : const <String>[],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': name,
      'email': email,
      'phone_number': phoneNumber,
      'birth_date': birthDate,
      'gender': gender,
      'city': location,
    };
  }

  UserProfile copyWith({
    String? id,
    String? name,
    String? email,
    String? phoneNumber,
    String? birthDate,
    String? gender,
    String? location,
    List<String>? interests,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      birthDate: birthDate ?? this.birthDate,
      gender: gender ?? this.gender,
      location: location ?? this.location,
      interests: interests ?? this.interests,
    );
  }
}
