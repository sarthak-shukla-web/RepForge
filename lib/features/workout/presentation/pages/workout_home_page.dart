import 'package:flutter/material.dart';

class WorkoutHomePage extends StatelessWidget {
  const WorkoutHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Active Workout')),
      body: const Center(child: Text('Workout Content')),
    );
  }
}
