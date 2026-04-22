import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/colors.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/supabase_provider.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _nameController = TextEditingController();
  final _yearController = TextEditingController();
  final _optional1Controller = TextEditingController();
  final _optional2Controller = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _yearController.dispose();
    _optional1Controller.dispose();
    _optional2Controller.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    setState(() => _isLoading = true);
    
    final supabase = ref.read(supabaseProvider);
    final user = supabase.auth.currentUser;
    if (user == null) return;
    
    try {
      await supabase.from('profiles').upsert({
        'id': user.id,
        'full_name': _nameController.text.trim(),
        'target_year': int.tryParse(_yearController.text.trim()),
        'optional_1': _optional1Controller.text.trim(),
        'optional_2': _optional2Controller.text.trim(),
      });
      
      // Invalidate the profile provider so it re-fetches and triggers redirection
      ref.invalidate(userProfileProvider);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving profile: $e', style: const TextStyle(color: Colors.white)), backgroundColor: AppColors.danger),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Complete Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Welcome Aspirant! Tell us a bit about your goals.',
              style: TextStyle(fontSize: 18, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 32),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Full Name', prefixIcon: Icon(Icons.person_outline)),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _yearController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Target Exam Year (e.g. 2025)', prefixIcon: Icon(Icons.calendar_today_outlined)),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _optional1Controller,
              decoration: const InputDecoration(labelText: 'Optional Subject Paper 1', prefixIcon: Icon(Icons.book_outlined)),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _optional2Controller,
              decoration: const InputDecoration(labelText: 'Optional Subject Paper 2', prefixIcon: Icon(Icons.menu_book_outlined)),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: _isLoading ? null : _saveProfile,
              child: _isLoading ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text('Start Preparation'),
            ),
          ],
        ),
      ),
    );
  }
}
