import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/amount_in_words.dart';
import '../../../core/utils/money_utils.dart';
import '../../business/presentation/business_controller.dart';
import '../../invoices/data/invoice_repository.dart';
import '../../invoices/domain/invoice_models.dart';
import '../../invoices/domain/invoice_template_config.dart';
import '../../invoices/presentation/invoice_pdf_viewer_screen.dart';
import '../data/template_repository.dart';
import '../domain/template_presets.dart';
import 'templates_controller.dart';

class TemplateEditorScreen extends ConsumerStatefulWidget {
  const TemplateEditorScreen({super.key, required this.initialTemplate});

  final InvoiceTemplateConfig initialTemplate;

  @override
  ConsumerState<TemplateEditorScreen> createState() => _TemplateEditorScreenState();
}

class _TemplateEditorScreenState extends ConsumerState<TemplateEditorScreen> {
  late InvoiceTemplateConfig _config;
  final List<InvoiceTemplateConfig> _undoStack = [];
  final List<InvoiceTemplateConfig> _redoStack = [];
  String _selectedElementId = 'el-header';
  double _zoom = 1.0;
  bool _showGuides = true;
  bool _saving = false;
  bool _useRealInvoice = false;
  InvoiceDraftModel? _realInvoice;
  int _mobileTab = 1; // 0 = Elements, 1 = Canvas, 2 = Properties

  @override
  void initState() {
    super.initState();
    _config = widget.initialTemplate;
    final elems = _config.resolvedElements;
    if (elems.isNotEmpty) {
      _selectedElementId = elems.first.id;
    }
    Future.microtask(_loadLatestRealInvoice);
  }

  Future<void> _loadLatestRealInvoice() async {
    final bizId = ref.read(businessControllerProvider).activeBusiness?.id;
    if (bizId == null) return;
    final list = await ref.read(invoiceRepositoryProvider).listLocalInvoices(bizId);
    if (mounted && list.isNotEmpty) {
      setState(() => _realInvoice = list.first);
    }
  }

  void _mutate(InvoiceTemplateConfig next) {
    _undoStack.add(_config);
    if (_undoStack.length > 30) _undoStack.removeAt(0);
    _redoStack.clear();
    setState(() => _config = next);
  }

  void _undo() {
    if (_undoStack.isEmpty) return;
    _redoStack.add(_config);
    setState(() => _config = _undoStack.removeLast());
  }

  void _redo() {
    if (_redoStack.isEmpty) return;
    _undoStack.add(_config);
    setState(() => _config = _redoStack.removeLast());
  }

