import 'package:frontend/src/features/courses/models/course_models.dart';
export 'http_courses_repository.dart';

/// Abstract contract for course data operations.
/// Designed for future Spring Boot REST API integration.
abstract class CoursesRepository {
  Future<List<CourseEnrollment>> getEnrolledCourses({required String studentId});
  Future<CourseDetail?> getCourseDetails({required String courseOfferingId});
}

/// [DEMONSTRATION ONLY]: In-memory mock repository supplying student-specific fixtures.
/// Does not claim to reflect official or persistent MET academic records.
/// Unverified course units, syllabi, credits, and lecture counts are demonstration approximations.
class MockCoursesRepository implements CoursesRepository {
  final Duration simulatedDelay;
  final bool shouldSimulateError;

  const MockCoursesRepository({
    this.simulatedDelay = Duration.zero,
    this.shouldSimulateError = false,
  });

  // Student 1: Saniya (Demo Student, BCA Semester V)
  static const List<CourseEnrollment> _saniyaCourses = [
    CourseEnrollment(
      courseOfferingId: 'offering-mj302',
      courseCode: 'MJ-302',
      courseTitle: 'UI/UX Design',
      termName: 'BCA Semester V',
      primaryTeacher: 'Mrs. Shubhangi Phade',
      department: 'Information Technology',
      credits: 4,
      conductedLectures: 28,
      totalLecturesPlanned: 36,
      isDemonstrationData: true,
    ),
    CourseEnrollment(
      courseOfferingId: 'offering-cs304p',
      courseCode: 'CS-304P',
      courseTitle: 'Java LAB (P)',
      termName: 'BCA Semester V',
      primaryTeacher: 'ND & Ms. Sujata Kangune',
      department: 'Computer Applications',
      credits: 2,
      conductedLectures: 20,
      totalLecturesPlanned: 24,
      isDemonstrationData: true,
    ),
    CourseEnrollment(
      courseOfferingId: 'offering-cs301',
      courseCode: 'CS-301',
      courseTitle: 'Software Engineering',
      termName: 'BCA Semester V',
      primaryTeacher: 'Prof. R. Sharma',
      department: 'Computer Science',
      credits: 4,
      conductedLectures: 26,
      totalLecturesPlanned: 36,
      isDemonstrationData: true,
    ),
    CourseEnrollment(
      courseOfferingId: 'offering-it305',
      courseCode: 'IT-305',
      courseTitle: 'Cloud Computing',
      termName: 'BCA Semester V',
      primaryTeacher: 'Dr. A. Verma',
      department: 'Information Technology',
      credits: 3,
      conductedLectures: 22,
      totalLecturesPlanned: 30,
      isDemonstrationData: true,
    ),
    CourseEnrollment(
      courseOfferingId: 'offering-mg306',
      courseCode: 'MG-306',
      courseTitle: 'Entrepreneurship & Management',
      termName: 'BCA Semester V',
      primaryTeacher: 'Dr. K. Mehta',
      department: 'Management Studies',
      credits: 3,
      conductedLectures: 18,
      totalLecturesPlanned: 30,
      isDemonstrationData: true,
    ),
  ];

  // Student 2: Aarav (B.Tech CSE Semester III fixture proving student-specific behavior)
  static const List<CourseEnrollment> _aaravCourses = [
    CourseEnrollment(
      courseOfferingId: 'offering-cs201',
      courseCode: 'CS-201',
      courseTitle: 'Data Structures & Algorithms',
      termName: 'B.Tech CSE Semester III',
      primaryTeacher: 'Dr. V. Kulkarni',
      department: 'Computer Engineering',
      credits: 4,
      conductedLectures: 30,
      totalLecturesPlanned: 40,
      isDemonstrationData: true,
    ),
    CourseEnrollment(
      courseOfferingId: 'offering-cs202',
      courseCode: 'CS-202',
      courseTitle: 'Computer Organization & Architecture',
      termName: 'B.Tech CSE Semester III',
      primaryTeacher: 'Prof. S. Joshi',
      department: 'Computer Engineering',
      credits: 4,
      conductedLectures: 24,
      totalLecturesPlanned: 36,
      isDemonstrationData: true,
    ),
  ];

