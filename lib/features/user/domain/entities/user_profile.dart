import 'package:equatable/equatable.dart';

enum ExamLevel { professional, subProfessional }

/// Added user roles for authorization
enum UserRole { client, admin, reviewer }

class UserProfile extends Equatable {
  final String id;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final ExamLevel? examLevel;
  final DateTime? examDate;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final UserRole role; // new required role field

  const UserProfile({
    required this.id,
    required this.email,
    this.displayName,
    this.photoUrl,
    this.examLevel,
    this.examDate,
    this.createdAt,
    this.updatedAt,
    this.role = UserRole.client, // default to client
  });

  UserProfile copyWith({
    String? id,
    String? email,
    String? displayName,
    String? photoUrl,
    ExamLevel? examLevel,
    DateTime? examDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    UserRole? role,
  }) {
    return UserProfile(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      examLevel: examLevel ?? this.examLevel,
      examDate: examDate ?? this.examDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      role: role ?? this.role,
    );
  }

  @override
  List<Object?> get props => [
    id,
    email,
    displayName,
    photoUrl,
    examLevel,
    examDate,
    createdAt,
    updatedAt,
    role,
  ];
}
