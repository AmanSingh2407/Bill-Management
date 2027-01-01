import 'dart:convert';
import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../../../core/entitlements/entitlement_service.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../business/presentation/business_controller.dart';
import '../../synchronization/presentation/sync_controller.dart';

class _CartLine {
  _CartLine({
    this.productId,
    required this.name,
    required this.unitPricePaise,
    this.gstRateBps = 0,
    this.qty = 1,
    this.hsnSac,
    this.unitCode = 'PCS',
  });

  final String? productId;
  final String name;
  final int unitPricePaise;
  final int gstRateBps;
  double qty;
  final String? hsnSac;
  final String unitCode;

  int get taxablePaise => (unitPricePaise * qty).round();
  int get taxPaise => ((taxablePaise * gstRateBps) / 10000).round();
  int get totalPaise => taxablePaise + taxPaise;

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'itemName': name,
        'hsnSac': hsnSac,
        'unitCode': unitCode,
        'quantity': qty,
        'unitPricePaise': unitPricePaise,
        'gstRateBps': gstRateBps,
      };
}

class PosScreen extends ConsumerStatefulWidget {
  const PosScreen({super.key});

  @override
  ConsumerState<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends ConsumerState<PosScreen> {
  static const _uuid = Uuid();
  String _search = '';
  String _categoryFilter = 'ALL';
  List<LocalProduct> _products = const [];
  List<LocalCategory> _categories = const [];
  List<LocalHeldCart> _heldCarts = const [];
  LocalPosShift? _activeShift;
  final List<_CartLine> _cart = [];
  int _discountPaise = 0;
  bool _checkingOut = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(_loadPosData);
  }

