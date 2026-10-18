import 'package:frontend/src/features/materials/models/study_material_models.dart';

/// Abstract contract for study materials retrieval.
/// Prepares for alignment with Spring Boot endpoints:
/// - GET /api/courses/{offeringId}/materials
/// - GET /api/courses/{offeringId}/units/{unitNumber}/materials
abstract class StudyMaterialsRepository {
  Future<List<StudyMaterialItem>> getMaterialsForCourse({required String courseOfferingId});
  Future<List<StudyMaterialItem>> getMaterialsForUnit({
    required String courseOfferingId,
    required int unitNumber,
  });
  Future<StudyMaterialItem?> getMaterialDetails({required String materialId});
}

/// [DEMONSTRATION ONLY]: In-memory mock repository supplying course- and unit-specific fixtures.
/// Does not connect to cloud object storage. Unverified file sizes, faculty dates,
/// and document descriptions are demonstration approximations.
class MockStudyMaterialsRepository implements StudyMaterialsRepository {
  final Duration simulatedDelay;
  final bool shouldSimulateError;

  const MockStudyMaterialsRepository({
    this.simulatedDelay = Duration.zero,
    this.shouldSimulateError = false,
  });

  static const List<StudyMaterialItem> _allMockMaterials = [
    // --- UI/UX Design (offering-mj302) ---
    StudyMaterialItem(
      id: 'mat-uiux-u1-1',
      courseOfferingId: 'offering-mj302',
      unitNumber: 1,
      title: 'Unit 1 - Design Thinking Frameworks.pdf',
      fileName: 'Unit_1_Design_Thinking_Frameworks.pdf',
      description:
          'Core foundational reading on user empathy, persona synthesis, and double-diamond design methodology. [Demonstration Data]',
      resourceType: MaterialResourceType.pdf,
      fileSize: '2.8 MB',
      uploadDate: '01 Sep 2026',
      uploaderName: 'Mrs. Shubhangi Phade',
      resourceUrl: 'mock://storage/materials/mj302/u1/design_thinking.pdf',
      isDemonstrationData: true,
    ),
    StudyMaterialItem(
      id: 'mat-uiux-u1-2',
      courseOfferingId: 'offering-mj302',
      unitNumber: 1,
      title: 'Figma Foundations & Shortcut Guide.pdf',
      fileName: 'Figma_Foundations_Guide.pdf',
      description:
          'Practical reference sheet covering essential vector network shortcuts, autolayout setup, and component nesting. [Demonstration Data]',
      resourceType: MaterialResourceType.pdf,
      fileSize: '4.5 MB',
      uploadDate: '05 Sep 2026',
      uploaderName: 'Mrs. Shubhangi Phade',
      resourceUrl: 'mock://storage/materials/mj302/u1/figma_shortcuts.pdf',
      isDemonstrationData: true,
    ),
    StudyMaterialItem(
      id: 'mat-uiux-u2-1',
      courseOfferingId: 'offering-mj302',
      unitNumber: 2,
      title: 'Unit 2 - Design Tokens & 8pt Grid.pptx',
      fileName: 'Unit_2_Design_Tokens_and_Grid.pptx',
      description:
          'Lecture presentation slides on scalable design tokens, WCAG 2.1 color contrast ratios, and spatial grid systems. [Demonstration Data]',
      resourceType: MaterialResourceType.pptx,
      fileSize: '8.4 MB',
      uploadDate: '15 Sep 2026',
      uploaderName: 'Mrs. Shubhangi Phade',
      resourceUrl: 'mock://storage/materials/mj302/u2/design_tokens.pptx',
      isDemonstrationData: true,
    ),
    StudyMaterialItem(
      id: 'mat-uiux-u3-1',
      courseOfferingId: 'offering-mj302',
      unitNumber: 3,
      title: 'Unit 3 - Prototyping Best Practices.docx',
      fileName: 'Unit_3_Prototyping_Best_Practices.docx',
      description:
          'Structured guideline for building high-fidelity interactive component variants and smart animations. [Demonstration Data]',
      resourceType: MaterialResourceType.docx,
      fileSize: '1.2 MB',
      uploadDate: '28 Sep 2026',
      uploaderName: 'Mrs. Shubhangi Phade',
      resourceUrl: 'mock://storage/materials/mj302/u3/prototyping.docx',
      isDemonstrationData: true,
    ),
    StudyMaterialItem(
      id: 'mat-uiux-u3-2',
      courseOfferingId: 'offering-mj302',
      unitNumber: 3,
      title: 'Heuristic Evaluation Checklist (Nielsen Norman Group)',
      fileName: 'NNG_10_Heuristics.web',
      description:
          'Authoritative usability inspection checklist covering user control, consistency, and error prevention. [Demonstration Data]',
      resourceType: MaterialResourceType.link,
      fileSize: 'External Resource',
      uploadDate: '30 Sep 2026',
      uploaderName: 'Mrs. Shubhangi Phade',
      resourceUrl: 'https://www.nngroup.com/articles/ten-usability-heuristics/',
      isDemonstrationData: true,
    ),
    StudyMaterialItem(
      id: 'mat-uiux-u4-1',
      courseOfferingId: 'offering-mj302',
      unitNumber: 4,
      title: 'Unit 4 - Micro-interactions.pdf',
      fileName: 'Unit_4_Micro_interactions.pdf',
      description:
          'Comprehensive module guide on trigger-feedback loops, easing curves, motion principles, and mobile haptic affordances. [Demonstration Data]',
      resourceType: MaterialResourceType.pdf,
      fileSize: '3.6 MB',
      uploadDate: '11 Oct 2026',
      uploaderName: 'Mrs. Shubhangi Phade',
      resourceUrl: 'mock://storage/materials/mj302/u4/micro_interactions.pdf',
      isDemonstrationData: true,
    ),

    // --- Java LAB (P) (offering-cs304p) ---
    StudyMaterialItem(
      id: 'mat-java-u1-1',
      courseOfferingId: 'offering-cs304p',
      unitNumber: 1,
      title: 'Unit 1 - Lab Manual & Setup.pdf',
      fileName: 'Java_Lab_Manual_Unit1.pdf',
      description:
          'JDK 21 installation guide, Maven environment variables, and introductory class hierarchy exercises. [Demonstration Data]',
      resourceType: MaterialResourceType.pdf,
      fileSize: '1.9 MB',
      uploadDate: '08 Sep 2026',
      uploaderName: 'ND & Ms. Sujata Kangune',
      resourceUrl: 'mock://storage/materials/cs304p/u1/lab_manual.pdf',
      isDemonstrationData: true,
    ),
    StudyMaterialItem(
      id: 'mat-java-u2-1',
      courseOfferingId: 'offering-cs304p',
      unitNumber: 2,
      title: 'Unit 2 - Collections & Generics Cheatsheet.docx',
      fileName: 'Collections_Cheatsheet.docx',
      description:
          'Summary of Big-O complexities and time-space tradeoffs for ArrayList, LinkedList, HashMap, and TreeMap. [Demonstration Data]',
      resourceType: MaterialResourceType.docx,
      fileSize: '1.1 MB',
      uploadDate: '22 Sep 2026',
      uploaderName: 'ND & Ms. Sujata Kangune',
      resourceUrl: 'mock://storage/materials/cs304p/u2/collections.docx',
      isDemonstrationData: true,
    ),
    StudyMaterialItem(
      id: 'mat-java-u3-1',
      courseOfferingId: 'offering-cs304p',
      unitNumber: 3,
      title: 'Unit 3 - JDBC Architecture & PostgreSQL Driver.pptx',
      fileName: 'JDBC_Architecture.pptx',
      description:
          'Connection pooling, connection string anatomy, and SQL injection prevention via PreparedStatement. [Demonstration Data]',
      resourceType: MaterialResourceType.pptx,
      fileSize: '5.2 MB',
      uploadDate: '02 Oct 2026',
      uploaderName: 'ND & Ms. Sujata Kangune',
      resourceUrl: 'mock://storage/materials/cs304p/u3/jdbc_architecture.pptx',
      isDemonstrationData: true,
    ),
  ];

