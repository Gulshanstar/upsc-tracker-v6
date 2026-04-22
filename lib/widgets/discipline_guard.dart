import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/colors.dart';
import '../../core/providers/discipline_provider.dart';

class DisciplineGuard extends ConsumerWidget {
  final Widget child;

  const DisciplineGuard({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBlockedAsync = ref.watch(disciplineProvider);

    return Stack(
      children: [
        child, // The main screen content
        isBlockedAsync.when(
          data: (isBlocked) {
            if (!isBlocked) return const SizedBox.shrink();

            return Container(
              color: AppColors.background.withOpacity(0.95),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.do_not_disturb_on_rounded, size: 80, color: AppColors.danger),
                      const SizedBox(height: 24),
                      const Text(
                        'Progression Blocked',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary, decoration: TextDecoration.none),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'You missed your study targets yesterday. Discipline is the only bridge to your goal.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, color: AppColors.textSecondary, decoration: TextDecoration.none),
                      ),
                      const SizedBox(height: 32),
                      ElevatedButton(
                        onPressed: () {
                          // TODO: Trigger a manual override or force them to log yesterday
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Wait for override feature')));
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
                        child: const Text('Provide Reason & Unlock', style: TextStyle(color: Colors.white)),
                      )
                    ],
                  ),
                ),
              ).animate().fade().scale(curve: Curves.easeOutBack),
            );
          },
          loading: () => const SizedBox.shrink(),
          error: (e, _) => const SizedBox.shrink(),
        ),
      ],
    );
  }
}
