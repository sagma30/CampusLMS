import 'package:flutter/material.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/theme/app_colors.dart';
import 'package:frontend/src/features/admin/models/admin_curriculum_models.dart';
import 'package:frontend/src/features/admin/repositories/admin_curriculum_repository.dart';
import 'package:frontend/src/shared/widgets/app_card.dart';
import 'package:frontend/src/shared/widgets/pill_badge.dart';

/// Screen allowing administrators and department heads to inspect, edit, validate,
/// publish, and revision an official course curriculum, including its units and topics.
class AdminCurriculumDetailScreen extends StatefulWidget {
  final int curriculumId;
  final AdminCurriculumRepository repository;

  const AdminCurriculumDetailScreen({
    super.key,
    required this.curriculumId,
    required this.repository,
  });

  @override
  State<AdminCurriculumDetailScreen> createState() => _AdminCurriculumDetailScreenState();
}

class _AdminCurriculumDetailScreenState extends State<AdminCurriculumDetailScreen> {
  late int _curriculumId;
  bool _isLoading = true;
  String? _errorMessage;
  AdminCurriculumDetailModel? _curriculum;

  bool _isPublishing = false;
  bool _isCreatingRevision = false;

  @override
  void initState() {
    super.initState();
    _curriculumId = widget.curriculumId;
    _loadCurriculum();
  }