  Future<void> _loadPosData() async {
    final biz = ref.read(businessControllerProvider).activeBusiness;
    if (biz == null) return;
    final db = ref.read(appDatabaseProvider);
    final prods = await (db.select(db.localProducts)
          ..where((t) => t.businessId.equals(biz.id) & t.deletedAt.isNull() & t.isActive.equals(true))
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
    final cats = await (db.select(db.localCategories)
          ..where((t) => t.businessId.equals(biz.id) & t.deletedAt.isNull()))
        .get();
    final held = await (db.select(db.localHeldCarts)
          ..where((t) => t.businessId.equals(biz.id))
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .get();
    final openShift = await (db.select(db.localPosShifts)
          ..where((t) => t.businessId.equals(biz.id) & t.status.equals('OPEN'))
          ..orderBy([(t) => OrderingTerm.desc(t.openedAt)])
          ..limit(1))
        .getSingleOrNull();

    if (mounted) {
      setState(() {
        _products = prods;
        _categories = cats;
        _heldCarts = held;
        _activeShift = openShift;
      });
    }
  }

  void _addProduct(LocalProduct p) {
    final existingIdx = _cart.indexWhere((c) => c.productId == p.id);
    setState(() {
      if (existingIdx >= 0) {
        _cart[existingIdx].qty += 1;
      } else {
        _cart.add(
          _CartLine(
            productId: p.id,
            name: p.name,
            unitPricePaise: p.sellingPricePaise,
            gstRateBps: 0,
            hsnSac: p.hsnSac,
          ),
        );
      }
    });
  }

  Future<void> _scanToCart() async {
    final result = await context.push<dynamic>('/barcode-scan', extra: {'pickForInvoice': true});
    if (!mounted || result == null) return;
    if (result is LocalProduct) {
      _addProduct(result);
    } else if (result is String) {
      final db = ref.read(appDatabaseProvider);
      final biz = ref.read(businessControllerProvider).activeBusiness;
      if (biz == null) return;
      final bar = await (db.select(db.localProductBarcodes)
            ..where((t) => t.businessId.equals(biz.id) & t.barcode.equals(result)))
          .getSingleOrNull();
      if (bar != null) {
        final p = _products.where((x) => x.id == bar.productId).firstOrNull;
        if (p != null) _addProduct(p);
      }
    }
  }

  Future<void> _holdCurrentCart() async {
    if (_cart.isEmpty) return;
    final biz = ref.read(businessControllerProvider).activeBusiness;
    if (biz == null) return;
    final titleCtrl = TextEditingController(text: 'Walk-in #${_heldCarts.length + 1}');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hold Cart'),
        content: TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Hold Label (Customer/Table)')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hold')),
        ],
      ),
    );
    if (ok == true) {
      final db = ref.read(appDatabaseProvider);
      await db.into(db.localHeldCarts).insert(
            LocalHeldCartsCompanion.insert(
              id: _uuid.v4(),
              businessId: biz.id,
              cartTitle: titleCtrl.text.trim().isEmpty ? 'Held Cart' : titleCtrl.text.trim(),
              itemsJson: Value(jsonEncode(_cart.map((c) => c.toJson()).toList())),
              discountPaise: Value(_discountPaise),
            ),
          );
      setState(() {
        _cart.clear();
        _discountPaise = 0;
      });
      await _loadPosData();
    }
  }

  Future<void> _resumeHeldCart(LocalHeldCart held) async {
    final db = ref.read(appDatabaseProvider);
    final raw = jsonDecode(held.itemsJson) as List;
    setState(() {
      _cart
        ..clear()
        ..addAll(raw.map((e) {
          final m = Map<String, dynamic>.from(e as Map);
          return _CartLine(
            productId: m['productId']?.toString(),
            name: m['itemName'].toString(),
            unitPricePaise: (m['unitPricePaise'] as num).toInt(),
            gstRateBps: (m['gstRateBps'] as num?)?.toInt() ?? 0,
            qty: (m['quantity'] as num).toDouble(),
            hsnSac: m['hsnSac']?.toString(),
            unitCode: (m['unitCode'] ?? 'PCS').toString(),
          );
        }));
      _discountPaise = held.discountPaise;
    });
    await (db.delete(db.localHeldCarts)..where((t) => t.id.equals(held.id))).go();
    await _loadPosData();
  }

  Future<void> _manageShiftDialog() async {
    final biz = ref.read(businessControllerProvider).activeBusiness;
    if (biz == null) return;
    final db = ref.read(appDatabaseProvider);
    final dio = ref.read(dioProvider);

    if (_activeShift == null) {
      final openCtrl = TextEditingController(text: '1000');
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Open POS Cash Register Shift'),
          content: TextField(
            controller: openCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Opening Float Cash (₹) *'),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Open Shift')),
          ],
        ),
      );
      if (ok == true) {
        final openPaise = ((double.tryParse(openCtrl.text.trim()) ?? 0) * 100).round();
        String shiftId = _uuid.v4();
        try {
          final res = await dio.post('/pos/shifts/open', data: {'openingCashPaise': openPaise});
          shiftId = res.data['data']['id'].toString();
        } catch (_) {}
        await db.into(db.localPosShifts).insertOnConflictUpdate(
              LocalPosShiftsCompanion.insert(
                id: shiftId,
                businessId: biz.id,
                cashierUserId: 'local-cashier',
                status: const Value('OPEN'),
                openingCashPaise: Value(openPaise),
                expectedCashPaise: Value(openPaise),
              ),
            );
        await _loadPosData();
      }
      return;
    }

    final shift = _activeShift!;
    final actualCtrl = TextEditingController(text: (shift.expectedCashPaise / 100).toStringAsFixed(2));
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Close Cash Shift'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Opening Cash: ₹${(shift.openingCashPaise / 100).toStringAsFixed(2)}'),
            Text('Cash Sales: ₹${(shift.cashSalesPaise / 100).toStringAsFixed(2)}'),
            Text('Expected Cash Drawer: ₹${(shift.expectedCashPaise / 100).toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            TextField(
              controller: actualCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Actual Counted Cash (₹)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Close & Reconcile')),
        ],
      ),
    );
    if (ok == true) {
      final actualPaise = ((double.tryParse(actualCtrl.text.trim()) ?? 0) * 100).round();
      final diff = actualPaise - shift.expectedCashPaise;
      try {
        await dio.post('/pos/shifts/close', data: {'shiftId': shift.id, 'actualCashPaise': actualPaise});
      } catch (_) {}
      await (db.update(db.localPosShifts)..where((t) => t.id.equals(shift.id))).write(
            LocalPosShiftsCompanion(
              status: const Value('CLOSED'),
              actualCashPaise: Value(actualPaise),
              differencePaise: Value(diff),
              closedAt: Value(DateTime.now()),
            ),
          );
      await _loadPosData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Shift closed. Cash variance: ₹${(diff / 100).toStringAsFixed(2)}')),
        );
      }
    }
  }

  Future<void> _checkoutDialog() async {
    if (_cart.isEmpty) return;
    final biz = ref.read(businessControllerProvider).activeBusiness;
    if (biz == null) return;

    final subtotal = _cart.fold<int>(0, (s, l) => s + l.taxablePaise);
    final tax = _cart.fold<int>(0, (s, l) => s + l.taxPaise);
    final grandTotal = (subtotal + tax - _discountPaise).clamp(0, 999999999);

    final cashCtrl = TextEditingController(text: (grandTotal / 100).toStringAsFixed(2));
    final upiCtrl = TextEditingController(text: '0');
    final cardCtrl = TextEditingController(text: '0');

    final confirm = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('POS Split Checkout • Total ₹${(grandTotal / 100).toStringAsFixed(2)}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(height: 14),
            TextField(controller: cashCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Cash Paid (₹)', prefixIcon: Icon(Icons.payments_outlined))),
            const SizedBox(height: 10),
            TextField(controller: upiCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'UPI Paid (₹)', prefixIcon: Icon(Icons.qr_code_rounded))),
            const SizedBox(height: 10),
            TextField(controller: cardCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Card Paid (₹)', prefixIcon: Icon(Icons.credit_card_outlined))),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(ctx, true),
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('Complete POS Sale & Print Receipt'),
            ),
          ],
        ),
      ),
    );

    if (confirm != true) return;
    setState(() => _checkingOut = true);

    final cashP = ((double.tryParse(cashCtrl.text.trim()) ?? 0) * 100).round();
    final upiP = ((double.tryParse(upiCtrl.text.trim()) ?? 0) * 100).round();
    final cardP = ((double.tryParse(cardCtrl.text.trim()) ?? 0) * 100).round();
    final payments = <Map<String, dynamic>>[
      if (cashP > 0) {'mode': 'CASH', 'amountPaise': cashP},
      if (upiP > 0) {'mode': 'UPI', 'amountPaise': upiP},
      if (cardP > 0) {'mode': 'CARD', 'amountPaise': cardP},
    ];
    final paidTotal = cashP + upiP + cardP;
    final bal = (grandTotal - paidTotal).clamp(0, grandTotal);
    final status = bal == 0 ? 'PAID' : paidTotal > 0 ? 'PARTIALLY_PAID' : 'UNPAID';
    final invId = _uuid.v4();
    final invNum = 'POS-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    final db = ref.read(appDatabaseProvider);

    await db.into(db.localInvoices).insertOnConflictUpdate(
          LocalInvoicesCompanion.insert(
            id: invId,
            businessId: biz.id,
            invoiceType: Value(biz.isGstEnabled ? 'GST_TAX_INVOICE' : 'NON_GST_INVOICE'),
            invoiceNumber: Value(invNum),
            tempLocalNumber: invNum,
            financialYear: const Value('2026-27'),
            status: Value(status),
            issueDate: Value(DateTime.now()),
            subtotalPaise: Value(subtotal),
            taxablePaise: Value(subtotal),
            cgstPaise: Value(tax ~/ 2),
            sgstPaise: Value(tax - (tax ~/ 2)),
            grandTotalPaise: Value(grandTotal),
            paidPaise: Value(paidTotal),
            balancePaise: Value(bal),
            customerSnapshotJson: Value(jsonEncode({'name': 'Walk-in POS Customer'})),
            syncStatus: const Value('PENDING'),
          ),
        );

    for (var i = 0; i < _cart.length; i++) {
      final l = _cart[i];
      await db.into(db.localInvoiceItems).insert(
            LocalInvoiceItemsCompanion.insert(
              id: _uuid.v4(),
              businessId: biz.id,
              invoiceId: invId,
              productId: Value(l.productId),
              lineOrder: Value(i),
              itemName: l.name,
              hsnSac: Value(l.hsnSac),
              unitCode: Value(l.unitCode),
              quantity: Value(l.qty),
              unitPricePaise: Value(l.unitPricePaise),
              gstRateBps: Value(l.gstRateBps),
              taxablePaise: Value(l.taxablePaise),
              lineTotalPaise: Value(l.totalPaise),
            ),
          );
      if (l.productId != null) {
        final p = _products.where((x) => x.id == l.productId).firstOrNull;
        if (p != null) {
          final nextStock = (p.stockQty - l.qty).clamp(0.0, 9999999.0);
          await (db.update(db.localProducts)..where((t) => t.id.equals(p.id)))
              .write(LocalProductsCompanion(stockQty: Value(nextStock)));
        }
      }
    }

    if (_activeShift != null && cashP > 0) {
      await (db.update(db.localPosShifts)..where((t) => t.id.equals(_activeShift!.id))).write(
            LocalPosShiftsCompanion(
              cashSalesPaise: Value(_activeShift!.cashSalesPaise + cashP),
              expectedCashPaise: Value(_activeShift!.expectedCashPaise + cashP),
            ),
          );
    }

    try {
      await ref.read(dioProvider).post('/pos/checkout', data: {
        'id': invId,
        'shiftId': _activeShift?.id,
        'invoiceType': biz.isGstEnabled ? 'GST_TAX_INVOICE' : 'NON_GST_INVOICE',
        'discountPaise': _discountPaise,
        'items': _cart.map((c) => c.toJson()).toList(),
        'payments': payments,
        'idempotencyKey': invId,
      });
      await (db.update(db.localInvoices)..where((t) => t.id.equals(invId)))
          .write(const LocalInvoicesCompanion(syncStatus: Value('SYNCED')));
    } catch (_) {
      await ref.read(syncControllerProvider.notifier).refreshQueue();
    }

    setState(() {
      _cart.clear();
      _discountPaise = 0;
      _checkingOut = false;
    });
    await _loadPosData();
    if (mounted) {
      context.push('/invoices/$invId');
    }
  }

  @override
  Widget build(BuildContext context) {
    final ent = ref.watch(entitlementControllerProvider);
    if (!ent.hasFeature('pos.advanced')) {
      return const Scaffold(
        body: UpgradePromptCard(
          featureName: 'POS Counter & Cash Register',
          description: 'Fast barcode POS billing, held carts, split payments, and shift cash reconciliation require Starter/Pro/Enterprise.',
        ),
      );
    }

    final filtered = _products.where((p) {
      final matchesCat = _categoryFilter == 'ALL' || p.categoryId == _categoryFilter;
      final q = _search.trim().toLowerCase();
      final matchesQ = q.isEmpty || p.name.toLowerCase().contains(q) || (p.sku ?? '').toLowerCase().contains(q);
      return matchesCat && matchesQ;
    }).toList();

    final grandTotal = (_cart.fold<int>(0, (s, l) => s + l.totalPaise) - _discountPaise).clamp(0, 999999999);
    final fmt = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('POS Billing Terminal'),
        actions: [
          if (_heldCarts.isNotEmpty)
            PopupMenuButton<LocalHeldCart>(
              tooltip: 'Resume Held Cart',
              icon: Badge(
                label: Text('${_heldCarts.length}'),
                child: const Icon(Icons.pause_circle_outline_rounded),
              ),
              onSelected: _resumeHeldCart,
              itemBuilder: (_) => _heldCarts
                  .map((h) => PopupMenuItem(value: h, child: Text('Resume: ${h.cartTitle}')))
                  .toList(),
            ),
          IconButton(tooltip: 'Hold Cart', icon: const Icon(Icons.pause_rounded), onPressed: _cart.isEmpty ? null : _holdCurrentCart),
          IconButton(
            tooltip: _activeShift == null ? 'Open Cash Shift' : 'Close Cash Shift',
            icon: Icon(
              _activeShift == null ? Icons.lock_open_rounded : Icons.point_of_sale_rounded,
              color: _activeShift != null ? AppColors.successGreen : AppColors.warningOrange,
            ),
            onPressed: _manageShiftDialog,
          ),
          IconButton(tooltip: 'Scan Barcode', icon: const Icon(Icons.qr_code_scanner_rounded), onPressed: _scanToCart),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search product / SKU or scan barcode...',
                prefixIcon: Icon(Icons.search_rounded),
                isDense: true,
              ),
              onChanged: (v) => setState(() => _search = v),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: const Text('All'),
                    selected: _categoryFilter == 'ALL',
                    onSelected: (_) => setState(() => _categoryFilter = 'ALL'),
                  ),
                ),
                ..._categories.map((c) => Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(c.name),
                        selected: _categoryFilter == c.id,
                        onSelected: (_) => setState(() => _categoryFilter = c.id),
                      ),
                    )),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('No matching products found.'))
                : GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 1.55,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (_, idx) {
                      final p = filtered[idx];
                      final qtyInCart = _cart.where((c) => c.productId == p.id).fold<double>(0, (s, c) => s + c.qty);
                      return InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => _addProduct(p),
                        child: Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: qtyInCart > 0 ? AppColors.secondaryBlue : AppColors.borderSlate,
                              width: qtyInCart > 0 ? 1.8 : 1,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(p.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(fmt.format(p.sellingPricePaise / 100), style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.secondaryBlue)),
                                    if (qtyInCart > 0)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(color: AppColors.secondaryBlue, borderRadius: BorderRadius.circular(10)),
                                        child: Text('x${qtyInCart.toInt()}', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                                      )
                                    else
                                      Text('Stk ${p.stockQty.toInt()}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          if (_cart.isNotEmpty)
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                border: const Border(top: BorderSide(color: AppColors.borderSlate)),
              ),
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 54,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _cart.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, idx) {
                        final line = _cart[idx];
                        return Chip(
                          label: Text('${line.name} x${line.qty.toInt()}'),
                          deleteIcon: const Icon(Icons.remove_circle_outline, size: 18),
                          onDeleted: () {
                            setState(() {
                              if (line.qty > 1) {
                                line.qty -= 1;
                              } else {
                                _cart.removeAt(idx);
                              }
                            });
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: _checkingOut ? null : _checkoutDialog,
                    icon: const Icon(Icons.receipt_long_rounded),
                    label: Text(
                      'Charge ₹${(grandTotal / 100).toStringAsFixed(2)} (${_cart.fold<double>(0, (s, l) => s + l.qty).toInt()} items)',
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
