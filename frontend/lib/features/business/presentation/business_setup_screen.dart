import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/money_utils.dart';
import 'business_controller.dart';

class BusinessSetupScreen extends ConsumerStatefulWidget {
  const BusinessSetupScreen({super.key});

  @override
  ConsumerState<BusinessSetupScreen> createState() => _BusinessSetupScreenState();
}

class _BusinessSetupScreenState extends ConsumerState<BusinessSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _gstinCtrl = TextEditingController();
  final _prefixCtrl = TextEditingController(text: 'INV');
  final _cityCtrl = TextEditingController();
  final _upiCtrl = TextEditingController();
  String _category = 'RETAIL';
  bool _isGstEnabled = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _gstinCtrl.dispose();
    _prefixCtrl.dispose();
    _cityCtrl.dispose();
    _upiCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref.read(businessControllerProvider.notifier).createBusiness(
          name: _nameCtrl.text.trim(),
          category: _category,
          isGstEnabled: _isGstEnabled,
          gstin: _isGstEnabled ? _gstinCtrl.text.trim().toUpperCase() : null,
          invoicePrefix: _prefixCtrl.text.trim().toUpperCase(),
          city: _cityCtrl.text.trim(),
          upiId: _upiCtrl.text.trim(),
        );
    if (ok && mounted) {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final biz = ref.watch(businessControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(title: const Text('Business Workspace Setup')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Business Profile & Tax Configuration',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Each business maintains isolated customers, products, invoices, and reports.',
                          style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 18),
                        if (biz.errorMessage != null) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.dangerRed.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(biz.errorMessage!,
                                style: const TextStyle(color: AppColors.dangerRed, fontSize: 12.5)),
                          ),
                          const SizedBox(height: 14),
                        ],
                        TextFormField(
                          controller: _nameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Business / Trade Name *',
                            prefixIcon: Icon(Icons.storefront_outlined),
                          ),
                          validator: (v) =>
                              (v == null || v.trim().length < 2) ? 'Enter business name' : null,
                        ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<String>(
                          isExpanded: true,
                          initialValue: _category,
                          decoration: const InputDecoration(
                            labelText: 'Business Category',
                            prefixIcon: Icon(Icons.category_outlined),
                          ),
                          items: AppConstants.businessCategories
                              .map((c) => DropdownMenuItem(
                                    value: c,
                                    child: Text(
                                      AppConstants.categoryLabels[c] ?? c,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ))
                              .toList(),
                          onChanged: (v) => setState(() => _category = v ?? 'RETAIL'),
                        ),
                        const SizedBox(height: 12),
                        Material(
                          color: const Color(0xFFF8FAFC),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: const BorderSide(color: AppColors.borderSlate),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: SwitchListTile(
                            value: _isGstEnabled,
                            onChanged: (v) => setState(() => _isGstEnabled = v),
                            title: const Text('GST Registered Business',
                                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                            subtitle: const Text('Enable CGST/SGST/IGST & HSN/SAC billing',
                                style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                          ),
                        ),
                        if (_isGstEnabled) ...[
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _gstinCtrl,
                            textCapitalization: TextCapitalization.characters,
                            decoration: const InputDecoration(
                              labelText: '15-Digit GSTIN *',
                              hintText: '27AAPFU0939F1ZV',
                              prefixIcon: Icon(Icons.verified_outlined),
                            ),
                            validator: (v) {
                              if (!_isGstEnabled) return null;
                              if (v == null || !MoneyUtils.isValidGstin(v)) {
                                return 'Enter a valid 15-character GSTIN';
                              }
                              return null;
                            },
                          ),
                        ],
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _prefixCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Invoice Prefix',
                                ),
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty) ? 'Required' : null,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _cityCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'City',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _upiCtrl,
                          decoration: const InputDecoration(
                            labelText: 'UPI ID (for invoice payment QR)',
                            hintText: 'business@upi',
                            prefixIcon: Icon(Icons.qr_code_2),
                          ),
                        ),
                        const SizedBox(height: 22),
                        ElevatedButton(
                          onPressed: biz.isLoading ? null : _submit,
                          child: biz.isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white),
                                )
                              : const Text('Save & Open Workspace'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
