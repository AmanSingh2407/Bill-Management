import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../business/presentation/business_controller.dart';
import '../../invoices/domain/invoice_template_config.dart';
import '../../invoices/presentation/invoice_pdf_viewer_screen.dart';
import '../data/template_repository.dart';
import '../domain/template_presets.dart';
import 'template_editor_screen.dart';
import 'templates_controller.dart';

class TemplatesGalleryScreen extends ConsumerStatefulWidget {
  const TemplatesGalleryScreen({super.key, this.selectionMode = false});

  final bool selectionMode;

  @override
  ConsumerState<TemplatesGalleryScreen> createState() => _TemplatesGalleryScreenState();
}

class _TemplatesGalleryScreenState extends ConsumerState<TemplatesGalleryScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(templatesControllerProvider.notifier).load());
  }

  Color _parseHex(String hex, {Color fallback = AppColors.primaryNavy}) {
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return fallback;
    }
  }

  Future<void> _applyPresetAsDefault(InvoiceTemplateConfig preset) async {
    try {
      final saved = await ref.read(templatesControllerProvider.notifier).saveTemplate(
            preset.copyWith(id: ''),
            makeDefault: true,
          );
      if (saved != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('"${saved.name}" applied as default template')),
        );
        if (widget.selectionMode) Navigator.pop(context, saved);
      }
    } on AppException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  Future<void> _renameTemplate(InvoiceTemplateConfig tpl) async {
    final ctrl = TextEditingController(text: tpl.name);
    final newName = await showDialog<String?>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rename Template'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(labelText: 'Template Name *'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (newName == null || newName.isEmpty || !mounted) return;
    await ref
        .read(templatesControllerProvider.notifier)
        .saveTemplate(tpl.copyWith(name: newName), makeDefault: tpl.isDefault);
  }

  Future<void> _deleteTemplate(InvoiceTemplateConfig tpl) async {
    if (tpl.id == null) return;
    try {
      await ref.read(templatesControllerProvider.notifier).delete(tpl.id!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Removed "${tpl.name}"')),
        );
      }
    } on AppException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  void _previewTemplate(InvoiceTemplateConfig tpl) {
    final biz = ref.read(businessControllerProvider).activeBusiness;
    final sample = ref.read(templateRepositoryProvider).samplePreviewInvoice(biz).copyWith(
          templateSnapshot: tpl.toJson(),
        );
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => InvoicePdfViewerScreen(invoice: sample)),
    );
  }

  Future<void> _openEditor(InvoiceTemplateConfig initial) async {
    final result = await Navigator.push<InvoiceTemplateConfig?>(
      context,
      MaterialPageRoute(builder: (_) => TemplateEditorScreen(initialTemplate: initial)),
    );
    if (result != null && mounted && widget.selectionMode) {
      Navigator.pop(context, result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(templatesControllerProvider);
    final biz = ref.watch(businessControllerProvider).activeBusiness;

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        title: Text(widget.selectionMode ? 'Select Invoice Template' : 'Invoice Templates & Designer'),
        actions: [
          IconButton(
            tooltip: 'Blank Custom Design',
            icon: const Icon(Icons.add_box_outlined),
            onPressed: () => _openEditor(TemplatePresets.all.first.copyWith(id: '', name: 'Custom Invoice Design')),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(templatesControllerProvider.notifier).load(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (biz != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primaryNavy.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primaryNavy.withValues(alpha: 0.15)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.business_center_rounded, color: AppColors.primaryNavy),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Designing isolated templates for ${biz.name}. Finalized invoices keep an immutable template snapshot.',
                        style: const TextStyle(fontSize: 12.5, color: AppColors.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            Text(
              'Your Business Templates (${state.templates.length})',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            if (state.isLoading && state.templates.isEmpty)
              const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))
            else if (state.templates.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'No custom templates saved yet. Pick any of the 10 professional designs below to customize and set as your default.',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                  ),
                ),
              )
            else
              ...state.templates.map((tpl) => Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          _TemplateThumbnail(
                            primary: _parseHex(tpl.primaryColorHex),
                            accent: _parseHex(tpl.accentColorHex, fallback: AppColors.secondaryBlue),
                            pageSize: tpl.pageSize,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(tpl.name,
                                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
                                    ),
                                    if (tpl.isDefault)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppColors.successGreen.withValues(alpha: 0.14),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: const Text('DEFAULT',
                                            style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w800,
                                                color: AppColors.successGreen)),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${tpl.pageSize} • ${tpl.orientation} • v${tpl.activeVersionNumber} • ${tpl.syncStatus}',
                                  style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    if (widget.selectionMode)
                                      ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                          minimumSize: const Size(0, 34),
                                          padding: const EdgeInsets.symmetric(horizontal: 10),
                                        ),
                                        onPressed: () => Navigator.pop(context, tpl),
                                        icon: const Icon(Icons.check_rounded, size: 15),
                                        label: const Text('Use', style: TextStyle(fontSize: 12)),
                                      ),
                                    OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(
                                        minimumSize: const Size(0, 34),
                                        padding: const EdgeInsets.symmetric(horizontal: 10),
                                      ),
                                      onPressed: () => _openEditor(tpl),
                                      icon: const Icon(Icons.design_services_outlined, size: 15),
                                      label: const Text('Customize', style: TextStyle(fontSize: 12)),
                                    ),
                                    OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(
                                        minimumSize: const Size(0, 34),
                                        padding: const EdgeInsets.symmetric(horizontal: 10),
                                      ),
                                      onPressed: () => _previewTemplate(tpl),
                                      icon: const Icon(Icons.picture_as_pdf_outlined, size: 15),
                                      label: const Text('PDF', style: TextStyle(fontSize: 12)),
                                    ),
                                    PopupMenuButton<String>(
                                      icon: const Icon(Icons.more_vert_rounded, size: 18),
                                      onSelected: (v) async {
                                        if (v == 'default' && tpl.id != null) {
                                          await ref.read(templatesControllerProvider.notifier).setDefault(tpl.id!);
                                        } else if (v == 'dup') {
                                          await ref.read(templatesControllerProvider.notifier).duplicate(tpl);
                                        } else if (v == 'rename') {
                                          await _renameTemplate(tpl);
                                        } else if (v == 'delete') {
                                          await _deleteTemplate(tpl);
                                        }
                                      },
                                      itemBuilder: (_) => const [
                                        PopupMenuItem(value: 'default', child: Text('Set as Default')),
                                        PopupMenuItem(value: 'dup', child: Text('Duplicate')),
                                        PopupMenuItem(value: 'rename', child: Text('Rename')),
                                        PopupMenuItem(value: 'delete', child: Text('Delete')),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  )),
            const SizedBox(height: 18),
            const Text(
              'Predefined Template Gallery (10 Designs)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (ctx, constraints) {
                final cols = constraints.maxWidth >= 700 ? 2 : 1;
                final presets = TemplatePresets.all;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: cols == 2 ? 2.1 : 1.95,
                  ),
                  itemCount: presets.length,
                  itemBuilder: (_, idx) {
                    final preset = presets[idx];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            _TemplateThumbnail(
                              primary: _parseHex(preset.primaryColorHex),
                              accent: _parseHex(preset.accentColorHex, fallback: AppColors.secondaryBlue),
                              pageSize: preset.pageSize,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(preset.name,
                                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                                  const SizedBox(height: 3),
                                  Text(
                                    preset.description ?? '',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${preset.pageSize} • ${preset.orientation} • ${preset.fontFamily}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primaryNavy,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton(
                                          style: OutlinedButton.styleFrom(
                                            minimumSize: const Size(0, 34),
                                            padding: const EdgeInsets.symmetric(horizontal: 8),
                                          ),
                                          onPressed: () => _openEditor(
                                            preset.copyWith(id: '', name: '${preset.name} Custom'),
                                          ),
                                          child: const Text('Customize', style: TextStyle(fontSize: 12)),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            minimumSize: const Size(0, 34),
                                            padding: const EdgeInsets.symmetric(horizontal: 8),
                                          ),
                                          onPressed: () => _applyPresetAsDefault(preset),
                                          child: const Text('Apply', style: TextStyle(fontSize: 12)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TemplateThumbnail extends StatelessWidget {
  const _TemplateThumbnail({
    required this.primary,
    required this.accent,
    required this.pageSize,
  });

  final Color primary;
  final Color accent;
  final String pageSize;

  @override
  Widget build(BuildContext context) {
    final isThermal = pageSize.startsWith('THERMAL');
    return Container(
      width: isThermal ? 52 : 68,
      height: 92,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.borderSlate),
        boxShadow: const [BoxShadow(color: Color(0x0D000000), blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(height: 12, color: primary),
          const SizedBox(height: 4),
          Container(height: 4, width: 32, color: accent.withValues(alpha: 0.7)),
          const SizedBox(height: 3),
          Container(height: 3, width: 42, color: const Color(0xFFE2E8F0)),
          const SizedBox(height: 6),
          Container(height: 6, color: primary.withValues(alpha: 0.85)),
          const SizedBox(height: 2),
          Container(height: 3, color: const Color(0xFFF1F5F9)),
          const SizedBox(height: 2),
          Container(height: 3, color: const Color(0xFFF1F5F9)),
          const Spacer(),
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(3),
              ),
              child: Text(
                isThermal ? 'POS' : pageSize,
                style: TextStyle(fontSize: 7.5, fontWeight: FontWeight.w800, color: primary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