  Future<void> _loadCurriculum() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final detail = await widget.repository.getCurriculumDetails(_curriculumId);
      if (!mounted) return;
      setState(() {
        _curriculum = detail;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to load curriculum: $e';
      });
    }
  }

  // =========================================================================
  // ACTIONS: METADATA, UNITS, TOPICS, PUBLISHING, REVISIONING
  // =========================================================================

  Future<void> _editMetadata() async {
    final cur = _curriculum;
    if (cur == null || !cur.isDraft) return;

    final titleController = TextEditingController(text: cur.title);
    final overviewController = TextEditingController(text: cur.syllabusOverview ?? '');
    final schemeController = TextEditingController(text: cur.schemeVersion);

    final formKey = GlobalKey<FormState>();

    final updated = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text(
          'Edit Curriculum Overview',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textDark),
        ),
        content: SizedBox(
          width: 420,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    key: const Key('admin_edit_curriculum_title_input'),
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Curriculum Title *',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Title cannot be blank' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('admin_edit_curriculum_scheme_input'),
                    controller: schemeController,
                    decoration: const InputDecoration(
                      labelText: 'Scheme Version *',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Scheme version is required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('admin_edit_curriculum_overview_input'),
                    controller: overviewController,
                    decoration: const InputDecoration(
                      labelText: 'Syllabus Overview / Course Description *',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 4,
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Syllabus overview is required' : null,
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            key: const Key('admin_edit_curriculum_save_button'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brandRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              if (formKey.currentState?.validate() ?? false) {
                try {
                  final result = await widget.repository.updateCurriculum(
                    id: cur.id,
                    request: UpdateCurriculumRequest(
                      title: titleController.text.trim(),
                      syllabusOverview: overviewController.text.trim(),
                      schemeVersion: schemeController.text.trim(),
                    ),
                  );
                  if (ctx.mounted) Navigator.of(ctx).pop(true);
                  if (mounted) {
                    setState(() {
                      _curriculum = result;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Curriculum updated successfully.')),
                    );
                  }
                } catch (e) {
                  if (ctx.mounted) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      SnackBar(content: Text('Failed to update: $e'), backgroundColor: AppColors.red),
                    );
                  }
                }
              }
            },
            child: const Text('Save Changes'),
          ),
        ],
      ),
    );

    if (updated == true) {
      _loadCurriculum();
    }
  }

  Future<void> _showAddUnitDialog() async {
    final cur = _curriculum;
    if (cur == null || !cur.isDraft) return;

    final nextUnitNumber = cur.units.isEmpty ? 1 : (cur.units.map((u) => u.unitNumber).reduce((a, b) => a > b ? a : b) + 1);
    final unitNumberController = TextEditingController(text: nextUnitNumber.toString());
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    final plannedLecturesController = TextEditingController();

    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text(
          'Add Curriculum Unit',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textDark),
        ),
        content: SizedBox(
          width: 420,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    key: const Key('admin_unit_dialog_number_input'),
                    controller: unitNumberController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Unit Number *',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Unit number is required';
                      final parsed = int.tryParse(v.trim());
                      if (parsed == null || parsed <= 0) return 'Must be a positive number';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('admin_unit_dialog_title_input'),
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Unit Title *',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Title cannot be blank' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('admin_unit_dialog_lectures_input'),
                    controller: plannedLecturesController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Planned Lecture Hours (e.g. 9)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      if (v != null && v.trim().isNotEmpty) {
                        final val = int.tryParse(v.trim());
                        if (val == null || val <= 0) return 'Must be greater than 0';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('admin_unit_dialog_desc_input'),
                    controller: descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Unit Description (optional)',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            key: const Key('admin_unit_dialog_submit_button'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brandRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              if (formKey.currentState?.validate() ?? false) {
                final planned = plannedLecturesController.text.trim().isNotEmpty
                    ? int.tryParse(plannedLecturesController.text.trim())
                    : null;
                try {
                  await widget.repository.addCurriculumUnit(
                    curriculumId: cur.id,
                    request: CreateCurriculumUnitRequest(
                      unitNumber: int.parse(unitNumberController.text.trim()),
                      title: titleController.text.trim(),
                      description: descriptionController.text.trim().isNotEmpty
                          ? descriptionController.text.trim()
                          : null,
                      plannedLectures: planned,
                      sequenceOrder: int.parse(unitNumberController.text.trim()),
                    ),
                  );
                  if (ctx.mounted) Navigator.of(ctx).pop();
                  _loadCurriculum();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Unit added successfully.')),
                    );
                  }
                } catch (e) {
                  if (ctx.mounted) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      SnackBar(content: Text('Failed to add unit: $e'), backgroundColor: AppColors.red),
                    );
                  }
                }
              }
            },
            child: const Text('Add Unit'),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditUnitDialog(AdminCurriculumUnitModel unit) async {
    final cur = _curriculum;
    if (cur == null || !cur.isDraft) return;

    final titleController = TextEditingController(text: unit.title);
    final descriptionController = TextEditingController(text: unit.description ?? '');
    final plannedLecturesController = TextEditingController(
      text: unit.plannedLectures != null ? unit.plannedLectures.toString() : '',
    );

    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(
          'Edit Unit ${unit.unitNumber}',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textDark),
        ),
        content: SizedBox(
          width: 420,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    key: Key('admin_unit_edit_title_input_${unit.id}'),
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Unit Title *',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Title cannot be blank' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: Key('admin_unit_edit_lectures_input_${unit.id}'),
                    controller: plannedLecturesController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Planned Lecture Hours',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      if (v != null && v.trim().isNotEmpty) {
                        final val = int.tryParse(v.trim());
                        if (val == null || val <= 0) return 'Must be greater than 0';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: Key('admin_unit_edit_desc_input_${unit.id}'),
                    controller: descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Unit Description (optional)',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            key: Key('admin_unit_edit_submit_button_${unit.id}'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brandRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              if (formKey.currentState?.validate() ?? false) {
                final planned = plannedLecturesController.text.trim().isNotEmpty
                    ? int.tryParse(plannedLecturesController.text.trim())
                    : null;
                try {
                  await widget.repository.updateCurriculumUnit(
                    curriculumId: cur.id,
                    unitId: unit.id,
                    request: UpdateCurriculumUnitRequest(
                      title: titleController.text.trim(),
                      description: descriptionController.text.trim().isNotEmpty
                          ? descriptionController.text.trim()
                          : null,
                      plannedLectures: planned,
                      sequenceOrder: unit.sequenceOrder,
                    ),
                  );
                  if (ctx.mounted) Navigator.of(ctx).pop();
                  _loadCurriculum();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Unit updated successfully.')),
                    );
                  }
                } catch (e) {
                  if (ctx.mounted) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      SnackBar(content: Text('Failed to update unit: $e'), backgroundColor: AppColors.red),
                    );
                  }
                }
              }
            },
            child: const Text('Save Changes'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteUnit(AdminCurriculumUnitModel unit) async {
    final cur = _curriculum;
    if (cur == null || !cur.isDraft) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBg,
        title: Text('Delete Unit ${unit.unitNumber}?'),
        content: Text(
          'Are you sure you want to remove "${unit.title}" and all of its topics? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            key: Key('admin_unit_delete_confirm_button_${unit.id}'),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.red, foregroundColor: Colors.white),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete Unit'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await widget.repository.deleteCurriculumUnit(
          curriculumId: cur.id,
          unitId: unit.id,
        );
        _loadCurriculum();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Unit removed.')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to delete unit: $e'), backgroundColor: AppColors.red),
          );
        }
      }
    }
  }

  Future<void> _showAddTopicDialog(AdminCurriculumUnitModel unit) async {
    final cur = _curriculum;
    if (cur == null || !cur.isDraft) return;

    final topicCodeController = TextEditingController();
    final titleController = TextEditingController();
    final subtopicsController = TextEditingController();

    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(
          'Add Topic to Unit ${unit.unitNumber}',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textDark),
        ),
        content: SizedBox(
          width: 420,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    key: Key('admin_topic_dialog_code_input_${unit.id}'),
                    controller: topicCodeController,
                    decoration: const InputDecoration(
                      labelText: 'Topic Code (e.g. OOP-01) *',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Topic code is required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: Key('admin_topic_dialog_title_input_${unit.id}'),
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Topic Title *',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Title cannot be blank' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: Key('admin_topic_dialog_subtopics_input_${unit.id}'),
                    controller: subtopicsController,
                    decoration: const InputDecoration(
                      labelText: 'Subtopics / Content Outline *',
                      hintText: 'Comma or newline separated list of concepts covered',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Subtopics content is required' : null,
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            key: Key('admin_topic_dialog_submit_button_${unit.id}'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brandRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              if (formKey.currentState?.validate() ?? false) {
                try {
                  await widget.repository.addCurriculumTopic(
                    curriculumId: cur.id,
                    unitId: unit.id,
                    request: CreateCurriculumTopicRequest(
                      topicCode: topicCodeController.text.trim(),
                      title: titleController.text.trim(),
                      subtopics: subtopicsController.text.trim(),
                      sequenceOrder: unit.topics.length + 1,
                    ),
                  );
                  if (ctx.mounted) Navigator.of(ctx).pop();
                  _loadCurriculum();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Topic added successfully.')),
                    );
                  }
                } catch (e) {
                  if (ctx.mounted) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      SnackBar(content: Text('Failed to add topic: $e'), backgroundColor: AppColors.red),
                    );
                  }
                }
              }
            },
            child: const Text('Add Topic'),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditTopicDialog(AdminCurriculumUnitModel unit, AdminCurriculumTopicModel topic) async {
    final cur = _curriculum;
    if (cur == null || !cur.isDraft) return;

    final topicCodeController = TextEditingController(text: topic.topicCode ?? '');
    final titleController = TextEditingController(text: topic.title);
    final subtopicsController = TextEditingController(text: topic.subtopics ?? '');

    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(
          'Edit Topic: ${topic.topicCode ?? topic.title}',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textDark),
        ),
        content: SizedBox(
          width: 420,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    key: Key('admin_topic_edit_code_input_${topic.id}'),
                    controller: topicCodeController,
                    decoration: const InputDecoration(
                      labelText: 'Topic Code *',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Topic code is required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: Key('admin_topic_edit_title_input_${topic.id}'),
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Topic Title *',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Title cannot be blank' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: Key('admin_topic_edit_subtopics_input_${topic.id}'),
                    controller: subtopicsController,
                    decoration: const InputDecoration(
                      labelText: 'Subtopics / Content Outline *',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Subtopics content is required' : null,
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            key: Key('admin_topic_edit_submit_button_${topic.id}'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brandRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              if (formKey.currentState?.validate() ?? false) {
                try {
                  await widget.repository.updateCurriculumTopic(
                    curriculumId: cur.id,
                    unitId: unit.id,
                    topicId: topic.id,
                    request: UpdateCurriculumTopicRequest(
                      topicCode: topicCodeController.text.trim(),
                      title: titleController.text.trim(),
                      subtopics: subtopicsController.text.trim(),
                      sequenceOrder: topic.sequenceOrder,
                    ),
                  );
                  if (ctx.mounted) Navigator.of(ctx).pop();
                  _loadCurriculum();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Topic updated successfully.')),
                    );
                  }
                } catch (e) {
                  if (ctx.mounted) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      SnackBar(content: Text('Failed to update topic: $e'), backgroundColor: AppColors.red),
                    );
                  }
                }
              }
            },
            child: const Text('Save Changes'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteTopic(AdminCurriculumUnitModel unit, AdminCurriculumTopicModel topic) async {
    final cur = _curriculum;
    if (cur == null || !cur.isDraft) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBg,
        title: Text('Delete Topic ${topic.topicCode ?? ''}?'),
        content: Text('Are you sure you want to remove "${topic.title}" from Unit ${unit.unitNumber}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            key: Key('admin_topic_delete_confirm_button_${topic.id}'),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.red, foregroundColor: Colors.white),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete Topic'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await widget.repository.deleteCurriculumTopic(
          curriculumId: cur.id,
          unitId: unit.id,
          topicId: topic.id,
        );
        _loadCurriculum();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Topic removed.')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to delete topic: $e'), backgroundColor: AppColors.red),
          );
        }
      }
    }
  }

  Future<void> _showValidationDialog() async {
    final cur = _curriculum;
    if (cur == null) return;

    final errors = cur.validationErrors;

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Row(
          children: [
            Icon(
              errors.isEmpty ? Icons.check_circle_outline : Icons.warning_amber_rounded,
              color: errors.isEmpty ? AppColors.green : AppColors.amber,
              size: 24,
            ),
            const SizedBox(width: 8),
            Text(
              errors.isEmpty ? 'Validation Passed' : 'Validation Issues (${errors.length})',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textDark),
            ),
          ],
        ),
        content: SizedBox(
          width: 440,
          child: errors.isEmpty
              ? const Text(
                  'This curriculum meets all institutional completeness checks and is ready to be published.',
                  style: TextStyle(fontSize: 13, color: AppColors.textDark),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'The following issues must be resolved before this curriculum can be published:',
                      style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                    ),
                    const SizedBox(height: 10),
                    ...errors.map((e) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.close, size: 16, color: AppColors.red),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  e,
                                  style: const TextStyle(fontSize: 12, color: AppColors.textDark),
                                ),
                              ),
                            ],
                          ),
                        )),
                  ],
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close', style: TextStyle(color: AppColors.brandRed, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Future<void> _handlePublish() async {
    final cur = _curriculum;
    if (cur == null || !cur.isDraft || _isPublishing) return;

    final errors = cur.validationErrors;
    if (errors.isNotEmpty) {
      await _showValidationDialog();
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        key: const Key('admin_curriculum_publish_confirm_dialog'),
        backgroundColor: AppColors.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text(
          'Publish Curriculum?',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textDark),
        ),
        content: Text(
          'Publishing Revision ${cur.revisionNumber} will make it the official authoritative curriculum for ${cur.courseCode}. '
          'Once published, this revision will be locked and cannot be directly modified. Do you want to proceed?',
          style: const TextStyle(fontSize: 13, color: AppColors.textDark),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            key: const Key('admin_curriculum_publish_confirm_button'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.green,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Publish Now'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => _isPublishing = true);
      try {
        final published = await widget.repository.publishCurriculum(cur.id);
        if (!mounted) return;
        setState(() {
          _curriculum = published;
          _isPublishing = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Curriculum published successfully.'),
            backgroundColor: AppColors.green,
          ),
        );
      } catch (e) {
        if (!mounted) return;
        setState(() => _isPublishing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to publish: $e'), backgroundColor: AppColors.red),
        );
      }
    }
  }

  Future<void> _handleCreateRevision() async {
    final cur = _curriculum;
    if (cur == null || !cur.isPublished || _isCreatingRevision) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        key: const Key('admin_curriculum_revision_confirm_dialog'),
        backgroundColor: AppColors.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text(
          'Create New Draft Revision?',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textDark),
        ),
        content: Text(
          'This will duplicate all units and topics into a new DRAFT Revision ${cur.revisionNumber + 1}. '
          'Revision ${cur.revisionNumber} will remain published and untouched until the new revision is published. Do you want to continue?',
          style: const TextStyle(fontSize: 13, color: AppColors.textDark),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            key: const Key('admin_curriculum_revision_confirm_button'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brandRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Create Draft Revision'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => _isCreatingRevision = true);
      try {
        final newDraft = await widget.repository.createCurriculumRevision(cur.id);
        if (!mounted) return;
        setState(() {
          _curriculumId = newDraft.id;
          _curriculum = newDraft;
          _isCreatingRevision = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Created new Draft Revision ${newDraft.revisionNumber}.'),
            backgroundColor: AppColors.green,
          ),
        );
      } catch (e) {
        if (!mounted) return;
        setState(() => _isCreatingRevision = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to create revision: $e'), backgroundColor: AppColors.red),
        );
      }
    }
  }

  // =========================================================================
  // BUILD METHOD & UI SECTIONS
  // =========================================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasBg,
      appBar: _buildAppBar(),
      body: RefreshIndicator(
        color: AppColors.brandRed,
        onRefresh: _loadCurriculum,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_isLoading)
                _buildLoadingState()
              else if (_errorMessage != null)
                _buildErrorState()
              else if (_curriculum != null) ...[
                _buildHeaderCard(),
                const SizedBox(height: 12),
                if (_curriculum!.isDraft) ...[
                  _buildValidationBanner(),
                  const SizedBox(height: 12),
                ],
                _buildUnitsSection(),
                const SizedBox(height: 24),
              ],
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    final cur = _curriculum;
    final title = cur != null ? '${cur.courseCode} Curriculum' : 'Curriculum Details';

    return AppBar(
      backgroundColor: AppColors.cardBg,
      elevation: 0,
      centerTitle: false,
      leading: IconButton(
        key: const Key('admin_curriculum_detail_back_button'),
        icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
        onPressed: () => Navigator.of(context).pop(),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1.0),
        child: Container(color: AppColors.cardBorder, height: 1.0),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
              letterSpacing: -0.2,
            ),
          ),
          if (cur != null)
            Text(
              'Scheme: ${cur.schemeVersion} • Rev ${cur.revisionNumber}',
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.brandRed,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Container(
      key: const Key('admin_curriculum_detail_loading'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.brandRed),
            ),
            SizedBox(height: 12),
            Text('Loading curriculum details...', style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Container(
      key: const Key('admin_curriculum_detail_error'),
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.redLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.redBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: AppColors.red, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Failed to load curriculum',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.red),
                ),
                const SizedBox(height: 4),
                Text(
                  _errorMessage ?? 'An unexpected error occurred.',
                  style: const TextStyle(fontSize: 12, color: AppColors.textDark),
                ),
                const SizedBox(height: 8),
                InkWell(
                  key: const Key('admin_curriculum_detail_retry'),
                  onTap: _loadCurriculum,
                  child: const Text(
                    'Retry',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brandRed,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard() {
    final cur = _curriculum!;

    Color badgeBg;
    Color badgeText;
    Color badgeBorder;

    if (cur.isPublished) {
      badgeBg = AppColors.greenLight;
      badgeText = AppColors.green;
      badgeBorder = AppColors.greenBorder;
    } else if (cur.isDraft) {
      badgeBg = AppColors.amberLight;
      badgeText = AppColors.amber;
      badgeBorder = AppColors.amberBorder;
    } else {
      badgeBg = AppColors.cardBg;
      badgeText = AppColors.textMuted;
      badgeBorder = AppColors.cardBorder;
    }

    return AppCard(
      key: const Key('admin_curriculum_header_card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  PillBadge(
                    label: cur.courseCode,
                    backgroundColor: AppColors.brandRedLight,
                    textColor: AppColors.brandRedDark,
                    borderColor: AppColors.brandRedBorder,
                  ),
                  const SizedBox(width: 6),
                  PillBadge(
                    label: 'Sem ${cur.semesterNumber ?? '?' }',
                    backgroundColor: AppColors.cardBg,
                    textColor: AppColors.textDark,
                    borderColor: AppColors.cardBorder,
                  ),
                  const SizedBox(width: 6),
                  PillBadge(
                    key: Key('admin_curriculum_status_badge_${cur.id}'),
                    label: cur.status,
                    backgroundColor: badgeBg,
                    textColor: badgeText,
                    borderColor: badgeBorder,
                  ),
                ],
              ),
              if (cur.isDraft)
                IconButton(
                  key: const Key('admin_curriculum_edit_overview_button'),
                  icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.brandRed),
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  tooltip: 'Edit Overview',
                  onPressed: _editMetadata,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            cur.title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textDark),
          ),
          const SizedBox(height: 2),
          Text(
            cur.courseName,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textMuted),
          ),
          const SizedBox(height: 10),

          // Metadata Chips Row
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              PillBadge(
                label: 'Scheme: ${cur.schemeVersion}',
                backgroundColor: AppColors.canvasBg,
                textColor: AppColors.textDark,
                borderColor: AppColors.cardBorder,
              ),
              PillBadge(
                label: 'Revision ${cur.revisionNumber}',
                backgroundColor: AppColors.canvasBg,
                textColor: AppColors.textDark,
                borderColor: AppColors.cardBorder,
              ),
              PillBadge(
                key: const Key('admin_curriculum_total_lectures_badge'),
                label: '${cur.totalPlannedLectures} Lecture Hrs',
                backgroundColor: AppColors.canvasBg,
                textColor: AppColors.brandRedDark,
                borderColor: AppColors.brandRedBorder,
              ),
              PillBadge(
                label: '${cur.units.length} Units • ${cur.topicCount} Topics',
                backgroundColor: AppColors.canvasBg,
                textColor: AppColors.textDark,
                borderColor: AppColors.cardBorder,
              ),
            ],
          ),

          if (cur.syllabusOverview != null && cur.syllabusOverview!.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(height: 1, color: AppColors.cardBorder),
            const SizedBox(height: 8),
            const Text(
              'Course Overview & Objectives',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textDark),
            ),
            const SizedBox(height: 4),
            Text(
              cur.syllabusOverview!,
              style: const TextStyle(fontSize: 12, color: AppColors.textDark, height: 1.4),
            ),
          ],

          if (cur.publishedAt != null) ...[
            const SizedBox(height: 8),
            Text(
              'Published on ${cur.publishedAt!.toLocal().toString().split(' ')[0]}'
              '${cur.publishedByName != null ? ' by ${cur.publishedByName}' : ''}',
              style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: AppColors.textMuted),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildValidationBanner() {
    final cur = _curriculum!;
    final errors = cur.validationErrors;
    final isValid = errors.isEmpty;

    return Container(
      key: const Key('admin_curriculum_validation_banner'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isValid ? AppColors.greenLight : AppColors.amberLight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isValid ? AppColors.greenBorder : AppColors.amberBorder),
      ),
      child: Row(
        children: [
          Icon(
            isValid ? Icons.check_circle_outline : Icons.warning_amber_rounded,
            size: 20,
            color: isValid ? AppColors.green : AppColors.amber,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isValid ? 'Curriculum Ready for Publishing' : 'Incomplete Syllabus (${errors.length} issues)',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isValid ? AppColors.green : AppColors.amber,
                  ),
                ),
                Text(
                  isValid
                      ? 'All required units, planned lecture hours, and topics have been validated.'
                      : 'Review errors before publishing this curriculum.',
                  style: const TextStyle(fontSize: 11, color: AppColors.textDark),
                ),
              ],
            ),
          ),
          if (!isValid)
            TextButton(
              key: const Key('admin_curriculum_review_errors_button'),
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                foregroundColor: AppColors.amber,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              onPressed: _showValidationDialog,
              child: const Text('Review', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
            ),
        ],
      ),
    );
  }

  Widget _buildUnitsSection() {
    final cur = _curriculum!;
    final units = cur.units;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Curriculum Structure (${units.length} Units)',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textDark),
            ),
            Row(
              children: [
                if (cur.isDraft) ...[
                  OutlinedButton.icon(
                    key: const Key('admin_curriculum_add_unit_button'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.brandRed,
                      side: const BorderSide(color: AppColors.brandRedBorder),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      visualDensity: VisualDensity.compact,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    icon: const Icon(Icons.add, size: 15),
                    label: const Text('Add Unit', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                    onPressed: _showAddUnitDialog,
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    key: const Key('admin_curriculum_publish_button'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: cur.isValidForPublish ? AppColors.green : AppColors.brandRed,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      visualDensity: VisualDensity.compact,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    icon: _isPublishing
                        ? const SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.cloud_upload_outlined, size: 15),
                    label: const Text('Publish', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                    onPressed: _isPublishing ? null : _handlePublish,
                  ),
                ] else if (cur.isPublished) ...[
                  ElevatedButton.icon(
                    key: const Key('admin_curriculum_create_revision_button'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brandRed,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      visualDensity: VisualDensity.compact,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    icon: _isCreatingRevision
                        ? const SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.copy_outlined, size: 15),
                    label: const Text('New Revision', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                    onPressed: _isCreatingRevision ? null : _handleCreateRevision,
                  ),
                ],
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),

        if (units.isEmpty)
          Container(
            key: const Key('admin_curriculum_empty_units'),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: const Center(
              child: Column(
                children: [
                  Icon(Icons.menu_book_outlined, size: 36, color: AppColors.textMuted),
                  SizedBox(height: 8),
                  Text(
                    'No units added yet',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textDark),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Tap "Add Unit" to start building the course syllabus modules and topics.',
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: units.length,
            separatorBuilder: (_, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final unit = units[index];
              return _buildUnitCard(unit);
            },
          ),
      ],
    );
  }

  Widget _buildUnitCard(AdminCurriculumUnitModel unit) {
    final cur = _curriculum!;
    final isDraft = cur.isDraft;

    return AppCard(
      key: Key('admin_unit_card_${unit.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.brandRed,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'UNIT ${unit.unitNumber}',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (unit.plannedLectures != null)
                      PillBadge(
                        label: '${unit.plannedLectures} Hrs',
                        backgroundColor: AppColors.brandRedLight,
                        textColor: AppColors.brandRedDark,
                        borderColor: AppColors.brandRedBorder,
                      ),
                  ],
                ),
              ),
              if (isDraft)
                Row(
                  children: [
                    IconButton(
                      key: Key('admin_unit_edit_${unit.id}'),
                      icon: const Icon(Icons.edit_outlined, size: 16, color: AppColors.textMuted),
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      tooltip: 'Edit Unit',
                      onPressed: () => _showEditUnitDialog(unit),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      key: Key('admin_unit_delete_${unit.id}'),
                      icon: const Icon(Icons.delete_outline, size: 16, color: AppColors.red),
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      tooltip: 'Delete Unit',
                      onPressed: () => _confirmDeleteUnit(unit),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            unit.title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textDark),
          ),
          if (unit.description != null && unit.description!.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              unit.description!,
              style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
            ),
          ],
          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.cardBorder),
          const SizedBox(height: 8),

          // Topics header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Topics (${unit.topics.length})',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textDark),
              ),
              if (isDraft)
                InkWell(
                  key: Key('admin_unit_add_topic_${unit.id}'),
                  onTap: () => _showAddTopicDialog(unit),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                    child: Row(
                      children: [
                        Icon(Icons.add, size: 14, color: AppColors.brandRed),
                        SizedBox(width: 2),
                        Text(
                          'Add Topic',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.brandRed,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),

          if (unit.topics.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: const Text(
                'No topics defined for this unit. At least 1 topic is required before publishing.',
                style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: AppColors.textMuted),
              ),
            )
          else
            ...unit.topics.map((topic) => _buildTopicRow(unit, topic)),
        ],
      ),
    );
  }

  Widget _buildTopicRow(AdminCurriculumUnitModel unit, AdminCurriculumTopicModel topic) {
    final cur = _curriculum!;
    final isDraft = cur.isDraft;

    return Container(
      key: Key('admin_topic_row_${topic.id}'),
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.canvasBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    if (topic.topicCode != null && topic.topicCode!.trim().isNotEmpty) ...[
                      PillBadge(
                        label: topic.topicCode!,
                        backgroundColor: AppColors.cardBg,
                        textColor: AppColors.brandRedDark,
                        borderColor: AppColors.brandRedBorder,
                      ),
                      const SizedBox(width: 6),
                    ],
                    Expanded(
                      child: Text(
                        topic.title,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              if (isDraft)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      key: Key('admin_topic_edit_${topic.id}'),
                      icon: const Icon(Icons.edit_outlined, size: 14, color: AppColors.textMuted),
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      tooltip: 'Edit Topic',
                      onPressed: () => _showEditTopicDialog(unit, topic),
                    ),
                    const SizedBox(width: 6),
                    IconButton(
                      key: Key('admin_topic_delete_${topic.id}'),
                      icon: const Icon(Icons.close, size: 14, color: AppColors.red),
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      tooltip: 'Delete Topic',
                      onPressed: () => _confirmDeleteTopic(unit, topic),
                    ),
                  ],
                ),
            ],
          ),
          if (topic.subtopics != null && topic.subtopics!.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              topic.subtopics!,
              style: const TextStyle(fontSize: 11, color: AppColors.textMuted, height: 1.3),
            ),
          ],
        ],
      ),
    );
  }
}
