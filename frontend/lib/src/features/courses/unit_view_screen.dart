import 'package:flutter/material.dart';
import 'package:frontend/src/core/theme/app_colors.dart';
import 'package:frontend/src/core/theme/app_typography.dart';
import 'package:frontend/src/features/courses/models/course_models.dart';
import 'package:frontend/src/features/materials/material_detail_screen.dart';
import 'package:frontend/src/features/materials/models/study_material_models.dart';
import 'package:frontend/src/features/materials/repositories/study_materials_repository.dart';
import 'package:frontend/src/features/materials/study_materials_list_screen.dart';
import 'package:frontend/src/shared/widgets/app_card.dart';
import 'package:frontend/src/shared/widgets/pill_badge.dart';
import 'package:frontend/src/shared/widgets/section_header.dart';

/// Screen displaying the syllabus breakdown and attached materials for a specific course unit.
class UnitViewScreen extends StatefulWidget {
  final CourseUnit unit;
  final String courseOfferingId;
  final String courseCode;
  final String courseTitle;
  final String? facultyName;
  final StudyMaterialsRepository repository;
  final bool isDemonstrationData;

  const UnitViewScreen({
    super.key,
    required this.unit,
    required this.courseOfferingId,
    this.courseCode = 'MJ-302',
    this.courseTitle = 'UI/UX Design',
    this.facultyName,
    this.repository = const MockStudyMaterialsRepository(),
    this.isDemonstrationData = true,
  });

  @override
  State<UnitViewScreen> createState() => _UnitViewScreenState();
}

class _UnitViewScreenState extends State<UnitViewScreen> {
  bool _isLoading = true;
  List<StudyMaterialItem> _unitMaterials = const [];

  @override
  void initState() {
    super.initState();
    _loadUnitMaterials();
  }

