import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/colors.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/dashboard_provider.dart';
import '../../widgets/heatmap_widget.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileProvider);
    final dailyQuote = ref.watch(dailyQuoteProvider);
    final daysLeft = ref.watch(daysLeftProvider);
    final heatmapAsync = ref.watch(heatmapProvider);

    return Scaffold(
      appBar: AppBar(
        title: profileAsync.when(
          data: (profile) => Text('Hello, ${profile?.fullName ?? 'Aspirant'} 👋'),
          loading: () => const Text('Loading...'),
          error: (_, __) => const Text('UPSC Tracker'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              // TODO: Navigate to settings
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () {
              ref.read(authNotifierProvider).signOut();
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(heatmapProvider);
          ref.invalidate(userProfileProvider);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // DAILY QUOTE BANNER
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                  boxShadow: [
                    BoxShadow(color: AppColors.primary.withOpacity(0.05), blurRadius: 20, spreadRadius: 0)
                  ],
                ),
                child: Column(
                  children: [
                    const Icon(Icons.format_quote_rounded, color: AppColors.primary, size: 32),
                    const SizedBox(height: 8),
                    Text(
                      dailyQuote,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontStyle: FontStyle.italic,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ).animate().fade().slideY(begin: 0.1),

              const SizedBox(height: 24),

              // DAYS LEFT CARDS row
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      context,
                      title: 'Days to Prelims',
                      value: daysLeft != null ? '$daysLeft' : '--',
                      icon: Icons.hourglass_bottom_rounded,
                      color: AppColors.accent,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      context,
                      title: 'Avg. Hours',
                      value: 'To Do', // Needs hours integration
                      icon: Icons.timer_outlined,
                      color: AppColors.secondary,
                    ),
                  ),
                ],
              ).animate().fade(delay: 100.ms).slideY(begin: 0.1),

              const SizedBox(height: 32),

              // HEATMAP SECTION
              heatmapAsync.when(
                data: (data) => HeatmapWidget(data: data).animate().fade(delay: 200.ms),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Error loading heatmap: $e')),
              ),

              const SizedBox(height: 48),

              // QUICK ACTIONS
              ElevatedButton.icon(
                onPressed: () {
                  // TODO: Navigate to planner / log shift
                },
                icon: const Icon(Icons.add_task_rounded),
                label: const Text('Log Study Session'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ).animate().fade(delay: 300.ms).scale(begin: const Offset(0.95, 0.95)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, {required String title, required String value, required IconData icon, required Color color}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 16),
          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
