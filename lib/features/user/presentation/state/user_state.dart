import 'package:equatable/equatable.dart';
import '../../domain/entities/user_profile.dart';

enum UserStatus { initial, loading, authenticated, unauthenticated, error }

class UserState extends Equatable {
  final UserStatus status;
  final UserProfile? user;
  final String? errorMessage;

  const UserState({
    this.status = UserStatus.initial,
    this.user,
    this.errorMessage,
  });

  UserState copyWith({
    UserStatus? status,
    UserProfile? user,
    String? errorMessage,
  }) {
    return UserState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, user, errorMessage];
}
