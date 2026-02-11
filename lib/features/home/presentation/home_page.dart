import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:rep_forge/core/theme/app_theme.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _supabase = Supabase.instance.client;
  Map<String, dynamic>? _profile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user != null) {
        final data = await _supabase.from('profiles').select().eq('user_id', user.id).maybeSingle();
        if (data == null) {
          if (mounted) context.go('/onboarding');
        } else {
          if (mounted) setState(() => _profile = data);
        }
      }
    } catch (e) {
      debugPrint('Error fetching profile: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    
    final name = _profile?['name'] ?? 'Athlete';
    final streak = _profile?['streak'] ?? 0;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundImage: _profile?['photo_url'] != null 
                        ? NetworkImage(_profile!['photo_url']) 
                        : null,
                    child: _profile?['photo_url'] == null 
                        ? const Icon(Icons.person) 
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Hello, $name', style: Theme.of(context).textTheme.headlineMedium),
                      Text('🔥 $streak Day Streak', style: const TextStyle(color: AppTheme.primary)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // AI Button
              ElevatedButton.icon(
                onPressed: () => context.push('/workout/generate'),
                icon: const Icon(Icons.auto_awesome),
                label: const Text('GENERATE TODAY\'S AI WORKOUT'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 24),

              // Last Workout Summary
              _buildLastWorkoutCard(),

              const SizedBox(height: 24),

              // Weekly Progress
              Text('Weekly Progress', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 16),
              AspectRatio(
                aspectRatio: 1.7,
                child: BarChart(
                  BarChartData(
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (val, meta) {
                            const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                            if (val.toInt() >= 0 && val.toInt() < days.length) {
                              return Text(days[val.toInt()]);
                            }
                            return const Text('');
                          },
                        ),
                      ),
                    ),
                    barGroups: [
                      // Placeholder data - in real app fetch from DB
                      _makeGroupData(0, 5),
                      _makeGroupData(1, 4),
                      _makeGroupData(2, 6),
                      _makeGroupData(3, 2),
                      _makeGroupData(4, 5),
                      _makeGroupData(5, 0),
                      _makeGroupData(6, 3),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLastWorkoutCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Last Workout', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Upper Body Power', style: TextStyle(color: AppTheme.secondary)),
                Text('45 min • 320 kcal'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  BarChartGroupData _makeGroupData(int x, double y) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: AppTheme.primary,
          width: 16,
          borderRadius: BorderRadius.circular(4),
        ),
      ],
    );
  }
}
