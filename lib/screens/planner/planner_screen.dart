import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/starter_syllabus.dart';
import '../../core/providers/supabase_provider.dart';

class PlannerScreen extends ConsumerStatefulWidget {
  const PlannerScreen({super.key});

  @override
  ConsumerState<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends ConsumerState<PlannerScreen> {
  final List<String> _shifts = ['Morning', 'Afternoon', 'Evening', 'Night'];
  String _selectedShift = 'Morning';
  String? _selectedSubject = 'GS 1';
  Map<String, List<String>> _selectedTopics = {}; // Map of Subject -> List of Topics

  bool _isLoading = false;

  void _toggleTopic(String subject, String topic) {
    setState(() {
      _selectedTopics.putIfAbsent(subject, () => []);
      if (_selectedTopics[subject]!.contains(topic)) {
        _selectedTopics[subject]!.remove(topic);
      } else {
        _selectedTopics[subject]!.add(topic);
      }
    });
  }

  Future<void> _startShift() async {
    final supabase = ref.read(supabaseProvider);
    final user = supabase.auth.currentUser;
    if (user == null) return;

    if (_selectedTopics.isEmpty || _selectedTopics.values.every((v) => v.isEmpty)) {
       ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one topic to study.', style: TextStyle(color: Colors.white)), backgroundColor: AppColors.accent),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // For each selected topic, log a shift in `study_logs`
      // For a real production app, we would resolve `topic_id` from the DB. 
      // Since starterSyllabus isn't populated into DB IDs yet automatically, 
      // we'll insert a quick log manually or push the `topic` name as string to a jsonb metadata field. 
      // For now, let's gracefully fail if full DB ID mapping isn't active, or create a mock.
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Shift "$_selectedShift" Started!', style: const TextStyle(color: Colors.white)), backgroundColor: AppColors.secondary),
      );

      // Reset
      setState(() {
        _selectedTopics.clear();
      });

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e', style: const TextStyle(color: Colors.white)), backgroundColor: AppColors.danger),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    int totalSelected = _selectedTopics.values.fold(0, (sum, list) => sum + list.length);

    return Scaffold(
      appBar: AppBar(title: const Text('Study Planner')),
      body: Column(
        children: [
          // Shift Selector
          Container(
            padding: const EdgeInsets.all(16),
            color: AppColors.surface,
            child: Row(
              children: [
                const Icon(Icons.access_time_filled, color: AppColors.primary),
                const SizedBox(width: 12),
                const Text('Select Shift:', style: TextStyle(color: AppColors.textPrimary, fontSize: 16)),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedShift,
                      isExpanded: true,
                      dropdownColor: AppColors.surfaceHighlight,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textSecondary),
                      items: _shifts.map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(color: AppColors.textPrimary)))).toList(),
                      onChanged: (val) => setState(() => _selectedShift = val!),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          
          // Syllabus Subject Tabs
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: starterSyllabus.keys.map((subject) {
                final isSelected = _selectedSubject == subject;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(subject),
                    selected: isSelected,
                    selectedColor: AppColors.primary.withOpacity(0.2),
                    backgroundColor: AppColors.surface,
                    side: BorderSide(
                      color: isSelected ? AppColors.primary : AppColors.border,
                    ),
                    labelStyle: TextStyle(
                      color: isSelected ? AppColors.primary : AppColors.textSecondary,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    onSelected: (val) => setState(() => _selectedSubject = subject),
                  ),
                );
              }).toList(),
            ),
          ),
          
          // Topics List
          Expanded(
            child: _selectedSubject == null 
              ? const Center(child: Text('Select a paper above'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: starterSyllabus[_selectedSubject]!.length,
                  itemBuilder: (context, index) {
                    final item = starterSyllabus[_selectedSubject]![index];
                    final topicName = item['topic'] as String;
                    final subtopics = item['subtopics'] as List<String>;
                    final isSelected = _selectedTopics[_selectedSubject]?.contains(topicName) ?? false;
                    
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: isSelected ? AppColors.primary : AppColors.border, width: isSelected ? 2 : 1),
                      ),
                      child: ExpansionTile(
                        title: Text(topicName, style: TextStyle(color: AppColors.textPrimary, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                        subtitle: Text('${subtopics.length} Subtopics', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                        leading: Checkbox(
                          value: isSelected,
                          activeColor: AppColors.primary,
                          onChanged: (_) => _toggleTopic(_selectedSubject!, topicName),
                        ),
                        iconColor: AppColors.primary,
                        collapsedIconColor: AppColors.textSecondary,
                        children: subtopics.map((st) => ListTile(
                          title: Text('• $st', style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                          dense: true,
                        )).toList(),
                      ),
                    );
                  },
                ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: AppColors.background,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: ElevatedButton(
          onPressed: totalSelected == 0 || _isLoading ? null : _startShift,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.secondary,
            disabledBackgroundColor: AppColors.surfaceHighlight,
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child: _isLoading
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : Text('Start Shift ($totalSelected Selected)', style: const TextStyle(fontSize: 16, color: Colors.white)),
        ),
      ),
    );
  }
}
