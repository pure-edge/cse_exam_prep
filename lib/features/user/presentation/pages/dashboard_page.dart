import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/user_providers.dart';
import 'package:intl/intl.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  String _formatDuration(Duration d) {
    if (d.inDays > 0) return '${d.inDays} days';
    if (d.inHours > 0) return '${d.inHours} hours';
    if (d.inMinutes > 0) return '${d.inMinutes} minutes';
    return 'soon';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(userNotifierProvider.notifier);
    final state = ref.watch(userNotifierProvider);
    final profile = state.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            onPressed: () async {
              await notifier.logout();
              Navigator.popUntil(context, (route) => route.isFirst);
            },
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Center(
        child: profile == null
            ? const Text('No profile available')
            : Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 36,
                      child: Text(profile.displayName?.substring(0, 1) ?? 'U'),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      profile.displayName ?? profile.email ?? 'User',
                      style: const TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      profile.email ?? '',
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    if (profile.examDate != null) ...[
                      Text(
                        'Exam date: ${DateFormat.yMMMd().format(profile.examDate!)}',
                      ),
                      const SizedBox(height: 8),
                      Builder(
                        builder: (ctx) {
                          final now = DateTime.now();
                          final remaining = profile.examDate!.difference(now);
                          return Text(
                            'Countdown: ${_formatDuration(remaining)}',
                            style: const TextStyle(fontSize: 16),
                          );
                        },
                      ),
                    ] else
                      const Text('No exam date set'),
                  ],
                ),
              ),
      ),
    );
  }
}
