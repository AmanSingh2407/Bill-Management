import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/money_utils.dart';
import '../../business/presentation/business_controller.dart';
import '../data/customer_repository.dart';
import '../domain/customer_models.dart';
import 'customers_controller.dart';

class CustomerFormScreen extends ConsumerStatefulWidget {
  const CustomerFormScreen({super.key, this.existing});

  final CustomerModel? existing;

  @override
  ConsumerState<CustomerFormScreen> createState() => _CustomerFormScreenState();
}

class _CustomerFormScreenState extends ConsumerState<CustomerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _companyCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _gstinCtrl;
  late final TextEditingController _notesCtrl;
  late final TextEditingController _billLine1Ctrl;
  late final TextEditingController _billCityCtrl;
  late final TextEditingController _billStateCtrl;
  late final TextEditingController _billPinCtrl;
  late String _customerType;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _customerType = e?.customerType ?? 'INDIVIDUAL';
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _companyCtrl = TextEditingController(text: e?.companyName ?? '');
    _phoneCtrl = TextEditingController(text: e?.phone ?? '');
    _emailCtrl = TextEditingController(text: e?.email ?? '');
    _gstinCtrl = TextEditingController(text: e?.gstin ?? '');
    _notesCtrl = TextEditingController(text: e?.notes ?? '');
    _billLine1Ctrl = TextEditingController(text: e?.billingAddress?.line1 ?? '');
    _billCityCtrl = TextEditingController(text: e?.billingAddress?.city ?? e?.city ?? '');
    _billStateCtrl =
        TextEditingController(text: e?.billingAddress?.stateName ?? e?.stateName ?? '');
    _billPinCtrl = TextEditingController(text: e?.billingAddress?.pincode ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _companyCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _gstinCtrl.dispose();
    _notesCtrl.dispose();
    _billLine1Ctrl.dispose();
    _billCityCtrl.dispose();
    _billStateCtrl.dispose();
    _billPinCtrl.dispose();
    super.dispose();
  }

  Future<void> _save({bool allowDuplicate = false}) async {
    if (!_formKey.currentState!.validate()) return;
    final bizId = ref.read(businessControllerProvider).activeBusiness?.id;
    if (bizId == null) return;

    setState(() => _saving = true);
    try {
      CustomerAddressModel? billing;
      if (_billLine1Ctrl.text.trim().isNotEmpty || _billCityCtrl.text.trim().isNotEmpty) {
        billing = CustomerAddressModel(
          line1: _billLine1Ctrl.text.trim().isEmpty
              ? _billCityCtrl.text.trim()
              : _billLine1Ctrl.text.trim(),
          city: _billCityCtrl.text.trim().isEmpty ? null : _billCityCtrl.text.trim(),
          stateName: _billStateCtrl.text.trim().isEmpty ? null : _billStateCtrl.text.trim(),
          pincode: _billPinCtrl.text.trim().isEmpty ? null : _billPinCtrl.text.trim(),
        );
      }

      final saved = await ref.read(customerRepositoryProvider).saveCustomer(
            businessId: bizId,
            existingId: widget.existing?.id,
            baseVersion: widget.existing?.version,
            name: _nameCtrl.text.trim(),
            customerType: _customerType,
            companyName: _companyCtrl.text.trim().isEmpty ? null : _companyCtrl.text.trim(),
            phone: _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
            email: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
            gstin: _gstinCtrl.text.trim().isEmpty ? null : _gstinCtrl.text.trim().toUpperCase(),
            notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
            billingAddress: billing,
            allowDuplicate: allowDuplicate,
          );

      await ref.read(customersControllerProvider.notifier).load(syncRemote: false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Saved customer "${saved.name}"')),
        );
        context.pop(saved);
      }
    } on AppException catch (e) {
      if (e.code == 'DUPLICATE_CUSTOMER' && mounted) {
        final confirm = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Possible Duplicate Customer'),
            content: Text('${e.message}\n\nDo you still want to save this customer?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
              ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save Anyway')),
            ],
          ),
        );
        if (confirm == true) {
          setState(() => _saving = false);
          return _save(allowDuplicate: true);
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(title: Text(isEdit ? 'Edit Customer' : 'Add Customer')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Basic Profile',
                        style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'INDIVIDUAL', label: Text('Individual')),
                        ButtonSegment(value: 'BUSINESS', label: Text('Business')),
                      ],
                      selected: {_customerType},
                      onSelectionChanged: (s) => setState(() => _customerType = s.first),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(labelText: 'Customer Name *'),
                      validator: (v) =>
                          (v == null || v.trim().length < 2) ? 'Enter customer name' : null,
                    ),
                    if (_customerType == 'BUSINESS') ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _companyCtrl,
                        decoration: const InputDecoration(labelText: 'Company / Legal Name'),
                      ),
                    ],
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Mobile Number',
                        hintText: '+919876543210',
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return null;
                        if (!RegExp(r'^\+?[0-9]{8,15}$').hasMatch(v.trim())) {
                          return 'Enter valid 8–15 digit mobile number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'Email Address'),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return null;
                        if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())) {
                          return 'Enter valid email address';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _gstinCtrl,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        labelText: 'GSTIN (Optional)',
                        hintText: '27AAPFU0939F1ZV',
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return null;
                        if (!MoneyUtils.isValidGstin(v)) return 'Invalid 15-digit GSTIN';
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Billing Address',
                        style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _billLine1Ctrl,
                      decoration: const InputDecoration(labelText: 'Street / Address Line'),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _billCityCtrl,
                            decoration: const InputDecoration(labelText: 'City'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _billPinCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'PIN Code'),
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) return null;
                              if (!RegExp(r'^[A-Za-z0-9 -]{4,12}$').hasMatch(v.trim())) {
                                return 'Invalid PIN';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _billStateCtrl,
                      decoration: const InputDecoration(labelText: 'State'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _notesCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(labelText: 'Notes'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saving ? null : () => _save(),
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : Text(isEdit ? 'Update Customer' : 'Save Customer'),
            ),
          ],
        ),
      ),
    );
  }
}
