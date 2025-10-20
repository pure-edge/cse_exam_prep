import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../data/datasources/mock_exam_remote_datasource.dart';
import '../../data/datasources/mock_exam_remote_datasource_firebase.dart';
import '../../data/repositories/mock_exam_repository_impl.dart';
import '../../domain/repositories/mock_exam_repository.dart';
import '../../domain/usecases/fetch_mock_exam.dart';
import '../../domain/usecases/submit_exam.dart';
import '../../domain/usecases/get_exam_result.dart';
import '../../domain/usecases/fetch_user_attempts.dart';
import '../notifier/mock_exam_notifier.dart';
import '../state/mock_exam_state.dart';

final firestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
);

final mockExamRemoteDataSourceProvider = Provider<MockExamRemoteDataSource>((
  ref,
) {
  return MockExamRemoteDataSourceFirebase(
    firestore: ref.read(firestoreProvider),
  );
});

final mockExamRepositoryProvider = Provider<MockExamRepository>((ref) {
  return MockExamRepositoryImpl(
    remote: ref.read(mockExamRemoteDataSourceProvider),
  );
});

final fetchMockExamUsecaseProvider = Provider<FetchMockExam>((ref) {
  return FetchMockExam(ref.read(mockExamRepositoryProvider));
});

final submitExamUsecaseProvider = Provider<SubmitExam>((ref) {
  return SubmitExam(ref.read(mockExamRepositoryProvider));
});

final getExamResultUsecaseProvider = Provider<GetExamResult>((ref) {
  return GetExamResult(ref.read(mockExamRepositoryProvider));
});

final fetchUserAttemptsUsecaseProvider = Provider<FetchUserAttempts>((ref) {
  return FetchUserAttempts(ref.read(mockExamRepositoryProvider));
});

final mockExamNotifierProvider =
    StateNotifierProvider<MockExamNotifier, MockExamState>((ref) {
      return MockExamNotifier(
        fetchMockExamUsecase: ref.read(fetchMockExamUsecaseProvider),
        submitExamUsecase: ref.read(submitExamUsecaseProvider),
        getExamResultUsecase: ref.read(getExamResultUsecaseProvider),
        fetchUserAttemptsUsecase: ref.read(fetchUserAttemptsUsecaseProvider),
      );
    });
