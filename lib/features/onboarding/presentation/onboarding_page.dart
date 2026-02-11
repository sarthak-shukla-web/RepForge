import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:rep_forge/core/theme/app_theme.dart';
import 'package:rep_forge/features/auth/data/auth_provider.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isLoading = false;

  final _nameController = TextEditingController();
  final _heightController = TextEditingController(); // cm
  final _weightController = TextEditingController(); // kg
  final _ageController = TextEditingController();
  
  String _gender = 'Male';
  String _experience = 'Beginner';
  String _goal = 'Muscle Gain';


  final _supabase = Supabase.instance.client;

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 3) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  Future<void> _completeOnboarding() async {
    setState(() => _isLoading = true);
    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    try {
      await _supabase.from('profiles').upsert({
        'user_id': user.id,
        'name': _nameController.text.trim(),
        'height': int.tryParse(_heightController.text) ?? 170,
        'weight': int.tryParse(_weightController.text) ?? 70,
        'age': int.tryParse(_ageController.text) ?? 25,
        'gender': _gender,
        'experience': _experience,
        'goal': _goal,
        'updated_at': DateTime.now().toIso8601String(),
      });

      if (mounted) context.go('/');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppTheme.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (index) => setState(() => _currentPage = index),
                children: [
                  _buildStep1(),
                  _buildStep2(),
                  _buildStep3(),
                  _buildStep4(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_currentPage > 0)
                    TextButton(
                      onPressed: () => _pageController.previousPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      ),
                      child: const Text('BACK'),
                    )
                  else
                    const SizedBox.shrink(),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _nextPage,
                    child: _isLoading
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator())
                        : Text(_currentPage == 3 ? 'FINISH' : 'NEXT'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep1() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Welcome to RepForge', style: Theme.of(context).textTheme.displayLarge),
          const SizedBox(height: 16),
          Text('Let\'s set up your profile.', style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 32),
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Display Name'),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _ageController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Age'),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _gender,
            decoration: const InputDecoration(labelText: 'Gender'),
            items: ['Male', 'Female', 'Other'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (val) => setState(() => _gender = val!),
          ),
        ],
      ),
    );
  }

  Widget _buildStep2() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Body Stats', style: Theme.of(context).textTheme.displayLarge),
          const SizedBox(height: 32),
          TextFormField(
            controller: _heightController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Height (cm)', suffixText: 'cm'),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _weightController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Weight (kg)', suffixText: 'kg'),
          ),
        ],
      ),
    );
  }

  Widget _buildStep3() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: RadioGroup<String>(
        groupValue: _experience,
        onChanged: (val) {
          if (val != null) setState(() => _experience = val);
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Experience Level', style: Theme.of(context).textTheme.displayLarge),
            const SizedBox(height: 32),
            ...['Beginner', 'Intermediate', 'Advanced', 'Beast'].map((level) => 
              RadioListTile<String>(
                title: Text(level),
                value: level,
              )
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep4() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: RadioGroup<String>(
        groupValue: _goal,
        onChanged: (val) {
          if (val != null) setState(() => _goal = val);
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Your Goal', style: Theme.of(context).textTheme.displayLarge),
            const SizedBox(height: 32),
            ...['Fat Loss', 'Muscle Gain', 'Strength', 'Athletic Performance'].map((g) => 
              RadioListTile<String>(
                title: Text(g),
                value: g,
              )
            ),
          ],
        ),
      ),
    );
  }
}
