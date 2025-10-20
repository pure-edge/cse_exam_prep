import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:form_builder_validators/form_builder_validators.dart';

import 'package:cse_exam_prep_app/features/mock_exam/domain/entities/question.dart';
import 'package:cse_exam_prep_app/features/mock_exam/domain/entities/category.dart';

import '../providers/question_bank_providers.dart';
import '../state/question_bank_state.dart';

class QuestionPracticePage extends ConsumerStatefulWidget {
  final QuestionCategory category;
  const QuestionPracticePage({required this.category, super.key});

  @override
  ConsumerState<QuestionPracticePage> createState() =>
      _QuestionPracticePageState();
}

class _QuestionPracticePageState extends ConsumerState<QuestionPracticePage> {
  final _formKey = GlobalKey<FormBuilderState>();
  int _index = 0;
  List<Question> _questions = [];
  Set<String> _markedForReview = {};
  bool _showingFeedback = false;
  String? _lastSelected;
  bool _lastCorrect = false;

  @override
  void initState() {
    super.initState();
    // load questions for the category
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(questionBankNotifierProvider.notifier)
          .loadByCategory(widget.category);
    });
    // listen for updates
    ref.listen<QuestionBankState>(questionBankNotifierProvider, (prev, next) {
      if (next.status == QuestionBankStatus.loaded && next.questions != null) {
        setState(() {
          _questions = next.questions!;
          _index = 0;
        });
      } else if (next.status == QuestionBankStatus.error &&
          next.errorMessage != null) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(next.errorMessage!)));
        }
      }
    });
  }

  Future<void> _submitAnswerForCurrent() async {
    final form = _formKey.currentState;
    form?.save();
    final values = form?.value ?? {};
    final fieldName = 'q_${_questions[_index].id}';
    final selected = values[fieldName] as String?;
    if (selected == null) {
      // require an answer (instant feedback flow)
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Select an option')));
      return;
    }

    final question = _questions[_index];
    final isCorrect = selected == question.correctOptionId;

    // save attempt to Firestore (practice_attempts)
    final userId = FirebaseAuth.instance.currentUser?.uid;
    try {
      await FirebaseFirestore.instance.collection('practice_attempts').add({
        'userId': userId ?? 'anonymous',
        'questionId': question.id,
        'category': question.category.toString().split('.').last,
        'isCorrect': isCorrect,
        'selectedOptionId': selected,
        'answeredAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      // best-effort; ignore errors but could log
    }

    setState(() {
      _lastSelected = selected;
      _lastCorrect = isCorrect;
      _showingFeedback = true;
    });

    // show feedback bottom sheet with explanation and option to mark for review
    await showModalBottomSheet(
      context: context,
      builder: (ctx) => _buildFeedbackSheet(question, isCorrect),
      isScrollControlled: true,
    );

    // after feedback dismissed, move to next question or finish
    if (!mounted) return;
    setState(() {
      _showingFeedback = false;
      _lastSelected = null;
    });

    if (_index < _questions.length - 1) {
      setState(() => _index++);
    } else {
      // finished set -> show summary dialog
      await showDialog(
        context: context,
        builder: (ctx) {
          final total = _questions.length;
          // We can compute correct count by querying practice_attempts but use in-memory by re-evaluating simple pass:
          // For simplicity show generic completion message
          return AlertDialog(
            title: const Text('Practice complete'),
            content: Text(
              'You completed $total questions. Marked for review: ${_markedForReview.length}',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('OK'),
              ),
            ],
          );
        },
      );
      if (!mounted) return;
      Navigator.pop(context); // return to dashboard / previous
    }

    // reset form state for next question
    _formKey.currentState?.reset();
  }

  Widget _buildFeedbackSheet(Question question, bool isCorrect) {
    return Padding(
      padding: MediaQuery.of(context).viewInsets,
      child: Wrap(
        children: [
          ListTile(
            leading: Icon(
              isCorrect ? Icons.check_circle : Icons.cancel,
              color: isCorrect ? Colors.green : Colors.red,
            ),
            title: Text(isCorrect ? 'Correct' : 'Incorrect'),
            subtitle: Text(
              'Selected: ${_lastSelected ?? ''}    Correct: ${question.correctOptionId}',
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              question.explanation ?? 'No explanation provided.',
              style: const TextStyle(fontSize: 14),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
            child: Row(
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.flag),
                  label: Text(
                    _markedForReview.contains(question.id)
                        ? 'Marked'
                        : 'Mark for Review',
                  ),
                  onPressed: _markedForReview.contains(question.id)
                      ? null
                      : () async {
                          // persist mark for review under collection 'user_marks' with userId
                          final userId = FirebaseAuth.instance.currentUser?.uid;
                          try {
                            await FirebaseFirestore.instance
                                .collection('user_marks')
                                .add({
                                  'userId': userId ?? 'anonymous',
                                  'questionId': question.id,
                                  'category': question.category
                                      .toString()
                                      .split('.')
                                      .last,
                                  'markedAt': FieldValue.serverTimestamp(),
                                });
                            setState(() => _markedForReview.add(question.id));
                            if (mounted)
                              Navigator.pop(
                                context,
                              ); // close sheet after marking
                          } catch (e) {
                            if (mounted)
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Failed to mark')),
                              );
                          }
                        },
                ),
                const SizedBox(width: 12),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Continue'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(questionBankNotifierProvider);

    if (state.status == QuestionBankStatus.loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Practice')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Practice')),
        body: const Center(child: Text('No questions found for this category')),
      );
    }

    final question = _questions[_index];
    final fieldName = 'q_${question.id}';

    return Scaffold(
      appBar: AppBar(
        title: Text('Practice — ${widget.category.toString().split('.').last}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: FormBuilder(
          key: _formKey,
          child: ListView(
            children: [
              Text(
                'Question ${_index + 1} of ${_questions.length}',
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 8),
              Text(question.text, style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 12),
              FormBuilderRadioGroup<String>(
                name: fieldName,
                validator: FormBuilderValidators.compose([
                  FormBuilderValidators.required(errorText: 'Select an option'),
                ]),
                options: question.options
                    .map(
                      (o) => FormBuilderFieldOption(
                        value: o.id,
                        child: Text(o.text),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _showingFeedback ? null : _submitAnswerForCurrent,
                child: const Text('Submit Answer'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () {
                  // Quick toggle mark/unmark locally (but persisted when used from feedback)
                  setState(() {
                    if (_markedForReview.contains(question.id))
                      _markedForReview.remove(question.id);
                    else
                      _markedForReview.add(question.id);
                  });
                },
                child: Text(
                  _markedForReview.contains(question.id)
                      ? 'Unmark for Review'
                      : 'Mark for Review',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
