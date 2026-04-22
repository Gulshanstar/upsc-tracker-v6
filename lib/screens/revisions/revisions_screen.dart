import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/colors.dart';
import '../../core/providers/revisions_provider.dart';

class RevisionsScreen extends ConsumerWidget {
  const RevisionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final revisionsAsync = ref.watch(revisionsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Spaced Repetition')),
      body: revisionsAsync.when(
        data: (revisions) {
          if (revisions.isEmpty) {
            return const Center(child: Text('No revisions scheduled yet.\nLog a study session to begin! 👀', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary, fontSize: 16)));
          }

          final today = DateTime.now();
          final overdue = revisions.where((r) => r.nextRevisionDate.isBefore(DateTime(today.year, today.month, today.day))).toList();
          final dueToday = revisions.where((r) => _isSameDay(r.nextRevisionDate, today)).toList();
          final upcoming = revisions.where((r) => r.nextRevisionDate.isAfter(today) && !_isSameDay(r.nextRevisionDate, today)).toList();

          return CustomScrollView(
            slivers: [
              if (overdue.isNotEmpty) _buildSectionHeader('Overdue (${overdue.length})', AppColors.danger),
              if (overdue.isNotEmpty) _buildList(overdue, AppColors.danger, context, ref),

              if (dueToday.isNotEmpty) _buildSectionHeader('Due Today (${dueToday.length})', AppColors.accent),
              if (dueToday.isNotEmpty) _buildList(dueToday, AppColors.accent, context, ref),

              if (upcoming.isNotEmpty) _buildSectionHeader('Upcoming (${upcoming.length})', AppColors.primary),
              if (upcoming.isNotEmpty) _buildList(upcoming, AppColors.primary, context, ref),
              
              const SliverToBoxAdapter(child: SizedBox(height: 48)),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e', style: const TextStyle(color: AppColors.danger))),
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  Widget _buildSectionHeader(String title, Color color) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.only(left: 20, right: 20, top: 24, bottom: 8),
        child: Text(
          title,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color),
        ),
      ),
    );
  }

  Widget _buildList(List<RevisionItem> items, Color accentColor, BuildContext context, WidgetRef ref) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final item = items[index];
          final daysFmt = _isSameDay(item.nextRevisionDate, DateTime.now()) 
            ? 'Today' 
            : '${item.nextRevisionDate.day}/${item.nextRevisionDate.month}';

          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border(left: BorderSide(color: accentColor, width: 4)),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              title: Text(item.topicName, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
              subtitle: Text('Revision: ${item.revisionCount + 1}/7 • Due: $daysFmt', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              trailing: ElevatedButton(
                onPressed: () {
                  ref.read(completeRevisionProvider).markComplete(item.id, item.revisionCount);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Revision logged!', style: const TextStyle(color: Colors.white)), backgroundColor: AppColors.secondary));
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.surfaceHighlight,
                  foregroundColor: accentColor,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                child: const Text('Mark Done'),
              ),
            ),
          ).animate().fade(delay: Duration(milliseconds: 100 * index)).slideX(begin: 0.1);
        },
        childCount: items.length,
      ),
    );
  }
}
