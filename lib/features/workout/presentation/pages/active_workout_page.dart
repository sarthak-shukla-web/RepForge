import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:rep_forge/core/theme/app_theme.dart';
import 'package:rep_forge/features/auth/data/auth_provider.dart';


class ActiveWorkoutPage extends StatefulWidget {
  final Map<String, dynamic> workoutData;
  const ActiveWorkoutPage({super.key, required this.workoutData});

  @override
  State<ActiveWorkoutPage> createState() => _ActiveWorkoutPageState();
}

class _ActiveWorkoutPageState extends State<ActiveWorkoutPage> {
  final _supabase = Supabase.instance.client;
  late List<dynamic> _exercises;
  final Map<int, List<bool>> _completedSets = {}; // exerciseIndex -> [isSet1Done, isSet2Done...]
  Timer? _restTimer;
  int _restSeconds = 0;
  bool _isResting = false;

  @override
  void initState() {
    super.initState();
    _exercises = widget.workoutData['exercises'];
    for (int i = 0; i < _exercises.length; i++) {
        int sets = _exercises[i]['sets'] is int ? _exercises[i]['sets'] : int.parse(_exercises[i]['sets'].toString());
        _completedSets[i] = List.filled(sets, false);
    }
  }

  @override
  void dispose() {
    _restTimer?.cancel();
    super.dispose();
  }

  void _toggleSet(int exerciseIndex, int setIndex) {
    setState(() {
      _completedSets[exerciseIndex]![setIndex] = !_completedSets[exerciseIndex]![setIndex];
    });

    if (_completedSets[exerciseIndex]![setIndex]) {
      _startRestTimer(60); // Default 60s rest
    }
  }

  void _startRestTimer(int seconds) {
    if (_restTimer != null && _restTimer!.isActive) _restTimer!.cancel();
    setState(() {
      _restSeconds = seconds;
      _isResting = true;
    });
    
    _restTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_restSeconds > 0) {
        setState(() => _restSeconds--);
      } else {
        _stopRestTimer();
      }
    });
  }

  void _stopRestTimer() {
    _restTimer?.cancel();
    setState(() => _isResting = false);
  }

  Future<void> _finishWorkout() async {
    // Save to DB
    try {
      final user = context.read<AuthProvider>().user;
      await _supabase.from('workouts').insert({
        'user_id': user!.id,
        'workout_name': widget.workoutData['workoutName'],
        'duration': widget.workoutData['durationMinutes'],
        'calories': widget.workoutData['estimatedCalories'],
        'exercises': _exercises,
        'completed': true,
        'created_at': DateTime.now().toIso8601String(),
      });
      
      // Update User Stats (Simplified - ideally done via Trigger or Edge Function)
      await _supabase.rpc('increment_stats', params: { 
        'user_id_param': user.id, 
        'calories_param': widget.workoutData['estimatedCalories'] 
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Workout Saved!')));
        context.go('/');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: AppTheme.error));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Active Session')),
      body: Column(
        children: [
           if (_isResting)
             Container(
               color: AppTheme.primary,
               width: double.infinity,
               padding: const EdgeInsets.all(8),
               child: Text('Rest: $_restSeconds s', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
             ),
           Expanded(
             child: ListView.builder(
               itemCount: _exercises.length,
               itemBuilder: (context, index) {
                 final ex = _exercises[index];
                 final sets = _completedSets[index]!;
                 return Card(
                   margin: const EdgeInsets.all(8),
                   child: Column(
                     children: [
                       ListTile(title: Text(ex['name']), subtitle: Text('${ex['reps']} Reps Target')),
                       SingleChildScrollView(
                         scrollDirection: Axis.horizontal,
                         child: Row(
                           children: List.generate(sets.length, (setIdx) {
                             final isDone = sets[setIdx];
                             return Padding(
                               padding: const EdgeInsets.all(8.0),
                               child: InkWell(
                                 onTap: () => _toggleSet(index, setIdx),
                                 child: CircleAvatar(
                                   backgroundColor: isDone ? AppTheme.primary : Colors.grey[800],
                                   child: Text('${setIdx + 1}', style: TextStyle(color: isDone ? Colors.black : Colors.white)),
                                 ),
                               ),
                             );
                           }),
                         ),
                       ),
                     ],
                   ),
                 );
               },
             ),
           ),
           Padding(
             padding: const EdgeInsets.all(16.0),
             child: SizedBox(
               width: double.infinity,
               child: ElevatedButton(
                 onPressed: _finishWorkout,
                 style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
                 child: const Text('FINISH WORKOUT'),
               ),
             ),
           ),
        ],
      ),
    );
  }
}
