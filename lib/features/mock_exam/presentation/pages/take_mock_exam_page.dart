import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/exam_type.dart';
import '../providers/mock_exam_providers.dart';
import '../state/mock_exam_state.dart';
import 'mock_exam_page.dart';

class TakeMockExamPage extends ConsumerWidget {
  const TakeMockExamPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(mockExamNotifierProvider.notifier);

    Future<void> _startExam(ExamType type) async {
      await notifier.loadMockExam(type: type);
      // after load, navigator to exam page (notifier/state holds the exam)
      if (ref.read(mockExamNotifierProvider).status == MockExamStatus.loaded) {
        if (!context.mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MockExamPage()),
        );
      } else {
        // show error if any
        final err = ref.read(mockExamNotifierProvider).errorMessage;
        if (!context.mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(err ?? 'Failed to load exam')));
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Take Mock Exam')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text('Choose exam type', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _startExam(ExamType.professional),
              child: const Text('Professional'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => _startExam(ExamType.subProfessional),
              child: const Text('Sub-Professional'),
            ),
          ],
        ),
      ),
    );
  }
}
