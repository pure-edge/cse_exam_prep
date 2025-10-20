import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'question_practice_page.dart';
import 'package:cse_exam_prep_app/features/mock_exam/domain/entities/category.dart'
    as exam_category;

class PracticeCategorySelectionPage extends ConsumerWidget {
  const PracticeCategorySelectionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ensure provider exists; actual loading happens in practice page
    return Scaffold(
      appBar: AppBar(title: const Text('Practice by Category')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text('Select category', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                children: [
                  _categoryTile(
                    context,
                    exam_category.QuestionCategory.verbal,
                    'Verbal',
                  ),
                  _categoryTile(
                    context,
                    exam_category.QuestionCategory.numerical,
                    'Numerical',
                  ),
                  _categoryTile(
                    context,
                    exam_category.QuestionCategory.analytical,
                    'Analytical',
                  ),
                  _categoryTile(
                    context,
                    exam_category.QuestionCategory.generalInfo,
                    'General Info',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _categoryTile(
    BuildContext context,
    exam_category.QuestionCategory category,
    String title,
  ) {
    return Card(
      child: ListTile(
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => QuestionPracticePage(category: category),
            ),
          );
        },
      ),
    );
  }
}
