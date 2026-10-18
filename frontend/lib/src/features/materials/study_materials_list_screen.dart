import 'package:flutter/material.dart';
import 'package:frontend/src/core/theme/app_colors.dart';
import 'package:frontend/src/core/theme/app_typography.dart';
import 'package:frontend/src/features/materials/material_detail_screen.dart';
import 'package:frontend/src/features/materials/models/study_material_models.dart';
import 'package:frontend/src/features/materials/repositories/study_materials_repository.dart';
import 'package:frontend/src/shared/widgets/app_card.dart';
import 'package:frontend/src/shared/widgets/pill_badge.dart';

/// Screen displaying a filterable list of study materials for a specific course offering.
class StudyMaterialsListScreen extends StatefulWidget {
  final String courseOfferingId;
  final String courseCode;
  final String courseTitle;
  final int? initialUnitFilter;
  final StudyMaterialsRepository repository;

  const StudyMaterialsListScreen({
    super.key,
    required this.courseOfferingId,
    this.courseCode = 'MJ-302',
    this.courseTitle = 'UI/UX Design',
    this.initialUnitFilter,
    this.repository = const MockStudyMaterialsRepository(),
  });

  @override
  State<StudyMaterialsListScreen> createState() => _StudyMaterialsListScreenState();
}

class _StudyMaterialsListScreenState extends State<StudyMaterialsListScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  List<StudyMaterialItem> _materials = const [];
  int? _selectedUnit;

  @override
  void initState() {
    super.initState();
    _selectedUnit = widget.initialUnitFilter;
    _loadMaterials();
  }

  Future<void> _loadMaterials() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final items = await widget.repository.getMaterialsForCourse(
        courseOfferingId: widget.courseOfferingId,
      );
      if (mounted) {
        setState(() {
          _materials = items;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
          _isLoading = false;
        });
      }
    }
  }

  List<StudyMaterialItem> get _filteredMaterials {
    if (_selectedUnit == null) {
      return _materials;
    }
    return _materials.where((m) => m.unitNumber == _selectedUnit).toList();
  }

  List<int> get _availableUnits {
    final set = <int>{};
    for (final m in _materials) {
      set.add(m.unitNumber);
    }
    final list = set.toList()..sort();
    return list;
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

  void _navigateToDetail(StudyMaterialItem item) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MaterialDetailScreen(
          material: item,
          courseCode: widget.courseCode,
          courseTitle: widget.courseTitle,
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
        child: _buildBody(),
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
                  key: const Key('study_materials_back_button'),
                  icon: const Icon(Icons.arrow_back, color: AppColors.textNavy, size: 22),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: 4),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Study Materials',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    Text(
                      widget.courseCode,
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

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        key: Key('materials_loading_indicator'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.brandRedDark),
            ),
            SizedBox(height: 12),
            Text(
              'Loading study materials...',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        key: const Key('materials_error_view'),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: AppColors.redLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.error_outline_rounded,
                  color: AppColors.red,
                  size: 28,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Unable to Load Materials',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                key: const Key('materials_retry_button'),
                onPressed: _loadMaterials,
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text('Try Again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandRedDark,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final filtered = _filteredMaterials;

    return ListView(
      key: const PageStorageKey<String>('study_materials_list_view'),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      children: [
        _buildHeaderRow(),
        const SizedBox(height: 14),
        _buildUnitFilterCarousel(),
        const SizedBox(height: 16),
        if (filtered.isEmpty)
          _buildEmptyUnitView()
        else
          ...filtered.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildMaterialCard(item),
              )),
      ],
    );
  }

  Widget _buildHeaderRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.courseTitle,
                style: AppTypography.pageTitle.copyWith(fontSize: 18),
              ),
              const SizedBox(height: 2),
              Text(
                'Course Resources • ${_materials.length} Materials Total',
                style: AppTypography.caption,
              ),
            ],
          ),
        ),
        PillBadge(
          label: widget.courseCode,
          backgroundColor: AppColors.brandRedLight,
          textColor: AppColors.brandRedDark,
          borderColor: AppColors.brandRedBorder,
        ),
      ],
    );
  }

  Widget _buildUnitFilterCarousel() {
    final units = _availableUnits;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildFilterChip(
            key: const Key('unit_filter_all'),
            label: 'All Units',
            isSelected: _selectedUnit == null,
            onTap: () {
              setState(() {
                _selectedUnit = null;
              });
            },
          ),
          ...units.map((u) {
            return Padding(
              padding: const EdgeInsets.only(left: 8),
              child: _buildFilterChip(
                key: Key('unit_filter_$u'),
                label: 'Unit $u',
                isSelected: _selectedUnit == u,
                onTap: () {
                  setState(() {
                    _selectedUnit = u;
                  });
                },
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required Key key,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      key: key,
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.brandRedDark : AppColors.cardBg,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: isSelected ? AppColors.brandRedDark : AppColors.cardBorder,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            color: isSelected ? Colors.white : AppColors.textNavy,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyUnitView() {
    return Center(
      key: const Key('materials_empty_view'),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: Color(0xFFF1F5F9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.folder_open_rounded,
                color: AppColors.textMuted,
                size: 28,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              _selectedUnit != null
                  ? 'No materials uploaded for Unit $_selectedUnit'
                  : 'No materials available for this course',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            const Text(
              'Course instructors upload study materials during the semester as syllabus progression occurs.',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMaterialCard(StudyMaterialItem item) {
    final formatColor = _getFormatColor(item.resourceType);
    final formatBg = _getFormatBg(item.resourceType);

    return AppCard(
      key: Key('material_card_${item.id}'),
      leftAccentColor: formatColor,
      padding: const EdgeInsets.all(14),
      onTap: () => _navigateToDetail(item),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: formatBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(_getFormatIcon(item.resourceType), size: 22, color: formatColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    PillBadge(
                      label: 'Unit ${item.unitNumber}',
                      backgroundColor: const Color(0xFFF1F5F9),
                      textColor: AppColors.textNavy,
                      fontSize: 9,
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      item.fileSize,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      item.uploadDate,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.uploaderName,
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(
            Icons.arrow_forward_ios_rounded,
            size: 13,
            color: AppColors.textSubtle,
          ),
        ],
      ),
    );
  }
}
