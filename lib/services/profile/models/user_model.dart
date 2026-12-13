// ignore_for_file: constant_identifier_names

enum UserRole {
  ADMIN,
  FARMER,
  VET,
  BUYER;

  String toJson() => name;
  static UserRole fromJson(String json) {
    final normalized = json.trim().toUpperCase();
    return values.firstWhere(
      (role) => role.name == normalized,
      orElse: () => UserRole.FARMER,
    );
  }
}

class User {
  final String id; // UUID from auth.users
  final UserRole role;
  final String? title;
  final String firstName;
  final String lastName;
  final DateTime? birthDate;
  final String? mobilePhone;
  final String? address;
  final String? province;
  final bool isDldVerified;
  final DateTime? dldVerifiedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  User({
    required this.id,
    this.role = UserRole.FARMER,
    this.title,
    required this.firstName,
    required this.lastName,
    this.birthDate,
    this.mobilePhone,
    this.address,
    this.province,
    this.isDldVerified = false,
    this.dldVerifiedAt,
    this.createdAt,
    this.updatedAt,
  });

  String get fullName => '$firstName $lastName';

  User copyWith({
    String? id,
    UserRole? role,
    String? title,
    String? firstName,
    String? lastName,
    DateTime? birthDate,
    String? mobilePhone,
    String? address,
    String? province,
    bool? isDldVerified,
    DateTime? dldVerifiedAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      role: role ?? this.role,
      title: title ?? this.title,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      birthDate: birthDate ?? this.birthDate,
      mobilePhone: mobilePhone ?? this.mobilePhone,
      address: address ?? this.address,
      province: province ?? this.province,
      isDldVerified: isDldVerified ?? this.isDldVerified,
      dldVerifiedAt: dldVerifiedAt ?? this.dldVerifiedAt,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // fromMap
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id']?.toString() ?? '',
      role: UserRole.fromJson(map['role']?.toString() ?? 'FARMER'),
      title: map['title']?.toString(),
      firstName: map['first_name']?.toString() ?? '',
      lastName: map['last_name']?.toString() ?? '',
      birthDate: map['birth_date'] != null
          ? DateTime.tryParse(map['birth_date'].toString())
          : null,
      mobilePhone: map['mobile_phone']?.toString(),
      address: map['address']?.toString(),
      province: map['province']?.toString(),
      isDldVerified: map['is_dld_verified'] == true,
      dldVerifiedAt: map['dld_verified_at'] != null
          ? DateTime.tryParse(map['dld_verified_at'].toString())
          : null,
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString())
          : null,
      updatedAt: map['updated_at'] != null
          ? DateTime.tryParse(map['updated_at'].toString())
          : null,
    );
  }

  // toMap for insertion
  Map<String, dynamic> toMapForInsert() {
    final map = toMap();
    map.remove('id');
    map.remove('created_at');
    map.remove('updated_at');
    return map;
  }

  // toMap
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'role': role.toJson(),
      'title': title,
      'first_name': firstName,
      'last_name': lastName,
      'birth_date': birthDate?.toIso8601String().substring(0, 10),
      'mobile_phone': mobilePhone,
      'address': address,
      'province': province,
      'is_dld_verified': isDldVerified,
      'dld_verified_at': dldVerifiedAt?.toIso8601String(),
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}
