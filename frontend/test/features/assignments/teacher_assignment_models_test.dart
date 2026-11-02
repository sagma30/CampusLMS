import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/features/assignments/models/teacher_assignment_models.dart';

void main() {
  group('TeacherCourseOfferingItem', () {
    test('parses accurately from Spring Boot TeacherCourseOfferingResponse JSON', () {
      final json = {
        'courseOfferingId': 10,
        'courseCode': 'CS301',
        'courseTitle': 'Database Management Systems',
        'termName': 'Fall 2026',
        'programName': 'B.Tech Computer Science',
        'enrolledCount': 45,
        'isPrimary': true,
      };

      final item = TeacherCourseOfferingItem.fromJson(json);

      expect(item.courseOfferingId, 10);
      expect(item.courseCode, 'CS301');
      expect(item.courseTitle, 'Database Management Systems');
      expect(item.termName, 'Fall 2026');
      expect(item.programName, 'B.Tech Computer Science');
      expect(item.enrolledCount, 45);
      expect(item.isPrimary, isTrue);
    });

    test('handles string-based courseOfferingId and missing non-required fields gracefully', () {
      final json = {
        'courseOfferingId': '25',
        'courseCode': '  CS202  ',
        'courseTitle': 'Data Structures',
        'termName': 'Spring 2026',
        'programName': 'BCA',
        'enrolledCount': 30,
        'primary': true,
      };

      final item = TeacherCourseOfferingItem.fromJson(json);

      expect(item.courseOfferingId, 25);
      expect(item.courseCode, 'CS202');
      expect(item.isPrimary, isTrue);
    });

    test('toJson and copyWith function as expected', () {
      const item = TeacherCourseOfferingItem(
        courseOfferingId: 1,
        courseCode: 'CS101',
        courseTitle: 'Intro to CS',
        termName: 'Fall 2026',
        programName: 'B.Tech CS',
        enrolledCount: 40,
        isPrimary: true,
      );

      final json = item.toJson();
      expect(json['courseOfferingId'], 1);
      expect(json['courseCode'], 'CS101');

      final copied = item.copyWith(enrolledCount: 42);
      expect(copied.enrolledCount, 42);
      expect(copied.courseOfferingId, item.courseOfferingId);
      expect(copied == item, isTrue); // equality based on courseOfferingId
    });
  });

  group('TeacherAssignmentSummaryItem', () {
    test('parses accurately from Spring Boot TeacherAssignmentSummaryResponse JSON', () {
      final json = {
        'id': 101,
        'courseOfferingId': 1,
        'courseCode': 'CS301',
        'courseTitle': 'Database Management Systems',
        'unitNumber': 1,
        'unitTitle': 'Relational Model',
        'title': 'Assignment 1: ER Modeling',
        'description': 'Construct a 3NF schema.',
        'deadline': '2026-10-30T18:00:00Z',
        'maxScore': 100.0,
        'status': 'ACTIVE',
        'enrolledCount': 42,
        'submittedCount': 35,
        'pendingCount': 7,
        'completionPercentage': 83,
        'hasReferenceFile': true,
        'referenceFileName': 'spec.pdf',
      };

      final item = TeacherAssignmentSummaryItem.fromJson(json);

      expect(item.id, 101);
      expect(item.courseOfferingId, 1);
      expect(item.courseCode, 'CS301');
      expect(item.unitNumber, 1);
      expect(item.unitTitle, 'Relational Model');
      expect(item.title, 'Assignment 1: ER Modeling');
      expect(item.description, 'Construct a 3NF schema.');
      expect(item.deadline.isUtc, isTrue);
      expect(item.deadline.year, 2026);
      expect(item.deadline.month, 10);
      expect(item.deadline.day, 30);
      expect(item.maxScore, 100.0);
      expect(item.status, 'ACTIVE');
      expect(item.isActive, isTrue);
      expect(item.isClosed, isFalse);
      expect(item.enrolledCount, 42);
      expect(item.submittedCount, 35);
      expect(item.pendingCount, 7);
      expect(item.completionPercentage, 83);
      expect(item.hasReferenceFile, isTrue);
      expect(item.referenceFileName, 'spec.pdf');
    });

    test('correctly evaluates CLOSED status and handles null unit/reference file', () {
      final json = {
        'id': 102,
        'courseOfferingId': 1,
        'courseCode': 'CS301',
        'courseTitle': 'Database Management Systems',
        'title': 'Pop Quiz 1',
        'description': 'Quick check',
        'status': 'CLOSED',
        'enrolledCount': 40,
        'submittedCount': 40,
        'pendingCount': 0,
        'completionPercentage': 100,
        'hasReferenceFile': false,
      };

      final item = TeacherAssignmentSummaryItem.fromJson(json);

      expect(item.id, 102);
      expect(item.unitNumber, isNull);
      expect(item.unitTitle, isNull);
      expect(item.isActive, isFalse);
      expect(item.isClosed, isTrue);
      expect(item.hasReferenceFile, isFalse);
      expect(item.referenceFileName, isNull);
    });

    test('toJson and copyWith operate reliably', () {
      final item = TeacherAssignmentSummaryItem(
        id: 5,
        courseOfferingId: 10,
        courseCode: 'CS101',
        courseTitle: 'Intro',
        title: 'Task 1',
        description: 'Do task',
        deadline: DateTime.utc(2026, 11, 1),
        status: 'ACTIVE',
        enrolledCount: 30,
        submittedCount: 15,
        pendingCount: 15,
        completionPercentage: 50,
      );

      final json = item.toJson();
      expect(json['id'], 5);
      expect(json['status'], 'ACTIVE');

      final updated = item.copyWith(status: 'CLOSED', submittedCount: 30);
      expect(updated.status, 'CLOSED');
      expect(updated.submittedCount, 30);
      expect(updated == item, isTrue); // equality based on id
    });
  });

  group('CreateAssignmentPayload', () {
    test('toJson serializes to Spring Boot CreateAssignmentRequest contract', () {
      final deadline = DateTime.utc(2026, 11, 15, 18, 30);
      final payload = CreateAssignmentPayload(
        title: '  Network Protocol Analysis  ',
        description: '  Analyze TCP handshakes  ',
        deadline: deadline,
        maxScore: 50.0,
        curriculumUnitId: 3,
      );

      final json = payload.toJson();
      expect(json['title'], 'Network Protocol Analysis');
      expect(json['description'], 'Analyze TCP handshakes');
      expect(json['deadline'], '2026-11-15T18:30:00.000Z');
      expect(json['maxScore'], 50.0);
      expect(json['curriculumUnitId'], 3);
    });

    test('toJson excludes null curriculumUnitId and empty description', () {
      final deadline = DateTime.utc(2026, 12, 1, 23, 59);
      final payload = CreateAssignmentPayload(
        title: 'Quick Quiz',
        deadline: deadline,
      );

      final json = payload.toJson();
      expect(json['title'], 'Quick Quiz');
      expect(json.containsKey('description'), isFalse);
      expect(json.containsKey('curriculumUnitId'), isFalse);
      expect(json['maxScore'], 100.0);
    });
  });

  group('TeacherAssignmentDetailItem', () {
    test('parses accurately from Spring Boot TeacherAssignmentDetailResponse JSON', () {
      final json = {
        'id': 201,
        'courseOfferingId': 50,
        'courseCode': 'MJ-302',
        'courseTitle': 'UI/UX Design',
        'academicTermName': 'Fall Term 2026',
        'programName': 'BCA',
        'semesterName': 'Semester V',
        'unitNumber': 4,
        'unitTitle': 'Interaction Design',
        'title': 'Interactive Mobile Wireframes',
        'description': 'Create five wireframe artboards',
        'deadline': '2026-10-25T18:00:00Z',
        'maxScore': 20.0,
        'referenceFileName': 'spec.pdf',
        'referenceFileSizeBytes': 1024,
        'referenceMimeType': 'application/pdf',
        'enrolledCount': 45,
        'submittedCount': 10,
        'pendingCount': 35,
        'completionPercentage': 22,
        'reviewedCount': 5,
        'status': 'ACTIVE',
      };

      final item = TeacherAssignmentDetailItem.fromJson(json);

      expect(item.id, 201);
      expect(item.courseOfferingId, 50);
      expect(item.courseCode, 'MJ-302');
      expect(item.courseTitle, 'UI/UX Design');
      expect(item.academicTermName, 'Fall Term 2026');
      expect(item.programName, 'BCA');
      expect(item.unitNumber, 4);
      expect(item.unitTitle, 'Interaction Design');
      expect(item.title, 'Interactive Mobile Wireframes');
      expect(item.deadline.year, 2026);
      expect(item.maxScore, 20.0);
      expect(item.hasReferenceFile, isTrue);
      expect(item.referenceFileName, 'spec.pdf');
      expect(item.enrolledCount, 45);
      expect(item.submittedCount, 10);
      expect(item.pendingCount, 35);
      expect(item.reviewedCount, 5);
      expect(item.status, 'ACTIVE');
      expect(item.isActive, isTrue);

      final summary = item.toSummaryItem();
      expect(summary.id, 201);
      expect(summary.title, 'Interactive Mobile Wireframes');
      expect(summary.unitNumber, 4);
      expect(summary.hasReferenceFile, isTrue);
    });
  });

  group('TeacherSubmissionRosterItem', () {
    test('parses accurately from StudentSubmissionRosterItemResponse JSON', () {
      final json = {
        'studentProfileId': 2,
        'studentId': 'CS-2023-014',
        'firstName': 'Priya',
        'lastName': 'Patel',
        'fullName': 'Priya Patel',
        'rollNumber': 'A-14',
        'submissionId': 502,
        'submissionStatus': 'SUBMITTED',
        'submittedAt': '2026-10-25T14:30:00Z',
        'isLate': false,
        'fileName': 'solution.docx',
        'fileSizeBytes': 2450000,
        'mimeType': 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
        'version': 1,
        'isReviewed': true,
        'score': 88.5,
      };

      final item = TeacherSubmissionRosterItem.fromJson(json);

      expect(item.studentProfileId, 2);
      expect(item.studentId, 'CS-2023-014');
      expect(item.fullName, 'Priya Patel');
      expect(item.rollNumber, 'A-14');
      expect(item.submissionId, 502);
      expect(item.submissionStatus, 'SUBMITTED');
      expect(item.isSubmitted, isTrue);
      expect(item.isPending, isFalse);
      expect(item.isLate, isFalse);
      expect(item.isReviewed, isTrue);
      expect(item.isEvaluated, isTrue);
      expect(item.score, 88.5);
      expect(item.fileName, 'solution.docx');
      expect(item.formattedFileSize, contains('MB'));
    });

    test('handles unsubmitted pending student accurately', () {
      final json = {
        'studentProfileId': 5,
        'studentId': 'CS-2023-042',
        'firstName': 'Vikram',
        'lastName': 'Singh',
        'rollNumber': 'A-42',
        'submissionStatus': 'PENDING',
        'isLate': false,
        'isReviewed': false,
      };

      final item = TeacherSubmissionRosterItem.fromJson(json);

      expect(item.studentProfileId, 5);
      expect(item.fullName, 'Vikram Singh');
      expect(item.isSubmitted, isFalse);
      expect(item.isPending, isTrue);
      expect(item.isEvaluated, isFalse);
      expect(item.submissionId, isNull);
      expect(item.fileName, isNull);
    });
  });

  group('AssignmentStatusBreakdown', () {
    test('parses accurately from AssignmentStatusBreakdownResponse JSON', () {
      final json = {
        'assignmentId': 101,
        'assignmentTitle': 'Assignment 1: ER Modeling',
        'courseCode': 'CS301',
        'courseTitle': 'Database Management Systems',
        'termBatchLabel': 'Fall 2026 • Div A',
        'totalEnrolled': 42,
        'submittedCount': 35,
        'pendingCount': 7,
        'reviewedCount': 12,
        'submissionPercentage': 83,
        'onTimeRatePercentage': 94,
        'deadline': '2026-10-30T18:00:00Z',
        'recentTurnIns': [
          {
            'studentProfileId': 2,
            'studentId': 'CS-2023-014',
            'firstName': 'Priya',
            'lastName': 'Patel',
            'fullName': 'Priya Patel',
            'rollNumber': 'A-14',
            'submissionId': 502,
            'submissionStatus': 'SUBMITTED',
            'submittedAt': '2026-10-25T14:30:00Z',
            'isLate': false,
            'fileName': 'solution.docx',
            'fileSizeBytes': 2450000,
            'isReviewed': false,
          }
        ],
      };

      final breakdown = AssignmentStatusBreakdown.fromJson(json);

      expect(breakdown.assignmentId, 101);
      expect(breakdown.assignmentTitle, 'Assignment 1: ER Modeling');
      expect(breakdown.totalEnrolled, 42);
      expect(breakdown.submittedCount, 35);
      expect(breakdown.pendingCount, 7);
      expect(breakdown.reviewedCount, 12);
      expect(breakdown.submissionPercentage, 83);
      expect(breakdown.onTimeRatePercentage, 94);
      expect(breakdown.recentTurnIns.length, 1);
      expect(breakdown.recentTurnIns.first.studentProfileId, 2);
    });
  });

  group('TeacherStudentSubmissionDetail', () {
    test('parses accurately from TeacherStudentSubmissionDetailResponse JSON', () {
      final json = {
        'submissionId': 502,
        'assignmentId': 101,
        'assignmentTitle': 'Assignment 1: ER Modeling',
        'courseCode': 'CS301',
        'courseTitle': 'Database Management Systems',
        'unitNumber': 1,
        'unitTitle': 'Relational Model',
        'studentProfileId': 2,
        'studentId': 'CS-2023-014',
        'fullName': 'Priya Patel',
        'rollNumber': 'A-14',
        'programSemesterLabel': 'B.Tech CS • Sem 5',
        'submittedAt': '2026-10-25T14:30:00Z',
        'deadline': '2026-10-30T18:00:00Z',
        'isLate': false,
        'studentNote': 'All normalization steps completed.',
        'fileName': 'er_solution.docx',
        'fileSizeBytes': 2450000,
        'mimeType': 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
        'version': 1,
        'reviewedAt': '2026-10-26T10:00:00Z',
        'score': 95.0,
        'maxScore': 100.0,
        'feedback': 'Excellent work and neat documentation.',
        'nextStudentProfileId': 3,
      };

      final detail = TeacherStudentSubmissionDetail.fromJson(json);

      expect(detail.submissionId, 502);
      expect(detail.assignmentId, 101);
      expect(detail.studentProfileId, 2);
      expect(detail.fullName, 'Priya Patel');
      expect(detail.rollNumber, 'A-14');
      expect(detail.isLate, isFalse);
      expect(detail.studentNote, 'All normalization steps completed.');
      expect(detail.fileName, 'er_solution.docx');
      expect(detail.score, 95.0);
      expect(detail.maxScore, 100.0);
      expect(detail.isReviewed, isTrue);
      expect(detail.feedback, 'Excellent work and neat documentation.');
      expect(detail.nextStudentProfileId, 3);
      expect(detail.formattedFileSize, contains('MB'));
    });
  });

  group('ReviewSubmissionPayload', () {
    test('serializes accurately for JSON payload', () {
      const payload = ReviewSubmissionPayload(
        score: 85.0,
        feedback: 'Good effort with room for optimization.',
      );

      final json = payload.toJson();

      expect(json['score'], 85.0);
      expect(json['feedback'], 'Good effort with room for optimization.');
    });

    test('serializes null feedback and score correctly', () {
      const payload = ReviewSubmissionPayload(
        score: 90.0,
        feedback: '   ',
      );

      final json = payload.toJson();

      expect(json['score'], 90.0);
      expect(json['feedback'], isNull);
    });
  });
}