  // Course Details Fixtures (Units and Syllabus details are demonstration approximations)
  static final Map<String, CourseDetail> _courseDetailsMap = {
    'offering-mj302': const CourseDetail(
      enrollment: CourseEnrollment(
        courseOfferingId: 'offering-mj302',
        courseCode: 'MJ-302',
        courseTitle: 'UI/UX Design',
        termName: 'BCA Semester V',
        primaryTeacher: 'Mrs. Shubhangi Phade',
        department: 'Information Technology',
        credits: 4,
        conductedLectures: 28,
        totalLecturesPlanned: 36,
        isDemonstrationData: true,
      ),
      syllabusOverview:
          'Comprehensive course on modern user experience architecture, design tokens, responsive typography, and mobile-first micro-interactions.',
      units: [
        CourseUnit(
          unitNumber: 1,
          title: 'Foundations of UI/UX & Design Thinking',
          description:
              'User empathy, persona modeling, user journey mapping, and low-fidelity paper wireframes.',
          plannedLectures: 8,
        ),
        CourseUnit(
          unitNumber: 2,
          title: 'Design Systems & Component Architecture',
          description:
              'Design tokens, 8pt spatial grid, accessibility standards (WCAG 2.1), and color contrast palettes.',
          plannedLectures: 10,
        ),
        CourseUnit(
          unitNumber: 3,
          title: 'Interactive Prototyping & Usability Testing',
          description:
              'Component state variants, clickable Figma interactive prototypes, and usability testing heuristics.',
          plannedLectures: 10,
        ),
        CourseUnit(
          unitNumber: 4,
          title: 'Micro-interactions & Mobile Motion Design',
          description:
              'Smooth transitions, state change indicators, gesture affordances, and haptic feedback principles.',
          plannedLectures: 8,
        ),
      ],
      isDemonstrationData: true,
    ),
    'offering-cs304p': const CourseDetail(
      enrollment: CourseEnrollment(
        courseOfferingId: 'offering-cs304p',
        courseCode: 'CS-304P',
        courseTitle: 'Java LAB (P)',
        termName: 'BCA Semester V',
        primaryTeacher: 'ND & Ms. Sujata Kangune',
        department: 'Computer Applications',
        credits: 2,
        conductedLectures: 20,
        totalLecturesPlanned: 24,
        isDemonstrationData: true,
      ),
      syllabusOverview:
          'Hands-on laboratory sessions exploring Java collections, multithreading, socket programming, and JDBC connectivity.',
      units: [
        CourseUnit(
          unitNumber: 1,
          title: 'OOP Foundations & Exception Handling',
          description: 'Classes, inheritance, polymorphism, and custom exception hierarchies.',
          plannedLectures: 6,
        ),
        CourseUnit(
          unitNumber: 2,
          title: 'Java Collections Framework & Generics',
          description: 'List, Set, Map implementations, iterators, and generic algorithm design.',
          plannedLectures: 8,
        ),
        CourseUnit(
          unitNumber: 3,
          title: 'I/O Streams & Database Connectivity',
          description: 'File streams, serialization, JDBC drivers, and prepared statements.',
          plannedLectures: 10,
        ),
      ],
      isDemonstrationData: true,
    ),
  };

  @override
  Future<List<CourseEnrollment>> getEnrolledCourses({required String studentId}) async {
    if (simulatedDelay > Duration.zero) {
      await Future.delayed(simulatedDelay);
    }

    if (shouldSimulateError || studentId == 'student-error') {
      throw Exception('Simulated network communication failure while loading courses');
    }

    // Return student-specific enrollments
    final normalizedId = studentId.toLowerCase().trim();
    if (normalizedId == 'student-saniya' || normalizedId == 'saniya' || normalizedId == '24') {
      return _saniyaCourses;
    } else if (normalizedId == 'student-aarav' || normalizedId == 'aarav') {
      return _aaravCourses;
    } else if (normalizedId.isEmpty || normalizedId == 'student-empty') {
      // Empty enrollments for fresh or unenrolled student
      return [];
    }

    // Fallback: If an arbitrary ID is entered during demo (e.g. college login ID), default to Saniya's courses
    return _saniyaCourses;
  }

  @override
  Future<CourseDetail?> getCourseDetails({required String courseOfferingId}) async {
    if (simulatedDelay > Duration.zero) {
      await Future.delayed(simulatedDelay);
    }

    if (shouldSimulateError) {
      throw Exception('Simulated network failure loading course details');
    }

    if (_courseDetailsMap.containsKey(courseOfferingId)) {
      return _courseDetailsMap[courseOfferingId];
    }

    // Synthesize a clean fallback detail if offering ID not explicitly pre-mapped
    final matchingEnrollment = [
      ..._saniyaCourses,
      ..._aaravCourses,
    ].firstWhere(
      (c) => c.courseOfferingId == courseOfferingId,
      orElse: () => const CourseEnrollment(
        courseOfferingId: 'offering-generic',
        courseCode: 'GEN-101',
        courseTitle: 'Academic Course',
        termName: 'Current Term',
        primaryTeacher: 'Faculty Member',
        credits: 3,
        conductedLectures: 15,
        totalLecturesPlanned: 30,
        isDemonstrationData: true,
      ),
    );

    return CourseDetail(
      enrollment: matchingEnrollment,
      syllabusOverview:
          'Academic syllabus and units for ${matchingEnrollment.courseTitle} (${matchingEnrollment.courseCode}). [Demonstration data].',
      units: const [
        CourseUnit(
          unitNumber: 1,
          title: 'Unit 1: Fundamental Concepts & Overview',
          description: 'Introduction, scope, methodology, and baseline academic principles.',
          plannedLectures: 8,
        ),
        CourseUnit(
          unitNumber: 2,
          title: 'Unit 2: Core Architecture & Methods',
          description: 'Detailed analysis, architectural frameworks, and implementation models.',
          plannedLectures: 10,
        ),
        CourseUnit(
          unitNumber: 3,
          title: 'Unit 3: Applied Practice & Case Studies',
          description: 'Real-world problem solving, practical assignments, and evaluation.',
          plannedLectures: 8,
        ),
      ],
      isDemonstrationData: true,
    );
  }
}
