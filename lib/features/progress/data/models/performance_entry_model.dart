import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/performance_entry.dart';

class PerformanceEntryModel extends PerformanceEntry {
  const PerformanceEntryModel({
    required DateTime timestamp,
    required double score,
    required int attempts,
  }) : super(timestamp: timestamp, score: score, attempts: attempts);

  factory PerformanceEntryModel.fromMap(Map<String, dynamic> map) {
    DateTime parseTs(dynamic v) {
      if (v == null) return DateTime.now();
      if (v is Timestamp) return v.toDate();
      return DateTime.parse(v.toString());
    }

    return PerformanceEntryModel(
      timestamp: parseTs(map['timestamp']),
      score: (map['score'] as num?)?.toDouble() ?? 0.0,
      attempts: (map['attempts'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
    'timestamp': Timestamp.fromDate(timestamp),
    'score': score,
    'attempts': attempts,
  };
}
