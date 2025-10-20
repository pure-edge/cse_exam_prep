import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:form_builder_validators/form_builder_validators.dart';

import '../../domain/entities/exam_submission.dart';
import '../providers/mock_exam_providers.dart';
import '../state/mock_exam_state.dart';
import 'mock_exam_result_page.dart';

class MockExamPage extends ConsumerStatefulWidget {
  const MockExamPage({super.key});

  @override
  ConsumerState<MockExamPage> createState() => _MockExamPageState();
}

class _MockExamPageState extends ConsumerState<MockExamPage> {
  final _formKey = GlobalKey<FormBuilderState>();
  Timer? _timer;
  int _remainingSeconds = 0;
  late DateTime _startedAt;

  @override
  void initState() {
    super.initState();
    final state = ref.read(mockExamNotifierProvider);
    final exam = state.currentExam;
    _startedAt = DateTime.now();
    _remainingSeconds = (exam?.durationMinutes ?? 0) * 60;
    // listen for submit completion to navigate to results
    ref.listen<MockExamState>(mockExamNotifierProvider, (prev, next) {
      if (next.status == MockExamStatus.submitted && mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MockExamResultPage()),
        );
      } else if (next.status == MockExamStatus.error &&
          next.errorMessage != null &&
          mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(next.errorMessage!)));
      }
    });
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    if (_remainingSeconds <= 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() {
        _remainingSeconds = _remainingSeconds - 1;
      });
      if (_remainingSeconds <= 0) {
        _timer?.cancel();
        _autoSubmit();
      }
    });
  }

  String _formatTime(int secs) {
    final minutes = (secs ~/ 60).toString().padLeft(2, '0');
    final seconds = (secs % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  Future<void> _autoSubmit() async {
    final form = _formKey.currentState;
    form?.save();
    await _submitAnswers();
  }

  Future<void> _submitAnswers() async {
    final form = _formKey.currentState;
    final values = form?.value ?? {};
    final answers = <String, String>{};
    // form field names: 'q_<questionId>'
    values.forEach((k, v) {
      if (k.startsWith('q_') && v != null) {
        final qid = k.substring(2);
        answers[qid] = v.toString();
      }
    });

    final exam = ref.read(mockExamNotifierProvider).currentExam;
    if (exam == null) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('No exam loaded')));
      return;
    }

    final userId = FirebaseAuth.instance.currentUser?.uid ?? '';

    final submission = ExamSubmission(
      mockExamId: exam.id,
      userId: userId,
      answers: answers,
      startedAt: _startedAt,
      submittedAt: DateTime.now(),
    );

    await ref.read(mockExamNotifierProvider.notifier).submitExam(submission);
    // navigation handled by listener set in initState
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(mockExamNotifierProvider);
    final exam = state.currentExam;

    if (exam == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Exam')),
        body: const Center(child: Text('No exam loaded')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mock Exam'),
        actions: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Center(child: Text(_formatTime(_remainingSeconds))),
          ),
        ],
      ),
      body: FormBuilder(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            Text(
              'Exam: ${exam.type.toString().split('.').last}',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              'Questions: ${exam.questions.length}   Duration: ${exam.durationMinutes} min',
            ),
            const SizedBox(height: 16),
            ...exam.questions.map((q) {
              final fieldName = 'q_${q.id}';
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(q.text, style: const TextStyle(fontSize: 16)),
                      const SizedBox(height: 8),
                      FormBuilderRadioGroup<String>(
                        name: fieldName,
                        options: q.options
                            .map(
                              (o) => FormBuilderFieldOption(
                                value: o.id,
                                child: Text(o.text),
                              ),
                            )
                            .toList(),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                        ),
                        validator: FormBuilderValidators.compose(
                          [],
                        ), // optional: require answer
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: state.status == MockExamStatus.submitting
                  ? null
                  : () async {
                      // confirm submit
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Submit exam'),
                          content: const Text(
                            'Are you sure you want to submit?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text('Submit'),
                            ),
                          ],
                        ),
                      );
                      if (ok == true) {
                        _timer?.cancel();
                        await _submitAnswers();
                      }
                    },
              child: Text(
                state.status == MockExamStatus.submitting
                    ? 'Submitting...'
                    : 'Submit Exam',
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
