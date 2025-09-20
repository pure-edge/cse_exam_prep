import 'package:equatable/equatable.dart';

class PerformanceEntry extends Equatable {
  final DateTime timestamp;
  final double score; // 0-100
  final int attempts; // attempts in that period (optional aggregation bucket)

  const PerformanceEntry({
    required this.timestamp,
    required this.score,
    required this.attempts,
  });

  @override
  List<Object?> get props => [timestamp, score, attempts];
}
