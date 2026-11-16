import 'package:flutter/material.dart';
import 'package:mcq_engine_example/screens/home_screen.dart';
import 'package:mcq_engine_example/theme.dart';

class McqEngineExampleApp extends StatelessWidget {
  const McqEngineExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'mcq_engine example',
      debugShowCheckedModeBanner: false,
      theme: ExampleTheme.light(),
      home: const HomeScreen(),
    );
  }
}
