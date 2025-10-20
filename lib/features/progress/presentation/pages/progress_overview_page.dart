import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../providers/progress_providers.dart';
import '../state/progress_state.dart';
import '../../domain/entities/category_progress.dart';
import '../../domain/entities/performance_entry.dart';
import '../../domain/entities/weak_area.dart';

class ProgressOverviewPage extends ConsumerStatefulWidget {
  const ProgressOverviewPage({super.key});

  @override
  ConsumerState<ProgressOverviewPage> createState() =>
      _ProgressOverviewPageState();
}

class _ProgressOverviewPageState extends ConsumerState<ProgressOverviewPage> {
  @override
  void initState() {
    super.initState();
    // load data for current user
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        ref
            .read(progressNotifierProvider.notifier)
            .loadSummary(
              userId: uid,
              includeCategoryBreakdown: true,
              includeTrend: true,
            );
        // also fetch weak areas & breakdown explicitly if needed
        ref.read(progressNotifierProvider.notifier).loadWeakAreas(userId: uid);
        ref
            .read(progressNotifierProvider.notifier)
            .loadCategoryBreakdown(userId: uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(progressNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Progress')),
      body: RefreshIndicator(
        onRefresh: () async {
          final uid = FirebaseAuth.instance.currentUser?.uid;
          if (uid != null) {
            await ref
                .read(progressNotifierProvider.notifier)
                .loadSummary(
                  userId: uid,
                  includeCategoryBreakdown: true,
                  includeTrend: true,
                );
            await ref
                .read(progressNotifierProvider.notifier)
                .loadWeakAreas(userId: uid);
          }
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (state.status == ProgressStatus.loadingSummary)
              const LinearProgressIndicator(),
            const SizedBox(height: 8),
            _buildSummaryCard(state),
            const SizedBox(height: 16),
            _buildCategoryBreakdown(state.categoryBreakdown),
            const SizedBox(height: 16),
            _buildTrendCard(state.trend),
            const SizedBox(height: 16),
            _buildWeakAreas(state.weakAreas),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(ProgressState state) {
    final summary = state.summary;
    final attempts = summary?.totalPracticeAttempts ?? 0;
    final avg = summary?.overallAverageScore ?? 0.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Overview',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStat('Practice attempts', attempts.toString()),
                _buildStat('Avg score', '${avg.toStringAsFixed(1)}%'),
              ],
            ),
            if (state.status == ProgressStatus.error &&
                state.errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  state.errorMessage!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildCategoryBreakdown(List<CategoryProgress>? list) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'By category',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (list == null || list.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('No category data'),
              ),
            if (list != null) ...list.map((c) => _categoryTile(c)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _categoryTile(CategoryProgress c) {
    final pct = c.accuracy.clamp(0.0, 100.0) / 100.0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c.category.toString().split('.').last,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(value: pct, minHeight: 10),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${c.accuracy.toStringAsFixed(1)}%',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildTrendCard(List<PerformanceEntry>? trend) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Performance trend',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (trend == null || trend.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('No trend data'),
              ),
            if (trend != null && trend.isNotEmpty) _simpleTrendChart(trend),
          ],
        ),
      ),
    );
  }

  Widget _simpleTrendChart(List<PerformanceEntry> trend) {
    // show simple bar chart: each bar height proportional to score
    final maxBarHeight = 120.0;
    final items = trend.length > 12 ? trend.sublist(trend.length - 12) : trend;
    return SizedBox(
      height: maxBarHeight + 40,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: items.map((e) {
          final score = e.score.clamp(0.0, 100.0);
          final barH = (score / 100.0) * maxBarHeight;
          final label = DateFormat.Md().format(e.timestamp);
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    height: barH,
                    decoration: BoxDecoration(
                      color: Colors.blueAccent,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${score.toStringAsFixed(0)}%',
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildWeakAreas(List<WeakArea>? weakAreas) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Weak areas',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (weakAreas == null || weakAreas.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('No weak areas identified'),
              ),
            if (weakAreas != null && weakAreas.isNotEmpty)
              ...weakAreas.map((w) => _weakAreaTile(w)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _weakAreaTile(WeakArea w) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        w.category.toString().split('.').last,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        'Accuracy ${w.accuracy.toStringAsFixed(1)}% • Attempts ${w.attempts}',
      ),
      trailing: w.note != null
          ? IconButton(
              icon: const Icon(Icons.info_outline),
              onPressed: () => _showNote(w.note!),
            )
          : null,
    );
  }

  void _showNote(String note) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Note'),
        content: Text(note),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
