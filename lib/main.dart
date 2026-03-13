import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_ile_explorer/screen/home_screen.dart';
import 'controller/file_explore_controller.dart';


void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => FileExploreController(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomeScreen(),
    );
  }
}