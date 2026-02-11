import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:rep_forge/core/theme/app_theme.dart';
import 'package:rep_forge/features/auth/data/auth_provider.dart';


class GenerateWorkoutPage extends StatefulWidget {
  const GenerateWorkoutPage({super.key});

  @override
  State<GenerateWorkoutPage> createState() => _GenerateWorkoutPageState();
}

class _GenerateWorkoutPageState extends State<GenerateWorkoutPage> {
  final _supabase = Supabase.instance.client;
  bool _isLoading = false;
  int _duration = 45;
  String _focus = 'Full Body';
  
  Map<String, dynamic>? _generatedWorkout;

  Future<void> _generateWorkout() async {
    setState(() => _isLoading = true);
    
    try {
      final user = context.read<AuthProvider>().user;
      final profile = await _supabase.from('profiles').select().eq('user_id', user!.id).single();
      
      // Call Edge Function
      final response = await _supabase.functions.invoke(
        'generate-workout',
        body: {
          'goal': profile['goal'],
          'experience': profile['experience'],
          'time': _duration,
          'focus': _focus,
          'last_workouts': [] // Todo: fetch last 3 workouts
        }
      );

      if (response.status == 200) {
        setState(() => _generatedWorkout = response.data);
      } else {
        throw Exception('Failed to generate workout: ${response.status}');
      }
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

  Future<void> _startWorkout() async {
    if (_generatedWorkout == null) return;
    try {
       // Save to DB first as 'in_progress' or just pass data to tracker
       // validating user id etc.
       context.push('/workout/active', extra: _generatedWorkout);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Coach')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _generatedWorkout == null ? _buildConfigForm() : _buildWorkoutPreview(),
      ),
    );
  }

  Widget _buildConfigForm() {
    return Column(
      children: [
        const Text('Customize Today\'s Session', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 24),
        
        DropdownButtonFormField<int>(
          initialValue: _duration,
          items: [30, 45, 60, 90].map((e) => DropdownMenuItem(value: e, child: Text('$e Minutes'))).toList(),
          onChanged: (val) => setState(() => _duration = val!),
          decoration: const InputDecoration(labelText: 'Duration'),
        ),
        const SizedBox(height: 16),
        
        DropdownButtonFormField<String>(
          initialValue: _focus,
          items: ['Push', 'Pull', 'Legs', 'Full Body', 'Cardio'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: (val) => setState(() => _focus = val!),
          decoration: const InputDecoration(labelText: 'Focus Area'),
        ),
        const Spacer(),
        
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _generateWorkout,
            child: _isLoading 
              ? const CircularProgressIndicator()
              : const Text('GENERATE PLAN'),
          ),
        ),
      ],
    );
  }

  Widget _buildWorkoutPreview() {
    final workout = _generatedWorkout!;
    final exercises = List<Map<String, dynamic>>.from(workout['exercises']);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(workout['workoutName'], style: Theme.of(context).textTheme.displayLarge),
        Text('${workout['durationMinutes']} min • ${workout['estimatedCalories']} kcal', style: Theme.of(context).textTheme.bodyLarge),
        const Divider(),
        Expanded(
          child: ListView.builder(
            itemCount: exercises.length,
            itemBuilder: (context, index) {
              final ex = exercises[index];
              return ListTile(
                leading: CircleAvatar(child: Text('${index + 1}')),
                title: Text(ex['name']),
                subtitle: Text('${ex['sets']} Sets x ${ex['reps']} Reps'),
                trailing: const Icon(Icons.fitness_center),
              );
            },
          ),
        ),
        ElevatedButton(
          onPressed: _startWorkout,
          child: const Text('START WORKOUT'),
        ),
      ],
    );
  }
}
