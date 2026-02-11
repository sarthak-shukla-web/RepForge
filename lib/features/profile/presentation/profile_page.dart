import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:rep_forge/core/theme/app_theme.dart';
import 'package:rep_forge/features/auth/data/auth_provider.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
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
        final data = await _supabase.from('profiles').select().eq('user_id', user.id).single();
        if (mounted) setState(() => _profile = data);
      }
    } catch (e) {
      // Handle error
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    
    final name = _profile?['name'] ?? 'User';
    final isPro = _profile?['subscription_status'] == 'pro';
    final totalWorkouts = _profile?['total_workouts'] ?? 0;
    final totalCalories = _profile?['total_calories'] ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundImage: _profile?['photo_url'] != null ? NetworkImage(_profile!['photo_url']) : null,
              child: _profile?['photo_url'] == null ? const Icon(Icons.person, size: 50) : null,
            ),
            const SizedBox(height: 16),
            Text(name, style: Theme.of(context).textTheme.headlineMedium),
            if (isPro)
              const Chip(
                label: Text('PRO MEMBER'),
                backgroundColor: AppTheme.primary,
                labelStyle: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
              )
            else
              const Chip(
                label: Text('FREE MEMBER'),
              ),
            
            const SizedBox(height: 32),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStat('Workouts', '$totalWorkouts'),
                _buildStat('Calories', '$totalCalories'),
                _buildStat('Streak', '${_profile?['streak'] ?? 0}'),
              ],
            ),
            
            const SizedBox(height: 32),
            
            if (!isPro)
              Card(
                color: AppTheme.primary.withValues(alpha: 0.1),
                shape: RoundedRectangleBorder(side: const BorderSide(color: AppTheme.primary), borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text('Upgrade to PRO', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppTheme.primary)),
                      const SizedBox(height: 8),
                      const Text('Unlock unlimited AI workouts and remove ads.', textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          // Trigger Razorpay Flow
                        },
                        child: const Text('UPGRADE NOW'),
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 32),
            ListTile(
              leading: const Icon(Icons.logout, color: AppTheme.error),
              title: const Text('Log Out', style: TextStyle(color: AppTheme.error)),
              onTap: () async {
                 await context.read<AuthProvider>().signOut();
                 // AppRouter will handle redirect
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.primary)),
        Text(label, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }
}
