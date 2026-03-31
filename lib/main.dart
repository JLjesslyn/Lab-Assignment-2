import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const FairParticipationApp());
}

class FairParticipationApp extends StatelessWidget {
  const FairParticipationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fair Attendance Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}