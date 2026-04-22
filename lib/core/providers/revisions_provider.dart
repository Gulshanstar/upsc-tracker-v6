import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_provider.dart';

class RevisionItem {
  final String id;
  final String topicName;
  final DateTime nextRevisionDate;
  final int revisionCount;
  final String status;

  RevisionItem({
    required this.id,
    required this.topicName,
    required this.nextRevisionDate,
    required this.revisionCount,
    required this.status,
  });

  factory RevisionItem.fromJson(Map<String, dynamic> json) {
    return RevisionItem(
      id: json['id'] as String,
      topicName: 'Sample Topic', // Mapped from joining syllabus table in real query
      nextRevisionDate: DateTime.parse(json['next_revision_date'].toString()),
      revisionCount: json['revision_count'] as int,
      status: json['status'] as String,
    );
  }
}

final revisionsProvider = FutureProvider<List<RevisionItem>>((ref) async {
  final supabase = ref.watch(supabaseProvider);
  final user = supabase.auth.currentUser;
  
  if (user == null) return [];

  // In a real app we'd join with the syllabus table to get topic names
  // supabase.from('revisions').select('*, syllabus(topic_name)')
  final response = await supabase
      .from('revisions')
      .select()
      .eq('user_id', user.id)
      .order('next_revision_date', ascending: true);

  // If no DB data, provide some mock data for UI testing based on what user requested
  if ((response as List).isEmpty) {
    return [
      RevisionItem(id: '1', topicName: 'Indian Heritage and Culture', nextRevisionDate: DateTime.now(), revisionCount: 1, status: 'pending'),
      RevisionItem(id: '2', topicName: 'History of World', nextRevisionDate: DateTime.now().subtract(const Duration(days: 2)), revisionCount: 2, status: 'overdue'),
      RevisionItem(id: '3', topicName: 'Indian Constitution', nextRevisionDate: DateTime.now().add(const Duration(days: 4)), revisionCount: 0, status: 'pending'),
    ];
  }

  return (response).map((json) => RevisionItem.fromJson(json)).toList();
});

class CompleteRevisionNotifier {
  final Ref ref;
  CompleteRevisionNotifier(this.ref);

  Future<void> markComplete(String revisionId, int currentCount) async {
    final supabase = ref.read(supabaseProvider);
    
    final intervals = [1, 3, 7, 21, 30, 45, 60];
    final nextCount = currentCount + 1;
    final daysToAdd = nextCount < intervals.length ? intervals[nextCount] : 60;
    
    final nextDate = DateTime.now().add(Duration(days: daysToAdd));

    await supabase.from('revisions').update({
      'revision_count': nextCount,
      'last_revision_date': DateTime.now().toIso8601String(),
      'next_revision_date': nextDate.toIso8601String(),
      'status': 'pending',
    }).eq('id', revisionId);

    ref.invalidate(revisionsProvider);
  }
}

final completeRevisionProvider = Provider<CompleteRevisionNotifier>((ref) => CompleteRevisionNotifier(ref));
