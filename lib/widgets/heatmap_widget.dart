import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';

class HeatmapWidget extends StatelessWidget {
  final Map<DateTime, int> data;
  
  const HeatmapWidget({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    // Generate the last 42 days (6 weeks) 
    final today = DateTime.now();
    final startDate = today.subtract(const Duration(days: 41));
    
    // Create a list of 42 dates
    final dates = List.generate(42, (index) {
      return startDate.add(Duration(days: index));
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Last 6 Weeks Activity',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 120, // fixed height for heatmap grid
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            scrollDirection: Axis.horizontal,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7, // 7 days in a column
              childAspectRatio: 1.0,
              mainAxisSpacing: 8.0,
              crossAxisSpacing: 8.0,
            ),
            itemCount: 42,
            itemBuilder: (context, index) {
              final date = dates[index];
              final dateKey = DateTime(date.year, date.month, date.day);
              final intensity = data[dateKey] ?? 0;
              
              Color cellColor = AppColors.surfaceHighlight;
              if (intensity > 0) {
                // Determine color intensity based on shifts completed
                // intensity 1 -> lightest green, intensity >= 3 -> darkest green
                if (intensity == 1) cellColor = AppColors.secondary.withOpacity(0.4);
                else if (intensity == 2) cellColor = AppColors.secondary.withOpacity(0.7);
                else cellColor = AppColors.secondary;
              }

              // Also highlight "today" lightly if no activity
              if (dateKey.isAtSameMomentAs(DateTime(today.year, today.month, today.day)) && intensity == 0) {
                cellColor = AppColors.primary.withOpacity(0.2);
              }

              return Tooltip(
                message: '${date.day}/${date.month}/${date.year}: $intensity shifts',
                child: Container(
                  decoration: BoxDecoration(
                    color: cellColor,
                    borderRadius: BorderRadius.circular(4.0),
                    border: dateKey.isAtSameMomentAs(DateTime(today.year, today.month, today.day))
                      ? Border.all(color: AppColors.primary, width: 1.5)
                      : null,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
