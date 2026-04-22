import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'supabase_provider.dart';

final disciplineProvider = FutureProvider<bool>((ref) async {
  final supabase = ref.watch(supabaseProvider);
  final user = supabase.auth.currentUser;
  
  if (user == null) return false;

  try {
    // Check if they have ANY logs (to prevent day 1 locking)
    final allLogs = await supabase.from('study_logs').select('id').eq('user_id', user.id).limit(1);
    if ((allLogs as List).isEmpty) return false; // New user, don't block

    // Check if they logged yesterday
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final startYesterday = DateTime(yesterday.year, yesterday.month, yesterday.day).toIso8601String();
    final endYesterday = DateTime(yesterday.year, yesterday.month, yesterday.day, 23, 59, 59).toIso8601String();

    final response = await supabase
        .from('study_logs')
        .select('id')
        .eq('user_id', user.id)
        .gte('date', startYesterday)
        .lte('date', endYesterday)
        .limit(1);

    // If empty, they missed yesterday and should be blocked until they manually resolve
    return (response as List).isEmpty;
  } catch (e) {
    return false; // Fail open to not block users on network errors
  }
});
