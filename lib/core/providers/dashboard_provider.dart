import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:math';
import 'supabase_provider.dart';
import 'auth_provider.dart';

final List<String> upscQuotes = [
  "Success is not final, failure is not fatal: it is the courage to continue that counts.",
  "Discipline is the bridge between goals and accomplishment.",
  "You don't have to be great to start, but you have to start to be great.",
  "The only person you are destined to become is the person you decide to be.",
  "Sweat more in practice, bleed less in war.",
  "The future belongs to those who prepare for it today.",
  "Don't stop when you're tired. Stop when you're done.",
  "Your competition is not other people. It is the time you kill and the habits you follow."
];

final dailyQuoteProvider = Provider<String>((ref) {
  // Use today's day number to select a quote so it doesn't change on every rebuild within the same day
  final day = DateTime.now().day;
  return upscQuotes[day % upscQuotes.length];
});

final daysLeftProvider = Provider<int?>((ref) {
  final profile = ref.watch(userProfileProvider).value;
  if (profile == null || profile.targetYear == null) return null;
  
  // Assume Prelims is late May of target year
  final prelimsDate = DateTime(profile.targetYear!, 5, 25);
  final today = DateTime.now();
  
  if (prelimsDate.isBefore(today)) return 0;
  return prelimsDate.difference(today).inDays;
});

final heatmapProvider = FutureProvider<Map<DateTime, int>>((ref) async {
  final supabase = ref.watch(supabaseProvider);
  final user = supabase.auth.currentUser;
  if (user == null) return {};

  final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30)).toIso8601String();

  final response = await supabase
      .from('study_logs')
      .select('date')
      .eq('user_id', user.id)
      .gte('date', thirtyDaysAgo);

  final List<dynamic> data = response;
  final Map<DateTime, int> heatmap = {};

  for (var row in data) {
    if (row['date'] != null) {
      final date = DateTime.parse(row['date'].toString());
      final key = DateTime(date.year, date.month, date.day);
      heatmap[key] = (heatmap[key] ?? 0) + 1;
    }
  }

  return heatmap;
});
