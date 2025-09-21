import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/user_profile.dart';

class UserModel extends UserProfile {
  const UserModel({
    required String id,
    required String email,
    String? displayName,
    String? photoUrl,
    ExamLevel? examLevel,
    DateTime? examDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    required UserRole role,
  }) : super(
         id: id,
         email: email,
         displayName: displayName,
         photoUrl: photoUrl,
         examLevel: examLevel,
         examDate: examDate,
         createdAt: createdAt,
         updatedAt: updatedAt,
         role: role,
       );

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    ExamLevel? parseExamLevel(String? s) {
      if (s == null) return null;
      switch (s) {
        case 'professional':
          return ExamLevel.professional;
        case 'subProfessional':
        case 'sub_professional':
          return ExamLevel.subProfessional;
        default:
          return null;
      }
    }

    UserRole parseRole(String? s) {
      switch (s) {
        case 'admin':
          return UserRole.admin;
        case 'reviewer':
          return UserRole.reviewer;
        case 'client':
        default:
          return UserRole.client;
      }
    }

    DateTime? parseTimestampOrIso(dynamic value) {
      if (value == null) return null;
      if (value is Timestamp) return value.toDate();
      try {
        return DateTime.parse(value.toString());
      } catch (_) {
        return null;
      }
    }

    return UserModel(
      id: id,
      email: map['email'] as String? ?? '',
      displayName: map['displayName'] as String?,
      photoUrl: map['photoUrl'] as String?,
      examLevel: parseExamLevel(map['examLevel'] as String?),
      examDate: parseTimestampOrIso(map['examDate']),
      createdAt: parseTimestampOrIso(map['createdAt']),
      updatedAt: parseTimestampOrIso(map['updatedAt']),
      role: parseRole(map['role'] as String?),
    );
  }

  factory UserModel.fromFirestore(DocumentSnapshot doc) =>
      UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);

  factory UserModel.fromEntity(UserProfile e) {
    return UserModel(
      id: e.id,
      email: e.email,
      displayName: e.displayName,
      photoUrl: e.photoUrl,
      examLevel: e.examLevel,
      examDate: e.examDate,
      createdAt: e.createdAt,
      updatedAt: e.updatedAt,
      role: e.role,
    );
  }

  Map<String, dynamic> toMap() {
    String? examLevelToString(ExamLevel? e) {
      if (e == null) return null;
      switch (e) {
        case ExamLevel.professional:
          return 'professional';
        case ExamLevel.subProfessional:
          return 'subProfessional';
      }
    }

    String roleToString(UserRole r) {
      switch (r) {
        case UserRole.admin:
          return 'admin';
        case UserRole.reviewer:
          return 'reviewer';
        case UserRole.client:
          return 'client';
      }
    }

    return {
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'examLevel': examLevelToString(examLevel),
      'examDate': examDate?.toIso8601String(),
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : null,
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'role': roleToString(role),
    }..removeWhere((key, value) => value == null);
  }
}