  Color _parseHex(String hex, {Color fallback = AppColors.primaryNavy}) {
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return fallback;
    }
  }

  Future<void> _save({bool saveAsNew = false, bool makeDefault = false}) async {
    String? customName = _config.name;
    if (saveAsNew) {
      final ctrl = TextEditingController(text: '${_config.name} Copy');
      customName = await showDialog<String?>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Save Template As'),
          content: TextField(controller: ctrl, decoration: const InputDecoration(labelText: 'Template Name *')),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, ctrl.text.trim()), child: const Text('Save')),
          ],
        ),
      );
      if (customName == null || customName.isEmpty) return;
    }

    setState(() => _saving = true);
    try {
      final toSave = saveAsNew
          ? _config.copyWith(id: '', name: customName, isDefault: makeDefault)
          : _config;
      final saved = await ref.read(templatesControllerProvider.notifier).saveTemplate(
            toSave,
            makeDefault: makeDefault,
          );
      if (saved != null && mounted) {
        setState(() => _config = saved);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Saved "${saved.name}" (v${saved.activeVersionNumber})')),
        );
      }
    } on AppException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _openLivePdf() {
    final biz = ref.read(businessControllerProvider).activeBusiness;
    final sample = (_useRealInvoice && _realInvoice != null)
        ? _realInvoice!
        : ref.read(templateRepositoryProvider).samplePreviewInvoice(biz);
    final previewInv = sample.copyWith(templateSnapshot: _config.toJson());
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => InvoicePdfViewerScreen(invoice: previewInv)),
    );
  }

  Future<void> _pickAsset(String assetType) async {
    final picker = ImagePicker();
    final xfile = await picker.pickImage(source: ImageSource.gallery, maxWidth: 1200);
    if (xfile == null || !mounted) return;

    try {
      final uploaded = await ref.read(templatesControllerProvider.notifier).uploadAsset(
            templateId: _config.id,
            assetType: assetType,
            file: File(xfile.path),
          );
      if (uploaded == null || !mounted) return;

      if (assetType == 'LOGO') {
        _mutate(_config.copyWith(
          logoLocalPath: uploaded.localPath,
          logoUrl: uploaded.remoteUrl,
          showLogo: true,
        ));
      } else if (assetType == 'SIGNATURE') {
        _mutate(_config.copyWith(
          signatureLocalPath: uploaded.localPath,
          signatureUrl: uploaded.remoteUrl,
          showSignature: true,
        ));
      } else if (assetType == 'STAMP') {
        _mutate(_config.copyWith(
          stampLocalPath: uploaded.localPath,
          stampUrl: uploaded.remoteUrl,
          showStamp: true,
        ));
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$assetType cached offline & synced')),
      );
    } on AppException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  void _addCustomElement(String type) {
    final list = _config.resolvedElements;
    final id = 'el-${const Uuid().v4().substring(0, 6)}';
    final block = TemplateElementBlock(
      id: id,
      type: type,
      label: type == 'divider' ? 'Horizontal Divider' : 'Custom Notice Block',
      order: list.length,
      align: 'CENTER',
      fontSize: 9,
      textColorHex: _config.primaryColorHex,
      borderWidth: type == 'divider' ? 1 : 0,
      customText: type == 'customText' ? 'Thank you! Subject to local jurisdiction.' : null,
    );
    _mutate(_config.copyWith(elements: [...list, block]));
    setState(() => _selectedElementId = id);
  }

  void _updateElement(TemplateElementBlock updated) {
    final list = _config.resolvedElements
        .map((e) => e.id == updated.id ? updated : e)
        .toList();
    _mutate(_config.copyWith(elements: list));
  }

  void _reorderElements(int oldIndex, int newIndex) {
    final list = _config.resolvedElements;
    if (newIndex > oldIndex) newIndex--;
    final moved = list.removeAt(oldIndex);
    list.insert(newIndex, moved);
    final reindexed = [
      for (var i = 0; i < list.length; i++) list[i].copyWith(order: i),
    ];
    _mutate(_config.copyWith(elements: reindexed));
  }

  void _removeElement(String id) {
    final list = _config.resolvedElements.where((e) => e.id != id).toList();
    final reindexed = [for (var i = 0; i < list.length; i++) list[i].copyWith(order: i)];
    _mutate(_config.copyWith(elements: reindexed));
    if (_selectedElementId == id && reindexed.isNotEmpty) {
      setState(() => _selectedElementId = reindexed.first.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedEl = _config.resolvedElements
            .where((e) => e.id == _selectedElementId)
            .firstOrNull ??
        _config.resolvedElements.first;

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        title: Text(_config.name, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: 'Undo',
            icon: const Icon(Icons.undo_rounded),
            onPressed: _undoStack.isEmpty ? null : _undo,
          ),
          IconButton(
            tooltip: 'Redo',
            icon: const Icon(Icons.redo_rounded),
            onPressed: _redoStack.isEmpty ? null : _redo,
          ),
          IconButton(
            tooltip: 'Live PDF Preview',
            icon: const Icon(Icons.picture_as_pdf_rounded),
            onPressed: _openLivePdf,
          ),
          IconButton(
            tooltip: 'Save Template',
            icon: _saving
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.save_rounded),
            onPressed: _saving ? null : () => _save(),
          ),
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'save_as') await _save(saveAsNew: true);
              if (v == 'default') await _save(makeDefault: true);
              if (v == 'reset') _mutate(TemplatePresets.all.first.copyWith(id: _config.id, name: _config.name));
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'default', child: Text('Save & Set Default')),
              PopupMenuItem(value: 'save_as', child: Text('Save As Copy...')),
              PopupMenuItem(value: 'reset', child: Text('Reset to Professional Blue')),
            ],
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 900;
          if (isWide) {
            return Row(
              children: [
                SizedBox(width: 270, child: _buildLeftPanel()),
                const VerticalDivider(width: 1),
                Expanded(child: _buildCenterCanvas()),
                const VerticalDivider(width: 1),
                SizedBox(width: 310, child: _buildRightPanel(selectedEl)),
              ],
            );
          }
          return Column(
            children: [
              Container(
                color: AppColors.surfaceWhite,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 0, icon: Icon(Icons.view_list_rounded, size: 17), label: Text('Elements')),
                    ButtonSegment(value: 1, icon: Icon(Icons.art_track_rounded, size: 17), label: Text('Canvas')),
                    ButtonSegment(value: 2, icon: Icon(Icons.tune_rounded, size: 17), label: Text('Properties')),
                  ],
                  selected: {_mobileTab},
                  onSelectionChanged: (v) => setState(() => _mobileTab = v.first),
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: _mobileTab == 0
                    ? _buildLeftPanel()
                    : (_mobileTab == 1 ? _buildCenterCanvas() : _buildRightPanel(selectedEl)),
              ),
            ],
          );
        },
      ),
    );
  }

  // LEFT PANEL: Draggable Sections, Add Elements, Product Columns
  Widget _buildLeftPanel() {
    final elements = _config.resolvedElements;
    final columns = _config.resolvedColumns;

    return Container(
      color: AppColors.surfaceWhite,
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          const Text('SECTIONS & ELEMENTS',
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: AppColors.textSecondary)),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(minimumSize: const Size(0, 36)),
                  onPressed: () => _addCustomElement('customText'),
                  icon: const Icon(Icons.text_fields_rounded, size: 16),
                  label: const Text('Custom Text', style: TextStyle(fontSize: 12)),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(minimumSize: const Size(0, 36)),
                  onPressed: () => _addCustomElement('divider'),
                  icon: const Icon(Icons.horizontal_rule_rounded, size: 16),
                  label: const Text('Divider', style: TextStyle(fontSize: 12)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: elements.length,
            onReorder: _reorderElements,
            itemBuilder: (_, idx) {
              final el = elements[idx];
              final isSelected = el.id == _selectedElementId;
              final isOptional = el.type == 'customText' || el.type == 'divider' || el.type == 'notesTerms';
              return Container(
                key: ValueKey(el.id),
                margin: const EdgeInsets.only(bottom: 6),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primaryNavy.withValues(alpha: 0.08) : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: isSelected ? AppColors.primaryNavy : AppColors.borderSlate),
                ),
                child: ListTile(
                  dense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                  leading: const Icon(Icons.drag_indicator_rounded, size: 18, color: AppColors.textSecondary),
                  title: Text(el.label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Switch.adaptive(
                        value: el.visible,
                        onChanged: (v) => _updateElement(el.copyWith(visible: v)),
                      ),
                      if (isOptional)
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(Icons.close_rounded, size: 16),
                          onPressed: () => _removeElement(el.id),
                        ),
                    ],
                  ),
                  onTap: () => setState(() {
                    _selectedElementId = el.id;
                    if (_mobileTab == 0) _mobileTab = 2;
                  }),
                ),
              );
            },
          ),
          const Divider(height: 22),
          const Text('PRODUCT TABLE COLUMNS',
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: AppColors.textSecondary)),
          const SizedBox(height: 6),
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: columns.length,
            onReorder: (oldI, newI) {
              if (newI > oldI) newI--;
              final list = [...columns];
              final item = list.removeAt(oldI);
              list.insert(newI, item);
              _mutate(_config.copyWith(
                productColumns: [for (var i = 0; i < list.length; i++) list[i].copyWith(order: i)],
              ));
            },
            itemBuilder: (_, idx) {
              final col = columns[idx];
              final isMandatory = col.key == 'name' || col.key == 'qty' || col.key == 'rate' || col.key == 'total';
              return CheckboxListTile(
                key: ValueKey('col-${col.key}'),
                dense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                secondary: const Icon(Icons.drag_handle_rounded, size: 16),
                title: Text('${col.label}${isMandatory ? ' *' : ''}', style: const TextStyle(fontSize: 12.5)),
                subtitle: Text('Width ${col.widthWeight.toStringAsFixed(1)} • ${col.align}',
                    style: const TextStyle(fontSize: 10.5)),
                value: isMandatory ? true : col.visible,
                onChanged: isMandatory
                    ? null
                    : (v) {
                        final updated = columns
                            .map((c) => c.key == col.key ? c.copyWith(visible: v ?? false) : c)
                            .toList();
                        _mutate(_config.copyWith(productColumns: updated));
                      },
              );
            },
          ),
        ],
      ),
    );
  }

  // CENTER PANEL: Interactive Drag-and-Drop Live Canvas
  Widget _buildCenterCanvas() {
    final biz = ref.read(businessControllerProvider).activeBusiness;
    final sampleInv = (_useRealInvoice && _realInvoice != null)
        ? _realInvoice!
        : ref.read(templateRepositoryProvider).samplePreviewInvoice(biz);
    final primary = _parseHex(_config.primaryColorHex);
    final accent = _parseHex(_config.accentColorHex, fallback: AppColors.secondaryBlue);
    final pageBg = _parseHex(_config.backgroundColorHex, fallback: Colors.white);

    final isThermal = _config.pageSize.startsWith('THERMAL');
    final canvasWidth = isThermal
        ? (_config.pageSize == 'THERMAL_58MM' ? 270.0 : 320.0)
        : (_config.orientation == 'LANDSCAPE' ? 680.0 : 480.0);

    final elements = _config.resolvedElements;

    return Column(
      children: [
        Container(
          color: const Color(0xFFF1F5F9),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Zoom Out',
                  icon: const Icon(Icons.zoom_out_rounded, size: 19),
                  onPressed: () => setState(() => _zoom = (_zoom - 0.1).clamp(0.6, 1.4)),
                ),
                Text('${(_zoom * 100).round()}%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                IconButton(
                  tooltip: 'Zoom In',
                  icon: const Icon(Icons.zoom_in_rounded, size: 19),
                  onPressed: () => setState(() => _zoom = (_zoom + 0.1).clamp(0.6, 1.4)),
                ),
                const SizedBox(width: 6),
                FilterChip(
                  label: const Text('Guides', style: TextStyle(fontSize: 11.5)),
                  selected: _showGuides,
                  onSelected: (v) => setState(() => _showGuides = v),
                ),
                const SizedBox(width: 6),
                if (_realInvoice != null)
                  FilterChip(
                    label: Text(_useRealInvoice ? 'Real Invoice' : 'Sample Data',
                        style: const TextStyle(fontSize: 11.5)),
                    selected: _useRealInvoice,
                    onSelected: (v) => setState(() => _useRealInvoice = v),
                  ),
                const SizedBox(width: 6),
                Chip(
                  label: Text('${_config.pageSize} • ${_config.orientation}',
                      style: const TextStyle(fontSize: 11)),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: InteractiveViewer(
            minScale: 0.5,
            maxScale: 2.0,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: Transform.scale(
                  scale: _zoom,
                  alignment: Alignment.topCenter,
                  child: Container(
                    width: canvasWidth,
                    padding: EdgeInsets.fromLTRB(
                      _config.marginLeftMm * 1.4,
                      _config.marginTopMm * 1.4,
                      _config.marginRightMm * 1.4,
                      _config.marginBottomMm * 1.4,
                    ),
                    decoration: BoxDecoration(
                      color: pageBg,
                      borderRadius: BorderRadius.circular(4),
                      border: _config.pageBorderWidth > 0
                          ? Border.all(color: primary, width: _config.pageBorderWidth)
                          : Border.all(color: AppColors.borderSlate),
                      boxShadow: const [
                        BoxShadow(color: Color(0x1A000000), blurRadius: 16, offset: Offset(0, 6)),
                      ],
                    ),
                    child: Stack(
                      children: [
                        if (_showGuides)
                          Positioned.fill(
                            child: IgnorePointer(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(width: 0.6, color: accent.withValues(alpha: 0.18)),
                                  Container(width: 0.6, color: accent.withValues(alpha: 0.18)),
                                  Container(width: 0.6, color: accent.withValues(alpha: 0.18)),
                                ],
                              ),
                            ),
                          ),
                        ReorderableListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: elements.length,
                          onReorder: _reorderElements,
                          itemBuilder: (_, idx) {
                            final el = elements[idx];
                            if (!el.visible) {
                              return SizedBox.shrink(key: ValueKey('canvas-${el.id}'));
                            }
                            final isSelected = el.id == _selectedElementId;
                            return GestureDetector(
                              key: ValueKey('canvas-${el.id}'),
                              onTap: () => setState(() => _selectedElementId = el.id),
                              child: Container(
                                margin: EdgeInsets.only(bottom: el.marginBottomPx),
                                padding: EdgeInsets.all(isSelected ? 4 : 0),
                                decoration: isSelected
                                    ? BoxDecoration(
                                        border: Border.all(color: accent, width: 1.5),
                                        borderRadius: BorderRadius.circular(4),
                                      )
                                    : null,
                                child: _renderCanvasSection(el, sampleInv, primary, accent),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _renderCanvasSection(
    TemplateElementBlock el,
    InvoiceDraftModel inv,
    Color primary,
    Color accent,
  ) {
    final bizSnap = inv.businessSnapshot ?? {};
    final custSnap = inv.customerSnapshot ?? {};

    switch (el.type) {
      case 'header':
        return Container(
          padding: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: primary, width: 1.5))),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_config.showLogo)
                Container(
                  width: 38,
                  height: 38,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: _config.logoLocalPath != null && File(_config.logoLocalPath!).existsSync()
                      ? Image.file(File(_config.logoLocalPath!), fit: BoxFit.contain)
                      : Icon(Icons.storefront_rounded, color: primary, size: 22),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (bizSnap['name'] as String?) ?? 'Business Name',
                      style: TextStyle(
                        fontSize: _config.baseFontSize * _config.headingScale,
                        fontWeight: FontWeight.w800,
                        color: primary,
                      ),
                    ),
                    if (_config.tagline != null && _config.tagline!.isNotEmpty)
                      Text(_config.tagline!, style: TextStyle(fontSize: _config.baseFontSize, color: accent)),
                    if (_config.showGstin && bizSnap['gstin'] != null)
                      Text('GSTIN: ${bizSnap['gstin']}', style: TextStyle(fontSize: _config.baseFontSize)),
                    if (_config.showBusinessAddress && bizSnap['city'] != null)
                      Text('${bizSnap['city']}', style: TextStyle(fontSize: _config.baseFontSize - 0.5, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    inv.invoiceType.replaceAll('_', ' '),
                    style: TextStyle(fontSize: _config.baseFontSize + 1.5, fontWeight: FontWeight.w800, color: primary),
                  ),
                  Text(inv.displayNumber, style: TextStyle(fontSize: _config.baseFontSize + 0.5, fontWeight: FontWeight.w700)),
                ],
              ),
            ],
          ),
        );

      case 'customerInfo':
      case 'shippingInfo':
      case 'invoiceMeta':
        return Container(
          padding: EdgeInsets.all(el.paddingPx),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('BILL TO', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800)),
                    Text((custSnap['name'] as String?) ?? 'Customer',
                        style: TextStyle(fontSize: _config.baseFontSize + 1, fontWeight: FontWeight.w700)),
                    if (_config.showGstin && custSnap['gstin'] != null)
                      Text('GSTIN: ${custSnap['gstin']}', style: TextStyle(fontSize: _config.baseFontSize - 0.5)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Date: ${DateFormat('dd MMM yy').format(inv.issueDate)}',
                      style: TextStyle(fontSize: _config.baseFontSize - 0.5)),
                  Text('State: ${inv.placeOfSupplyState ?? '-'}',
                      style: TextStyle(fontSize: _config.baseFontSize - 0.5)),
                ],
              ),
            ],
          ),
        );

      case 'productTable':
        final visibleCols = _config.resolvedColumns.where((c) => c.visible).take(6).toList();
        return Column(
          children: [
            Container(
              color: primary,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
              child: Row(
                children: visibleCols
                    .map((c) => Expanded(
                          flex: (c.widthWeight * 10).round().clamp(5, 40),
                          child: Text(
                            c.label,
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: _config.baseFontSize - 0.5,
                                fontWeight: FontWeight.w700),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ))
                    .toList(),
              ),
            ),
            for (var i = 0; i < inv.items.length; i++)
              Container(
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: _config.tableRowPaddingPx),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: AppColors.borderSlate, width: 0.6),
                  ),
                ),
                child: Row(
                  children: visibleCols
                      .map((c) => Expanded(
                            flex: (c.widthWeight * 10).round().clamp(5, 40),
                            child: Text(
                              _canvasCellValue(c.key, i, inv.items[i]),
                              style: TextStyle(fontSize: _config.baseFontSize - 0.5),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ))
                      .toList(),
                ),
              ),
          ],
        );

      case 'taxSummary':
        if (!_config.showTaxBreakdown) return const SizedBox.shrink();
        return Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(border: Border.all(color: AppColors.borderSlate)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('GST Summary (${inv.isInterState ? 'IGST' : 'CGST + SGST'})',
                  style: TextStyle(fontSize: _config.baseFontSize - 0.5, fontWeight: FontWeight.w700, color: primary)),
              Text(MoneyUtils.formatPaise(inv.totalTaxPaise),
                  style: TextStyle(fontSize: _config.baseFontSize - 0.5, fontWeight: FontWeight.w700)),
            ],
          ),
        );

      case 'totals':
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_config.showAmountInWords)
                    Text(AmountInWords.convertInr(inv.grandTotalPaise),
                        style: TextStyle(fontSize: _config.baseFontSize - 0.5, fontStyle: FontStyle.italic)),
                  if (_config.showBankDetails && bizSnap['bankName'] != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text('${bizSnap['bankName']} • ${bizSnap['upiId'] ?? ''}',
                          style: TextStyle(fontSize: _config.baseFontSize - 1, color: AppColors.textSecondary)),
                    ),
                ],
              ),
            ),
            if (_config.showUpiQr)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Icon(Icons.qr_code_2_rounded, size: 36, color: accent),
              ),
            Expanded(
              flex: 2,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(border: Border.all(color: AppColors.borderSlate)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Total: ${MoneyUtils.formatPaise(inv.grandTotalPaise)}',
                        style: TextStyle(
                            fontSize: _config.baseFontSize + 1, fontWeight: FontWeight.w800, color: primary)),
                  ],
                ),
              ),
            ),
          ],
        );

      case 'signature':
        if (!_config.showSignature && !_config.showStamp) return const SizedBox.shrink();
        return Align(
          alignment: Alignment.centerRight,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(width: 90, height: 1, color: Colors.black54),
              const SizedBox(height: 2),
              Text('Authorized Signatory',
                  style: TextStyle(fontSize: _config.baseFontSize - 1, fontWeight: FontWeight.w700)),
            ],
          ),
        );

      case 'divider':
        return Divider(color: _parseHex(el.borderColorHex, fallback: AppColors.borderSlate));

      case 'customText':
        return Text(
          el.customText ?? el.label,
          textAlign: el.align == 'CENTER'
              ? TextAlign.center
              : (el.align == 'RIGHT' ? TextAlign.right : TextAlign.left),
          style: TextStyle(
            fontSize: el.fontSize,
            fontWeight: el.fontWeight == 'BOLD' ? FontWeight.w700 : FontWeight.w400,
            color: _parseHex(el.textColorHex),
          ),
        );

      case 'footer':
        return Center(
          child: Text(_config.footerText,
              style: TextStyle(fontSize: _config.baseFontSize - 1, color: AppColors.textSecondary)),
        );

      default:
        return Text(el.label);
    }
  }

  String _canvasCellValue(String key, int idx, InvoiceItemDraft it) {
    switch (key) {
      case 'sr':
        return '${idx + 1}';
      case 'name':
        return it.itemName;
      case 'hsn':
        return it.hsnSac ?? '-';
      case 'qty':
        return it.quantity.toStringAsFixed(0);
      case 'unit':
        return it.unitCode ?? 'PCS';
      case 'rate':
        return MoneyUtils.formatPaise(it.unitPricePaise);
      case 'disc':
        return MoneyUtils.formatPaise(it.discountPaise);
      case 'gst':
        return '${(it.gstRateBps / 100).toStringAsFixed(0)}%';
      case 'total':
        return MoneyUtils.formatPaise(it.lineTotalPaise);
      default:
        return '-';
    }
  }

  // RIGHT PANEL: Element & Branding / Page Layout Inspector
  Widget _buildRightPanel(TemplateElementBlock selectedEl) {
    return Container(
      color: AppColors.surfaceWhite,
      child: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Text('SELECTED: ${selectedEl.label.toUpperCase()}',
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.primaryNavy)),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final a in const ['LEFT', 'CENTER', 'RIGHT'])
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(a, style: const TextStyle(fontSize: 11)),
                    selected: selectedEl.align == a,
                    onSelected: (_) => _updateElement(selectedEl.copyWith(align: a)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Font Size: ${selectedEl.fontSize.toStringAsFixed(0)}pt',
                        style: const TextStyle(fontSize: 11.5)),
                    Slider(
                      min: 7,
                      max: 20,
                      value: selectedEl.fontSize.clamp(7, 20),
                      onChanged: (v) => _updateElement(selectedEl.copyWith(fontSize: v)),
                    ),
                  ],
                ),
              ),
              FilterChip(
                label: const Text('Bold', style: TextStyle(fontSize: 11.5)),
                selected: selectedEl.fontWeight == 'BOLD',
                onSelected: (v) => _updateElement(selectedEl.copyWith(fontWeight: v ? 'BOLD' : 'NORMAL')),
              ),
            ],
          ),
          if (selectedEl.type == 'customText')
            TextFormField(
              key: ValueKey('ct-${selectedEl.id}'),
              initialValue: selectedEl.customText ?? '',
              decoration: const InputDecoration(labelText: 'Custom Block Text'),
              onChanged: (v) => _updateElement(selectedEl.copyWith(customText: v)),
            ),
          const Divider(height: 22),
          const Text('BRANDING & COLORS',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final hex in const [
                '#0B2545',
                '#1E293B',
                '#0F766E',
                '#1D4ED8',
                '#312E81',
                '#991B1B',
                '#111827',
              ])
                GestureDetector(
                  onTap: () => _mutate(_config.copyWith(primaryColorHex: hex)),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: _parseHex(hex),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _config.primaryColorHex == hex ? Colors.amber : Colors.white,
                        width: 2.5,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: _config.fontFamily,
            decoration: const InputDecoration(labelText: 'Font Family'),
            items: const [
              DropdownMenuItem(value: 'NotoSans', child: Text('NotoSans (Unicode ₹)')),
              DropdownMenuItem(value: 'Helvetica', child: Text('Helvetica Clean')),
              DropdownMenuItem(value: 'Times', child: Text('Times Classic Serif')),
              DropdownMenuItem(value: 'Courier', child: Text('Courier Receipt Mono')),
            ],
            onChanged: (v) => _mutate(_config.copyWith(fontFamily: v ?? 'NotoSans')),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 36)),
                onPressed: () => _pickAsset('LOGO'),
                icon: const Icon(Icons.image_outlined, size: 16),
                label: const Text('Logo', style: TextStyle(fontSize: 12)),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 36)),
                onPressed: () => _pickAsset('SIGNATURE'),
                icon: const Icon(Icons.draw_outlined, size: 16),
                label: const Text('Signature', style: TextStyle(fontSize: 12)),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 36)),
                onPressed: () => _pickAsset('STAMP'),
                icon: const Icon(Icons.approval_outlined, size: 16),
                label: const Text('Stamp', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          const Divider(height: 22),
          const Text('PAGE LAYOUT & VISIBILITY',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: _config.pageSize,
            decoration: const InputDecoration(labelText: 'Page Size'),
            items: const [
              DropdownMenuItem(value: 'A4', child: Text('A4 Standard')),
              DropdownMenuItem(value: 'A5', child: Text('A5 Compact')),
              DropdownMenuItem(value: 'THERMAL_80MM', child: Text('80mm Thermal POS')),
              DropdownMenuItem(value: 'THERMAL_58MM', child: Text('58mm Thermal POS')),
              DropdownMenuItem(value: 'CUSTOM', child: Text('Custom Dimensions')),
            ],
            onChanged: (v) => _mutate(_config.copyWith(pageSize: v ?? 'A4')),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: _config.tableBorderStyle,
            decoration: const InputDecoration(labelText: 'Table Style'),
            items: const [
              DropdownMenuItem(value: 'GRID', child: Text('Full Grid Borders')),
              DropdownMenuItem(value: 'HORIZONTAL', child: Text('Horizontal Rules')),
              DropdownMenuItem(value: 'MINIMAL', child: Text('Minimalist')),
            ],
            onChanged: (v) => _mutate(_config.copyWith(tableBorderStyle: v ?? 'GRID')),
          ),
          SwitchListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: const Text('Landscape Orientation', style: TextStyle(fontSize: 12.5)),
            value: _config.orientation == 'LANDSCAPE',
            onChanged: (v) => _mutate(_config.copyWith(orientation: v ? 'LANDSCAPE' : 'PORTRAIT')),
          ),
          SwitchListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: const Text('Show GST Breakdown Table', style: TextStyle(fontSize: 12.5)),
            value: _config.showTaxBreakdown,
            onChanged: (v) => _mutate(_config.copyWith(showTaxBreakdown: v)),
          ),
          SwitchListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: const Text('Show Bank & UPI QR', style: TextStyle(fontSize: 12.5)),
            value: _config.showUpiQr,
            onChanged: (v) => _mutate(_config.copyWith(showUpiQr: v, showBankDetails: v)),
          ),
          SwitchListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: const Text('Show Amount in Words', style: TextStyle(fontSize: 12.5)),
            value: _config.showAmountInWords,
            onChanged: (v) => _mutate(_config.copyWith(showAmountInWords: v)),
          ),
          const SizedBox(height: 8),
          TextFormField(
            initialValue: _config.tagline ?? '',
            decoration: const InputDecoration(labelText: 'Business Tagline'),
            onChanged: (v) => _mutate(_config.copyWith(tagline: v)),
          ),
          const SizedBox(height: 8),
          TextFormField(
            initialValue: _config.footerText,
            decoration: const InputDecoration(labelText: 'Footer Message'),
            onChanged: (v) => _mutate(_config.copyWith(footerText: v)),
          ),
        ],
      ),
    );
  }
}
