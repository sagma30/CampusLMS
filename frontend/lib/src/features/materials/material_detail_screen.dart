import 'package:flutter/material.dart';
import 'package:frontend/src/core/theme/app_colors.dart';
import 'package:frontend/src/core/theme/app_typography.dart';
import 'package:frontend/src/features/materials/models/study_material_models.dart';
import 'package:frontend/src/shared/widgets/app_card.dart';
import 'package:frontend/src/shared/widgets/pill_badge.dart';

/// Screen displaying complete metadata and simulated access actions for a study material item.
class MaterialDetailScreen extends StatelessWidget {
  final StudyMaterialItem material;
  final String courseCode;
  final String courseTitle;

  const MaterialDetailScreen({
    super.key,
    required this.material,
    this.courseCode = 'MJ-302',
    this.courseTitle = 'UI/UX Design',
  });

  Color _getFormatColor() {
    switch (material.resourceType) {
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

  Color _getFormatBg() {
    switch (material.resourceType) {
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

  IconData _getFormatIcon() {
    switch (material.resourceType) {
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

  void _showSimulatedActionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Icon(
                material.resourceType == MaterialResourceType.link
                    ? Icons.open_in_new_rounded
                    : Icons.download_rounded,
                color: AppColors.brandRedDark,
              ),
              const SizedBox(width: 8),
              Text(
                material.resourceType == MaterialResourceType.link
                    ? 'External Resource'
                    : 'Download Material',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                material.fileName,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(height: 8),
              const Text(
                'Demonstration Mode Notice:\n'
                'Real file transfers and S3 object storage integrate with Spring Boot in future backend stages. This preview verifies that material metadata and authorization rules function correctly.',
                style: TextStyle(fontSize: 12, color: AppColors.textBody, height: 1.4),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Dismiss', style: TextStyle(color: AppColors.brandRedDark)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final formatColor = _getFormatColor();
    final formatBg = _getFormatBg();

    return Scaffold(
      backgroundColor: AppColors.canvasBg,
      appBar: _buildAppBar(context),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeroCard(formatBg, formatColor),
              const SizedBox(height: 16),
              _buildMetadataGrid(),
              const SizedBox(height: 20),
              _buildDescriptionCard(),
              const SizedBox(height: 24),
              _buildActionButtons(context),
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
                  key: const Key('material_detail_back_button'),
                  icon: const Icon(Icons.arrow_back, color: AppColors.textNavy, size: 22),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: 4),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Material Details',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    Text(
                      '$courseCode • Unit ${material.unitNumber}',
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

  Widget _buildHeroCard(Color formatBg, Color formatColor) {
    return AppCard(
      leftAccentColor: formatColor,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PillBadge(
                label: material.formatBadge,
                backgroundColor: formatBg,
                textColor: formatColor,
                fontSize: 10,
              ),
              const SizedBox(width: 8),
              PillBadge(
                label: 'Unit ${material.unitNumber}',
                backgroundColor: const Color(0xFFF1F5F9),
                textColor: AppColors.textNavy,
                fontSize: 10,
              ),
              const Spacer(),
              if (material.isDemonstrationData)
                const PillBadge(
                  label: 'Demo Fixture',
                  backgroundColor: Color(0xFFFEF3C7),
                  textColor: Color(0xFF92400E),
                  fontSize: 10,
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: formatBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(_getFormatIcon(), size: 26, color: formatColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      material.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$courseTitle ($courseCode)',
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetadataGrid() {
    return Row(
      children: [
        Expanded(
          child: Column(
            children: [
              _buildMetaTile('File Format', material.typeLabel, Icons.category_rounded),
              const SizedBox(height: 8),
              _buildMetaTile('Uploader', material.uploaderName, Icons.person_rounded),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            children: [
              _buildMetaTile('Resource Size', material.fileSize, Icons.data_usage_rounded),
              const SizedBox(height: 8),
              _buildMetaTile('Uploaded Date', material.uploadDate, Icons.calendar_today_rounded),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMetaTile(String label, String value, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Faculty Notes & Instructions',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.brandRedDark,
          ),
        ),
        const SizedBox(height: 8),
        AppCard(
          padding: const EdgeInsets.all(14),
          child: Text(
            material.description,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textBody,
              height: 1.45,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final isLink = material.resourceType == MaterialResourceType.link;

    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton.icon(
            key: const Key('material_download_action_button'),
            onPressed: () => _showSimulatedActionDialog(context),
            icon: Icon(
              isLink ? Icons.open_in_new_rounded : Icons.download_rounded,
              size: 18,
            ),
            label: Text(
              isLink ? 'Open External Web Resource' : 'Download Study Material',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brandRedDark,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(100),
              ),
              elevation: 0,
            ),
          ),
        ),
      ],
    );
  }
}
