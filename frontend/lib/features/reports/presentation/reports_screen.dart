import 'package:drift/drift.dart' hide Column;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/database/app_database.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../business/presentation/business_controller.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  bool _loading = true;
  bool _offlineFallback = false;
  String _range = 'MONTH';
  Map<String, dynamic> _sales = const {};
  Map<String, dynamic> _gst = const {};
  Map<String, dynamic> _financial = const {};
  Map<String, dynamic> _inventory = const {};

  @override
  void initState() {
    super.initState();
    Future.microtask(_loadReports);
  }

  (String, String) _dateWindow() {
    final now = DateTime.now();
    final to = DateFormat('yyyy-MM-dd').format(now);
    if (_range == 'TODAY') return (to, to);
    if (_range == 'WEEK') {
      return (DateFormat('yyyy-MM-dd').format(now.subtract(const Duration(days: 7))), to);
    }
    if (_range == 'FY') {
      final yr = now.month >= 4 ? now.year : now.year - 1;
      return ('$yr-04-01', to);
    }
    return (DateFormat('yyyy-MM-01').format(now), to);
  }

  Future<void> _loadReports() async {
    final biz = ref.read(businessControllerProvider).activeBusiness;
    if (biz == null) return;
    setState(() {
      _loading = true;
      _offlineFallback = false;
    });
    final (fromDate, toDate) = _dateWindow();
    final dio = ref.read(dioProvider);

    try {
      final res = await Future.wait([
        dio.get('/reports/sales', queryParameters: {'fromDate': fromDate, 'toDate': toDate}),
        dio.get('/reports/gst', queryParameters: {'fromDate': fromDate, 'toDate': toDate}),
        dio.get('/reports/financial', queryParameters: {'fromDate': fromDate, 'toDate': toDate}),
        dio.get('/reports/inventory'),
      ]);
      if (mounted) {
        setState(() {
          _sales = Map<String, dynamic>.from(res[0].data['data'] as Map);
          _gst = Map<String, dynamic>.from(res[1].data['data'] as Map);
          _financial = Map<String, dynamic>.from(res[2].data['data'] as Map);
          _inventory = Map<String, dynamic>.from(res[3].data['data'] as Map);
          _loading = false;
        });
      }
      return;
    } catch (_) {
      // Fallback to local Drift SQLite analytics when offline
    }

    final db = ref.read(appDatabaseProvider);
    final invs = await (db.select(db.localInvoices)
          ..where((t) => t.businessId.equals(biz.id) & t.status.isNotIn(['DRAFT', 'CANCELLED'])))
        .get();
    final exps = await (db.select(db.localExpenses)
          ..where((t) => t.businessId.equals(biz.id) & t.deletedAt.isNull()))
        .get();
    final prods = await (db.select(db.localProducts)
          ..where((t) => t.businessId.equals(biz.id) & t.deletedAt.isNull()))
        .get();

    final salesPaise = invs.fold<int>(0, (s, i) => s + i.grandTotalPaise);
    final collectedPaise = invs.fold<int>(0, (s, i) => s + i.paidPaise);
    final outstandingPaise = invs.fold<int>(0, (s, i) => s + i.balancePaise);
    final cgstPaise = invs.fold<int>(0, (s, i) => s + i.cgstPaise);
    final sgstPaise = invs.fold<int>(0, (s, i) => s + i.sgstPaise);
    final igstPaise = invs.fold<int>(0, (s, i) => s + i.igstPaise);
    final expensesPaise = exps.fold<int>(0, (s, e) => s + e.amountPaise);
    final valCost = prods.fold<int>(0, (s, p) => s + (p.stockQty * p.purchasePricePaise).round());
    final valRetail = prods.fold<int>(0, (s, p) => s + (p.stockQty * p.sellingPricePaise).round());

    if (mounted) {
      setState(() {
        _offlineFallback = true;
        _loading = false;
        _sales = {
          'summary': {
            'invoiceCount': invs.length,
            'salesPaise': salesPaise,
            'collectedPaise': collectedPaise,
            'outstandingPaise': outstandingPaise,
          },
          'dailySeries': const [],
        };
        _gst = {
          'totals': {
            'taxablePaise': invs.fold<int>(0, (s, i) => s + i.taxablePaise),
            'cgstPaise': cgstPaise,
            'sgstPaise': sgstPaise,
            'igstPaise': igstPaise,
          },
          'hsnSummary': const [],
        };
        _financial = {
          'revenuePaise': salesPaise,
          'receivablesPaise': outstandingPaise,
          'expensesPaise': expensesPaise,
          'estimatedNetOperatingPaise': salesPaise - expensesPaise,
          'paymentBreakdown': const [],
        };
        _inventory = {
          'trackedProducts': prods.length,
          'valuationCostPaise': valCost,
          'valuationRetailPaise': valRetail,
          'lowStockCount': prods.where((p) => p.stockQty > 0 && p.stockQty <= p.minStockAlert).length,
          'outOfStockCount': prods.where((p) => p.stockQty <= 0).length,
        };
      });
    }
  }

  String _inr(dynamic paise) {
    final p = (paise as num?)?.toInt() ?? 0;
    return NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2).format(p / 100);
  }

  Future<void> _exportCsvSummary() async {
    final sum = _sales['summary'] as Map? ?? {};
    final gst = _gst['totals'] as Map? ?? {};
    final csv = StringBuffer()
      ..writeln('Metric,AmountINR')
      ..writeln('Invoices,${sum['invoiceCount'] ?? 0}')
      ..writeln('TotalSales,${((sum['salesPaise'] as num? ?? 0) / 100).toStringAsFixed(2)}')
      ..writeln('Collected,${((sum['collectedPaise'] as num? ?? 0) / 100).toStringAsFixed(2)}')
      ..writeln('Outstanding,${((sum['outstandingPaise'] as num? ?? 0) / 100).toStringAsFixed(2)}')
      ..writeln('CGST,${((gst['cgstPaise'] as num? ?? 0) / 100).toStringAsFixed(2)}')
      ..writeln('SGST,${((gst['sgstPaise'] as num? ?? 0) / 100).toStringAsFixed(2)}')
      ..writeln('IGST,${((gst['igstPaise'] as num? ?? 0) / 100).toStringAsFixed(2)}')
      ..writeln('Expenses,${((_financial['expensesPaise'] as num? ?? 0) / 100).toStringAsFixed(2)}');
    await Share.share(csv.toString(), subject: 'Business Financial & GST Summary ($_range)');
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Reports & GST Analytics'),
          actions: [
            IconButton(
              tooltip: 'Export CSV',
              icon: const Icon(Icons.share_outlined),
              onPressed: _exportCsvSummary,
            ),
            IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: _loadReports),
          ],
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Sales'),
              Tab(text: 'GST Summary'),
              Tab(text: 'Financial P&L'),
              Tab(text: 'Inventory Valuation'),
            ],
          ),
        ),
        body: Column(
          children: [
            if (_offlineFallback)
              Container(
                width: double.infinity,
                color: AppColors.warningOrange.withValues(alpha: 0.14),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: const Text(
                  'Offline figures computed from local SQLite database. Sync to update with all devices.',
                  style: TextStyle(fontSize: 12, color: AppColors.warningOrange, fontWeight: FontWeight.w600),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [('TODAY', 'Today'), ('WEEK', '7 Days'), ('MONTH', 'This Month'), ('FY', 'Current FY')]
                      .map((r) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(r.$2),
                              selected: _range == r.$1,
                              onSelected: (_) {
                                setState(() => _range = r.$1);
                                _loadReports();
                              },
                            ),
                          ))
                      .toList(),
                ),
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : TabBarView(
                      children: [
                        _buildSalesTab(),
                        _buildGstTab(),
                        _buildFinancialTab(),
                        _buildInventoryTab(),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSalesTab() {
    final sum = _sales['summary'] as Map? ?? {};
    final series = (_sales['dailySeries'] as List? ?? []).reversed.toList();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _KpiGrid([
          ('Total Sales', _inr(sum['salesPaise']), AppColors.primaryNavy),
          ('Collected', _inr(sum['collectedPaise']), AppColors.successGreen),
          ('Outstanding', _inr(sum['outstandingPaise']), AppColors.warningOrange),
          ('Invoices', '${sum['invoiceCount'] ?? 0}', AppColors.secondaryBlue),
        ]),
        const SizedBox(height: 16),
        if (series.isNotEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Daily Sales Trend', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 190,
                    child: BarChart(
                      BarChartData(
                        borderData: FlBorderData(show: false),
                        gridData: const FlGridData(show: true),
                        titlesData: const FlTitlesData(
                          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        ),
                        barGroups: [
                          for (var i = 0; i < series.length; i++)
                            BarChartGroupData(
                              x: i,
                              barRods: [
                                BarChartRodData(
                                  toY: ((series[i]['salesPaise'] as num?)?.toDouble() ?? 0) / 100,
                                  color: AppColors.secondaryBlue,
                                  width: 12,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildGstTab() {
    final tot = _gst['totals'] as Map? ?? {};
    final hsn = _gst['hsnSummary'] as List? ?? [];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _KpiGrid([
          ('Taxable Value', _inr(tot['taxablePaise']), AppColors.primaryNavy),
          ('CGST Total', _inr(tot['cgstPaise']), AppColors.secondaryBlue),
          ('SGST Total', _inr(tot['sgstPaise']), AppColors.secondaryBlue),
          ('IGST Total', _inr(tot['igstPaise']), AppColors.warningOrange),
        ]),
        const SizedBox(height: 16),
        const Text('HSN / Tax Rate Summary', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        if (hsn.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('No HSN summary entries for this period.'),
            ),
          )
        else
          ...hsn.map((row) {
            final r = row as Map;
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text('HSN ${r['hsnSac'] ?? 'N/A'} • ${((r['rateBps'] as num? ?? 0) / 100).toStringAsFixed(1)}% GST'),
                subtitle: Text('Taxable: ${_inr(r['taxablePaise'])}'),
                trailing: Text(
                  _inr(((r['cgstPaise'] as num? ?? 0) + (r['sgstPaise'] as num? ?? 0) + (r['igstPaise'] as num? ?? 0))),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _buildFinancialTab() {
    final modes = _financial['paymentBreakdown'] as List? ?? [];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: AppColors.secondaryBlue.withValues(alpha: 0.08),
          child: const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'Note: Operating profit shown here is a real-time estimate from finalized invoices minus recorded expenses. Consult a Chartered Accountant for statutory audited statements.',
              style: TextStyle(fontSize: 12),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _KpiGrid([
          ('Revenue', _inr(_financial['revenuePaise']), AppColors.successGreen),
          ('Expenses', _inr(_financial['expensesPaise']), AppColors.dangerRed),
          ('Est. Operating Net', _inr(_financial['estimatedNetOperatingPaise']), AppColors.primaryNavy),
          ('Receivables', _inr(_financial['receivablesPaise']), AppColors.warningOrange),
        ]),
        const SizedBox(height: 16),
        if (modes.isNotEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Payment Mode Breakdown', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  ...modes.map((m) => ListTile(
                        dense: true,
                        title: Text(m['mode'].toString()),
                        trailing: Text(_inr(m['totalPaise']), style: const TextStyle(fontWeight: FontWeight.w700)),
                      )),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildInventoryTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _KpiGrid([
          ('Tracked SKUs', '${_inventory['trackedProducts'] ?? 0}', AppColors.primaryNavy),
          ('Cost Valuation', _inr(_inventory['valuationCostPaise']), AppColors.secondaryBlue),
          ('Retail Valuation', _inr(_inventory['valuationRetailPaise']), AppColors.successGreen),
          (
            'Low / Out Stock',
            '${_inventory['lowStockCount'] ?? 0} / ${_inventory['outOfStockCount'] ?? 0}',
            AppColors.dangerRed,
          ),
        ]),
      ],
    );
  }
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid(this.items);

  final List<(String, String, Color)> items;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 1.75,
      children: items
          .map((it) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(it.$1, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      const SizedBox(height: 6),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          it.$2,
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: it.$3),
                        ),
                      ),
                    ],
                  ),
                ),
              ))
          .toList(),
    );
  }
}
