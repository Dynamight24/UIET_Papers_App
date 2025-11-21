import 'package:flutter/material.dart';
import 'package:uiet_papers/pages/home_page.dart';

void main() {
  runApp(const UiETApp());
}

class UiETApp extends StatelessWidget {
  const UiETApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'UIET Past Papers',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFFF4F7F9),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(fontFamily: 'Segoe UI'),
        ),
      ),
      home: const HomePage(),
    );
  }
}
