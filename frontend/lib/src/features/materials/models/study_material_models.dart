/// Permitted study material resource formats.
/// Strict compliance with project decision: PDF, PPT, PPTX, DOCX.
/// Web reference links are categorized as a distinct resource type.
enum MaterialResourceType {
  pdf,
  pptx,
  ppt,
  docx,
  link,
}

/// Domain model for an academic study material item.
/// Prepares for alignment with Spring Boot study materials metadata API.
class StudyMaterialItem {
  final String id;
  final String courseOfferingId;
  final int unitNumber;
  final String title;
  final String fileName;
  final String description;
  final MaterialResourceType resourceType;
  final String fileSize; // e.g. "3.6 MB" or "External URL"
  final String uploadDate; // e.g. "12 Oct 2026"
  final String uploaderName; // e.g. "Mrs. Shubhangi Phade"
  final String resourceUrl; // mock file path or web link
  final bool isDemonstrationData;

  const StudyMaterialItem({
    required this.id,
    required this.courseOfferingId,
    required this.unitNumber,
    required this.title,
    required this.fileName,
    required this.description,
    required this.resourceType,
    required this.fileSize,
    required this.uploadDate,
    required this.uploaderName,
    required this.resourceUrl,
    this.isDemonstrationData = true,
  });

  String get typeLabel {
    switch (resourceType) {
      case MaterialResourceType.pdf:
        return 'PDF Document';
      case MaterialResourceType.pptx:
        return 'PPTX Presentation';
      case MaterialResourceType.ppt:
        return 'PPT Slides';
      case MaterialResourceType.docx:
        return 'DOCX Document';
      case MaterialResourceType.link:
        return 'Web Resource Link';
    }
  }

  String get formatBadge {
    switch (resourceType) {
      case MaterialResourceType.pdf:
        return 'PDF';
      case MaterialResourceType.pptx:
        return 'PPTX';
      case MaterialResourceType.ppt:
        return 'PPT';
      case MaterialResourceType.docx:
        return 'DOCX';
      case MaterialResourceType.link:
        return 'LINK';
    }
  }
}
