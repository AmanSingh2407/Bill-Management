import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../business/presentation/business_controller.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  bool _loading = true;
  List<Map<String, dynamic>> _items = const [];

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await ref.read(dioProvider).get('/notifications');
      if (mounted) {
        setState(() {
          _items = List<Map<String, dynamic>>.from(
            (res.data['data']['items'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)),
          );
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications & Alerts'),
        actions: [IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: _load)],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? const Center(child: Text('No active low-stock, overdue, or system alerts.'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, idx) {
                    final n = _items[idx];
                    final isLow = n['type'] == 'LOW_STOCK';
                    final isOverdue = n['type'] == 'OVERDUE_INVOICE';
                    return Card(
                      child: ListTile(
                        leading: Icon(
                          isLow
                              ? Icons.inventory_2_outlined
                              : isOverdue
                                  ? Icons.warning_amber_rounded
                                  : Icons.notifications_none_rounded,
                          color: isOverdue
                              ? AppColors.dangerRed
                              : isLow
                                  ? AppColors.warningOrange
                                  : AppColors.secondaryBlue,
                        ),
                        title: Text(n['title'].toString(), style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(n['body'].toString()),
                      ),
                    );
                  },
                ),
    );
  }
}

class SupportScreen extends ConsumerStatefulWidget {
  const SupportScreen({super.key});

  @override
  ConsumerState<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends ConsumerState<SupportScreen> {
  bool _loading = true;
  List<Map<String, dynamic>> _tickets = const [];

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await ref.read(dioProvider).get('/support/tickets');
      if (mounted) {
        setState(() {
          _tickets = List<Map<String, dynamic>>.from(
            (res.data['data'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)),
          );
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _createTicket() async {
    final biz = ref.read(businessControllerProvider).activeBusiness;
    final subCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String category = 'BILLING';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => AlertDialog(
          title: const Text('Submit Support Ticket'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: category,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: const ['BILLING', 'GST_TAX', 'SYNC', 'SUBSCRIPTION', 'ACCOUNT_DELETION']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setModal(() => category = v ?? 'BILLING'),
                ),
                const SizedBox(height: 10),
                TextField(controller: subCtrl, decoration: const InputDecoration(labelText: 'Subject *')),
                const SizedBox(height: 10),
                TextField(controller: descCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Description *')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Submit')),
          ],
        ),
      ),
    );
    if (ok == true && subCtrl.text.trim().isNotEmpty && descCtrl.text.trim().isNotEmpty) {
      await ref.read(dioProvider).post('/support/tickets', data: {
        'businessId': biz?.id,
        'category': category,
        'subject': subCtrl.text.trim(),
        'description': descCtrl.text.trim(),
      });
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help & Support Tickets')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createTicket,
        icon: const Icon(Icons.support_agent_rounded),
        label: const Text('New Ticket'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _tickets.isEmpty
              ? const Center(child: Text('No support tickets raised yet.'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _tickets.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, idx) {
                    final t = _tickets[idx];
                    return Card(
                      child: ListTile(
                        title: Text(t['subject'].toString(), style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text('${t['category']} • ${t['description']}'),
                        trailing: Chip(label: Text(t['status'].toString())),
                      ),
                    );
                  },
                ),
    );
  }
}
