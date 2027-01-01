import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../business/presentation/business_controller.dart';

class TeamManagementScreen extends ConsumerStatefulWidget {
  const TeamManagementScreen({super.key});

  @override
  ConsumerState<TeamManagementScreen> createState() => _TeamManagementScreenState();
}

class _TeamManagementScreenState extends ConsumerState<TeamManagementScreen> {
  bool _loading = true;
  List<Map<String, dynamic>> _members = const [];
  List<Map<String, dynamic>> _auditLogs = const [];
  String? _error;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    final biz = ref.read(businessControllerProvider).activeBusiness;
    if (biz == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final dio = ref.read(dioProvider);
    try {
      final res = await Future.wait([
        dio.get('/businesses/${biz.id}/members'),
        dio.get('/businesses/${biz.id}/audit-logs'),
      ]);
      if (mounted) {
        setState(() {
          _members = List<Map<String, dynamic>>.from(
            (res[0].data['data'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)),
          );
          _auditLogs = List<Map<String, dynamic>>.from(
            (res[1].data['data'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)),
          );
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'Requires internet & Admin/Owner permission to view team and audit trails.';
        });
      }
    }
  }

  Future<void> _inviteMember() async {
    final biz = ref.read(businessControllerProvider).activeBusiness;
    if (biz == null) return;
    final identifierCtrl = TextEditingController();
    String role = 'SALESPERSON';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => AlertDialog(
          title: const Text('Add Staff Member'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: identifierCtrl,
                decoration: const InputDecoration(labelText: 'User Email or Mobile *'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: role,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Role'),
                items: const ['ADMIN', 'ACCOUNTANT', 'SALESPERSON', 'VIEWER']
                    .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                    .toList(),
                onChanged: (v) => setModal(() => role = v ?? 'SALESPERSON'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Add Member')),
          ],
        ),
      ),
    );
    if (ok == true && identifierCtrl.text.trim().isNotEmpty) {
      try {
        await ref.read(dioProvider).post('/businesses/${biz.id}/members', data: {
          'identifier': identifierCtrl.text.trim(),
          'role': role,
        });
        await _load();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to add member: $e')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Team, Roles & Audit Logs'),
          actions: [
            IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: _load),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Team Members'),
              Tab(text: 'Audit Trail'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _inviteMember,
          icon: const Icon(Icons.person_add_outlined),
          label: const Text('Add Staff'),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary)),
                    ),
                  )
                : TabBarView(
                    children: [
                      ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _members.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, idx) {
                          final m = _members[idx];
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                child: Text((m['full_name'] ?? m['email'] ?? 'U').toString().substring(0, 1).toUpperCase()),
                              ),
                              title: Text((m['full_name'] ?? m['email'] ?? m['phone'] ?? 'Staff').toString()),
                              subtitle: Text('${m['email'] ?? m['phone'] ?? ''} • ${m['status'] ?? 'ACTIVE'}'),
                              trailing: Chip(label: Text((m['role'] ?? 'VIEWER').toString(), style: const TextStyle(fontSize: 11))),
                            ),
                          );
                        },
                      ),
                      ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _auditLogs.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, idx) {
                          final log = _auditLogs[idx];
                          return Card(
                            child: ListTile(
                              leading: const Icon(Icons.history_rounded, color: AppColors.primaryNavy),
                              title: Text((log['action'] ?? 'ACTION').toString(), style: const TextStyle(fontWeight: FontWeight.w600)),
                              subtitle: Text('${log['entity_type'] ?? ''} • ${log['created_at'] ?? ''}'),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
      ),
    );
  }
}
