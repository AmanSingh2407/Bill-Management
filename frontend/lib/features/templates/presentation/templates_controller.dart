import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../business/presentation/business_controller.dart';
import '../../invoices/domain/invoice_template_config.dart';
import '../data/template_repository.dart';

class TemplatesState {
  const TemplatesState({
    this.templates = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  final List<InvoiceTemplateConfig> templates;
  final bool isLoading;
  final String? errorMessage;

  InvoiceTemplateConfig? get defaultTemplate =>
      templates.where((t) => t.isDefault).firstOrNull ?? templates.firstOrNull;

  TemplatesState copyWith({
    List<InvoiceTemplateConfig>? templates,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return TemplatesState(
      templates: templates ?? this.templates,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class TemplatesController extends StateNotifier<TemplatesState> {
  TemplatesController(this._repo, this._ref) : super(const TemplatesState());

  final TemplateRepository _repo;
  final Ref _ref;

  String? get _bizId => _ref.read(businessControllerProvider).activeBusiness?.id;

  Future<void> load({bool syncRemote = true}) async {
    final bizId = _bizId;
    if (bizId == null) return;
    state = state.copyWith(isLoading: true, clearError: true);
    final local = await _repo.listLocalTemplates(bizId);
    state = state.copyWith(templates: local, isLoading: false);

    if (syncRemote) {
      final refreshed = await _repo.refreshFromServer(bizId);
      state = state.copyWith(templates: refreshed);
    }
  }

  Future<InvoiceTemplateConfig?> saveTemplate(
    InvoiceTemplateConfig config, {
    bool makeDefault = false,
  }) async {
    final bizId = _bizId;
    if (bizId == null) return null;
    final saved = await _repo.saveTemplate(
      businessId: bizId,
      config: config,
      makeDefault: makeDefault,
    );
    await load(syncRemote: false);
    return saved;
  }

  Future<InvoiceTemplateConfig?> duplicate(InvoiceTemplateConfig source, {String? name}) async {
    final bizId = _bizId;
    if (bizId == null) return null;
    final dup = await _repo.duplicateTemplate(businessId: bizId, source: source, newName: name);
    await load(syncRemote: false);
    return dup;
  }

  Future<void> setDefault(String templateId) async {
    final bizId = _bizId;
    if (bizId == null) return;
    await _repo.setDefaultTemplate(bizId, templateId);
    await load(syncRemote: false);
  }

  Future<void> delete(String templateId) async {
    final bizId = _bizId;
    if (bizId == null) return;
    await _repo.deleteTemplate(bizId, templateId);
    await load(syncRemote: false);
  }

  Future<({String localPath, String? remoteUrl})?> uploadAsset({
    String? templateId,
    required String assetType,
    required File file,
  }) async {
    final bizId = _bizId;
    if (bizId == null) return null;
    return _repo.saveAndUploadAsset(
      businessId: bizId,
      templateId: templateId,
      assetType: assetType,
      sourceFile: file,
    );
  }
}

final templatesControllerProvider =
    StateNotifierProvider<TemplatesController, TemplatesState>((ref) {
  ref.watch(businessControllerProvider.select((b) => b.activeBusiness?.id));
  return TemplatesController(ref.watch(templateRepositoryProvider), ref);
});
