import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:rep_forge/core/theme/app_theme.dart';

class LeaderboardPage extends StatefulWidget {
  const LeaderboardPage({super.key});

  @override
  State<LeaderboardPage> createState() => _LeaderboardPageState();
}

class _LeaderboardPageState extends State<LeaderboardPage> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _leaders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchLeaderboard();
  }

  Future<void> _fetchLeaderboard() async {
    try {
      final data = await _supabase.from('leaderboard').select('*, profiles(name, photo_url)').order('rank', ascending: true);
      if (mounted) setState(() => _leaders = List<Map<String, dynamic>>.from(data));
    } catch (e) {
      // Handle error
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Top Athletes')),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator()) 
        : ListView.separated(
            itemCount: _leaders.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final item = _leaders[index];
              final profile = item['profiles'] as Map<String, dynamic>?;
              final name = profile?['name'] ?? 'Unknown User';
              final photo = profile?['photo_url'];
              final rank = item['rank'];
              final score = item['score'];

              return ListTile(
                leading: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                     SizedBox(
                       width: 30,
                       child: Text('#$rank', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.primary)),
                     ),
                     CircleAvatar(backgroundImage: photo != null ? NetworkImage(photo) : null),
                  ],
                ),
                title: Text(name),
                trailing: Text('$score pts', style: const TextStyle(fontWeight: FontWeight.bold)),
              );
            },
          ),
    );
  }
}
