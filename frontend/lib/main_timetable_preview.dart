import 'package:flutter/material.dart';
import 'package:frontend/src/core/theme/app_scroll_behavior.dart';
import 'package:frontend/src/features/timetable/student_timetable_screen.dart';

/// Temporary test-only preview entry point for visual review of StudentTimetableScreen.
///
/// NOTE: This file is an isolated preview harness and will be removed upon review completion.
void main() {
  runApp(const TimetablePreviewApp());
}

class TimetablePreviewApp extends StatelessWidget {
  const TimetablePreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Campus LMS — Timetable Preview',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const AppScrollBehavior(),
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF4F6F8),
      ),
      home: StudentTimetableScreen(
        studentId: 'student-saniya',
        // Deterministic Monday reference date to immediately render the populated schedule
        referenceDate: DateTime(2026, 10, 12, 10, 0),
      ),
    );
  }
}
