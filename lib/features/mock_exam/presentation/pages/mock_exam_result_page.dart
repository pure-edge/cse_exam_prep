import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/mock_exam_providers.dart';

class MockExamResultPage extends ConsumerWidget {
  const MockExamResultPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(mockExamNotifierProvider);
    final result = state.lastResult;

    return Scaffold(
      appBar: AppBar(title: const Text('Exam Results')),
      body: Center(
        child: result == null
            ? const Text('No result available')
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Overall Score', style: TextStyle(fontSize: 20)),
                  const SizedBox(height: 12),
                  Text(
                    '${result.overallScore.toStringAsFixed(1)}%',
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.popUntil(context, (route) => route.isFirst);
                    },
                    child: const Text('Back to Dashboard'),
                  ),
                ],
              ),
      ),
    );
  }
}
