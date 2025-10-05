import 'package:dartz/dartz.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cse_exam_prep_app/core/error/failure.dart';
import '../../../mock_exam/domain/entities/category.dart';
import '../../domain/entities/category_progress.dart';
import '../../domain/entities/performance_entry.dart';
import '../../domain/entities/progress_summary.dart';
import '../../domain/entities/weak_area.dart';
import '../../domain/repositories/progress_repository.dart';
import '../datasources/progress_remote_datasource.dart';
import '../models/progress_summary_model.dart';

class ProgressRepositoryImpl implements ProgressRepository {
  final ProgressRemoteDataSource remote;
  ProgressRepositoryImpl({required this.remote});

  @override
  Future<Either<Failure, ProgressSummary>> getProgressSummary({
    required String userId,
    bool includeCategoryBreakdown = false,
    bool includeTrend = false,
  }) async {
    try {
      final ProgressSummaryModel model = await remote.getProgressSummary(
        userId: userId,
        includeCategoryBreakdown: includeCategoryBreakdown,
        includeTrend: includeTrend,
      );
      return Right(model);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<CategoryProgress>>> getCategoryBreakdown({
    required String userId,
  }) async {
    try {
      final list = await remote.getCategoryBreakdown(userId: userId);
      return Right(list);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<PerformanceEntry>>> fetchTrend({
    required String userId,
    DateTime? from,
    DateTime? to,
  }) async {
    try {
      final list = await remote.fetchTrend(userId: userId, from: from, to: to);
      return Right(list);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<WeakArea>>> getWeakAreas({
    required String userId,
    int? limit,
  }) async {
    try {
      final list = await remote.getWeakAreas(userId: userId, limit: limit);
      return Right(list);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<PerformanceEntry>>> fetchCategoryHistory({
    required String userId,
    required QuestionCategory category,
    DateTime? from,
    DateTime? to,
    int? limit,
  }) async {
    try {
      final list = await remote.fetchCategoryHistory(
        userId: userId,
        category: category.toString().split('.').last,
        from: from,
        to: to,
        limit: limit,
      );
      return Right(list);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