  @override
  Future<List<StudyMaterialItem>> getMaterialsForCourse({required String courseOfferingId}) async {
    if (simulatedDelay > Duration.zero) {
      await Future.delayed(simulatedDelay);
    }

    if (shouldSimulateError || courseOfferingId == 'offering-error') {
      throw Exception('Simulated network communication failure while loading study materials');
    }

    return _allMockMaterials
        .where((item) => item.courseOfferingId == courseOfferingId)
        .toList();
  }

  @override
  Future<List<StudyMaterialItem>> getMaterialsForUnit({
    required String courseOfferingId,
    required int unitNumber,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future.delayed(simulatedDelay);
    }

    if (shouldSimulateError || courseOfferingId == 'offering-error') {
      throw Exception('Simulated network communication failure while loading unit materials');
    }

    return _allMockMaterials
        .where((item) =>
            item.courseOfferingId == courseOfferingId && item.unitNumber == unitNumber)
        .toList();
  }

  @override
  Future<StudyMaterialItem?> getMaterialDetails({required String materialId}) async {
    if (simulatedDelay > Duration.zero) {
      await Future.delayed(simulatedDelay);
    }

    if (shouldSimulateError) {
      throw Exception('Simulated network failure loading material detail');
    }

    try {
      return _allMockMaterials.firstWhere((item) => item.id == materialId);
    } catch (_) {
      return null;
    }
  }
}