  Future<void> _loadUnitMaterials() async {
    try {
      final items = await widget.repository.getMaterialsForUnit(
        courseOfferingId: widget.courseOfferingId,
        unitNumber: widget.unit.unitNumber,
      );
      if (mounted) {
        setState(() {
          _unitMaterials = items;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Color _getFormatColor(MaterialResourceType type) {
    switch (type) {
      case MaterialResourceType.pdf:
        return const Color(0xFFDC2626);
      case MaterialResourceType.pptx:
      case MaterialResourceType.ppt:
        return const Color(0xFFD97706);
      case MaterialResourceType.docx:
        return const Color(0xFF2563EB);
      case MaterialResourceType.link:
        return const Color(0xFF475569);
    }
  }

  Color _getFormatBg(MaterialResourceType type) {
    switch (type) {
      case MaterialResourceType.pdf:
        return const Color(0xFFFEE2E2);
      case MaterialResourceType.pptx:
      case MaterialResourceType.ppt:
        return const Color(0xFFFEF3C7);
      case MaterialResourceType.docx:
        return const Color(0xFFEFF6FF);
      case MaterialResourceType.link:
        return const Color(0xFFF1F5F9);
    }
  }

  IconData _getFormatIcon(MaterialResourceType type) {
    switch (type) {
      case MaterialResourceType.pdf:
        return Icons.picture_as_pdf_rounded;
      case MaterialResourceType.pptx:
      case MaterialResourceType.ppt:
        return Icons.slideshow_rounded;
      case MaterialResourceType.docx:
        return Icons.description_rounded;
      case MaterialResourceType.link:
        return Icons.link_rounded;
    }
  }

  void _navigateToMaterialDetail(StudyMaterialItem material) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MaterialDetailScreen(
          material: material,
          courseCode: widget.courseCode,
          courseTitle: widget.courseTitle,
        ),
      ),
    );
  }

  void _navigateToAllMaterialsForUnit() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => StudyMaterialsListScreen(
          courseOfferingId: widget.courseOfferingId,
          courseCode: widget.courseCode,
          courseTitle: widget.courseTitle,
          initialUnitFilter: widget.unit.unitNumber,
          repository: widget.repository,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasBg,
      appBar: _buildAppBar(context),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeroCard(),
              const SizedBox(height: 16),
              _buildSyllabusDescriptionCard(),
              const SizedBox(height: 20),
              _buildUnitMaterialsSection(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(56),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.cardBg,
          border: Border(bottom: BorderSide(color: AppColors.cardBorder, width: 1)),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                IconButton(
                  key: const Key('unit_view_back_button'),
                  icon: const Icon(Icons.arrow_back, color: AppColors.textNavy, size: 22),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: 4),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Unit Details',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    Text(
                      '${widget.courseCode} • Unit ${widget.unit.unitNumber}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.brandRedDark,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroCard() {
    return AppCard(
      leftAccentColor: AppColors.brandRedDark,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PillBadge(
                label: 'Unit ${widget.unit.unitNumber}',
                backgroundColor: AppColors.brandRedLight,
                textColor: AppColors.brandRedDark,
                borderColor: AppColors.brandRedBorder,
                fontSize: 10,
              ),
              if (widget.unit.plannedLectures != null) ...[
                const SizedBox(width: 8),
                PillBadge(
                  label: '${widget.unit.plannedLectures} Lectures Planned',
                  backgroundColor: const Color(0xFFF1F5F9),
                  textColor: AppColors.textNavy,
                  fontSize: 10,
                ),
              ],
              const Spacer(),
              if (widget.isDemonstrationData)
                const PillBadge(
                  label: 'Demo Fixture',
                  backgroundColor: Color(0xFFFEF3C7),
                  textColor: Color(0xFF92400E),
                  fontSize: 10,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            widget.unit.title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            widget.courseTitle,
            style: AppTypography.caption,
          ),
          if (widget.facultyName != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.person_outline, size: 14, color: AppColors.textMuted),
                const SizedBox(width: 4),
                Text(
                  'Faculty: ${widget.facultyName}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSyllabusDescriptionCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.unit.description.isNotEmpty) ...[
          const SectionHeader(title: 'Syllabus Breakdown'),
          const SizedBox(height: 8),
          AppCard(
            padding: const EdgeInsets.all(14),
            child: Text(
              widget.unit.description,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textBody,
                height: 1.45,
              ),
            ),
          ),
          if (widget.unit.topics.isNotEmpty) const SizedBox(height: 16),
        ],
        if (widget.unit.topics.isNotEmpty) ...[
          SectionHeader(
            title: 'Topics & Subtopics',
            trailing: Text(
              '${widget.unit.topics.length} Topics',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
              ),
            ),
          ),
          const SizedBox(height: 8),
          ...widget.unit.topics.map((topic) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                key: Key('topic_card_${topic.topicCode}'),
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PillBadge(
                          label: topic.topicCode,
                          backgroundColor: const Color(0xFFF1F5F9),
                          textColor: AppColors.brandRedDark,
                          borderColor: AppColors.brandRedBorder,
                          fontSize: 11,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            topic.title,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (topic.subtopics.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        topic.subtopics,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textBody,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
        ],
      ],
    );
  }

  Widget _buildUnitMaterialsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Attached Unit Materials',
          trailing: Text(
            '${_unitMaterials.length} Items',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
            ),
          ),
        ),
        const SizedBox(height: 10),
        if (_isLoading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.brandRedDark),
              ),
            ),
          )
        else if (_unitMaterials.isEmpty)
          AppCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded, size: 20, color: AppColors.textMuted),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'No study materials uploaded for Unit ${widget.unit.unitNumber} yet.',
                    style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                  ),
                ),
              ],
            ),
          )
        else ...[
          ..._unitMaterials.map((mat) {
            final formatColor = _getFormatColor(mat.resourceType);
            final formatBg = _getFormatBg(mat.resourceType);

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                key: Key('unit_material_card_${mat.id}'),
                leftAccentColor: formatColor,
                padding: const EdgeInsets.all(12),
                onTap: () => _navigateToMaterialDetail(mat),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: formatBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(_getFormatIcon(mat.resourceType), size: 20, color: formatColor),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            mat.title,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${mat.fileSize} • ${mat.uploaderName}',
                            style: AppTypography.caption,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 13,
                      color: AppColors.textSubtle,
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              key: const Key('unit_browse_all_materials_button'),
              onPressed: _navigateToAllMaterialsForUnit,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.brandRedDark,
                side: const BorderSide(color: AppColors.brandRedDark),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
              ),
              child: Text('Browse All Materials for Unit ${widget.unit.unitNumber}'),
            ),
          ),
        ],
      ],
    );
  }
}
