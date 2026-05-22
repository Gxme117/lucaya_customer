import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final int    id;
  final String fullName;
  final String email;
  final String? phone;
  final String role;
  final bool   isActive;
  final bool   isVerified;
  final String? avatarUrl;

  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone,
    required this.role,
    required this.isActive,
    required this.isVerified,
    this.avatarUrl,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id:         json['id'] as int,
    fullName:   json['full_name'] as String,
    email:      json['email'] as String,
    phone:      json['phone'] as String?,
    role:       json['role'] as String,
    isActive:   json['is_active'] as bool,
    isVerified: json['is_verified'] as bool,
    avatarUrl:  json['avatar_url'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id':         id,
    'full_name':  fullName,
    'email':      email,
    'phone':      phone,
    'role':       role,
    'is_active':  isActive,
    'is_verified': isVerified,
    'avatar_url': avatarUrl,
  };

  String get initials {
    final parts = fullName.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return fullName.isNotEmpty ? fullName[0].toUpperCase() : '?';
  }

  @override
  List<Object?> get props => [id, email, role];
}
