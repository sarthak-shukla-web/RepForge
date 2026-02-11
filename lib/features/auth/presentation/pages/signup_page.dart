import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:rep_forge/core/theme/app_theme.dart';
import 'package:rep_forge/features/auth/data/auth_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  
  String _gender = 'Male';
  String _experience = 'Beginner';
  String _goal = 'Muscle Gain';
  
  final _supabase = Supabase.instance.client;
  int _currentStep = 0;
  bool _isLoading = false;

  final _formKeys = [
    GlobalKey<FormState>(), // Account
    GlobalKey<FormState>(), // Personal
    GlobalKey<FormState>(), // Stats
    GlobalKey<FormState>(), // Goal
  ];

  Future<void> _submit() async {
    if (!_formKeys[_currentStep].currentState!.validate()) return;

    if (_currentStep < 3) {
      setState(() => _currentStep++);
      return;
    }

    setState(() => _isLoading = true);
    try {
      // 1. Sign Up
      final response = await _supabase.auth.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      final user = response.user;
      if (user != null) {
        final profileData = {
          'user_id': user.id,
          'email': _emailController.text.trim(),
          'name': _nameController.text.trim(),
          'age': int.tryParse(_ageController.text) ?? 18,
          'gender': _gender,
          'height': int.tryParse(_heightController.text) ?? 170,
          'weight': int.tryParse(_weightController.text) ?? 70,
          'experience': _experience,
          'goal': _goal,
          'created_at': DateTime.now().toIso8601String(),
        };

        if (response.session != null) {
          // 2. Create Profile (Auto-confirmed)
          await _supabase.from('profiles').insert(profileData);
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Welcome to RepForge!'), backgroundColor: AppTheme.primary));
            context.go('/'); 
          }
        } else {
          // 3. Go to OTP Verification
           if (mounted) {
             ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Verification code sent!'), backgroundColor: AppTheme.primary));
             context.push('/verify-otp', extra: {
               'email': _emailController.text.trim(),
               'profileData': profileData,
             });
           }
        }
      }
    } on AuthException catch (e) {
      if (mounted) {
        String message = e.message;
        if (e.statusCode == '429' || e.code == 'over_email_send_rate_limit') {
          message = 'To prevent spam, please wait ${46} seconds before trying again.'; // Ideally allow dynamic time parsing but generic is fine
          // Better: 'Too many signup attempts. Please wait about a minute.';
          message = 'Too many signup attempts. Please wait about a minute or use a different email.';
        }
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: AppTheme.error));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: AppTheme.error));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_currentStep == 0 ? 'Create Account' : 'Setup Profile'),
        leading: _currentStep > 0 ? IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => setState(() => _currentStep--)) : null,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
               _buildStep(),
               const SizedBox(height: 32),
               ElevatedButton(
                 onPressed: _isLoading ? null : _submit,
                 child: _isLoading ? const CircularProgressIndicator() : Text(_currentStep == 3 ? 'FINISH' : 'NEXT'),
               ),
               if (_currentStep == 0)
                 TextButton(
                   onPressed: () => context.go('/login'),
                   child: const Text('Already have an account? Login'),
                 ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep() {
    return Form(
      key: _formKeys[_currentStep],
      child: Column(
        children: [
          if (_currentStep == 0) ...[
            Text('Account Details', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 24),
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email_outlined)),
              validator: (v) => v != null && v.contains('@') ? null : 'Invalid email',
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password', prefixIcon: Icon(Icons.lock_outline)),
              validator: (v) => v != null && v.length >= 6 ? null : 'Min 6 chars',
            ),
          ],
          if (_currentStep == 1) ...[
            Text('Personal Info', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 24),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Full Name', prefixIcon: Icon(Icons.person_outline)),
              validator: (v) => v != null && v.isNotEmpty ? null : 'Required',
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _ageController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Age'),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _gender,
              items: ['Male', 'Female', 'Other'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => _gender = v!),
              decoration: const InputDecoration(labelText: 'Gender'),
            ),
          ],
          if (_currentStep == 2) ...[
            Text('Body Stats', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 24),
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
          if (_currentStep == 3) ...[
             Text('Primary Goal', style: Theme.of(context).textTheme.headlineMedium),
             const SizedBox(height: 24),
             ...['Muscle Gain', 'Fat Loss', 'Strength', 'Endurance'].map((g) => 
               RadioListTile<String>(
                 title: Text(g),
                 value: g,
                 groupValue: _goal,
                 onChanged: (v) => setState(() => _goal = v!),
               )
             ),
          ],
        ],
      ),
    );
  }
}
