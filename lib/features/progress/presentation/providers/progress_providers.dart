import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../data/datasources/progress_remote_datasource.dart';
import '../../data/datasources/progress_remote_datasource_firebase.dart';
import '../../data/repositories/progress_repository_impl.dart';
import '../../domain/repositories/progress_repository.dart';

import '../../domain/usecases/get_progress_summary.dart';
import '../../domain/usecases/fetch_category_breakdown.dart';
import '../../domain/usecases/fetch_trend.dart';
import '../../domain/usecases/get_weak_areas.dart';
import '../../domain/usecases/fetch_category_history.dart';

import '../notifier/progress_notifier.dart';
import '../state/progress_state.dart';

final firestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
);

final progressRemoteDataSourceProvider = Provider<ProgressRemoteDataSource>((
  ref,
) {
  return ProgressRemoteDataSourceFirebase(
    firestore: ref.read(firestoreProvider),
  );
});

final progressRepositoryProvider = Provider<ProgressRepository>((ref) {
  return ProgressRepositoryImpl(
    remote: ref.read(progressRemoteDataSourceProvider),
  );
});

final getProgressSummaryUsecaseProvider = Provider<GetProgressSummary>((ref) {
  return GetProgressSummary(ref.read(progressRepositoryProvider));
});

final fetchCategoryBreakdownUsecaseProvider = Provider<FetchCategoryBreakdown>((
  ref,
) {
  return FetchCategoryBreakdown(ref.read(progressRepositoryProvider));
});

final fetchTrendUsecaseProvider = Provider<FetchTrend>((ref) {
  return FetchTrend(ref.read(progressRepositoryProvider));
});

final getWeakAreasUsecaseProvider = Provider<GetWeakAreas>((ref) {
  return GetWeakAreas(ref.read(progressRepositoryProvider));
});

final fetchCategoryHistoryUsecaseProvider = Provider<FetchCategoryHistory>((
  ref,
) {
  return FetchCategoryHistory(ref.read(progressRepositoryProvider));
});

final progressNotifierProvider =
    StateNotifierProvider<ProgressNotifier, ProgressState>((ref) {
      return ProgressNotifier(
        getProgressSummary: ref.read(getProgressSummaryUsecaseProvider),
        fetchCategoryBreakdown: ref.read(fetchCategoryBreakdownUsecaseProvider),
        fetchTrend: ref.read(fetchTrendUsecaseProvider),
        getWeakAreas: ref.read(getWeakAreasUsecaseProvider),
        fetchCategoryHistory: ref.read(fetchCategoryHistoryUsecaseProvider),
      );
    });
