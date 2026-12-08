import 'package:flutter/material.dart';
import '../services/admin_service.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});
  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  bool loading = true;
  bool authorized = false;
  String? error;
  List<Map<String, dynamic>> applications = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() { loading = true; error = null; });
    try {
      authorized = await AdminService.isAuthorizedAdmin();
      if (authorized) applications = await AdminService.pendingApplications();
    } catch (e) {
      error = e.toString();
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> approve(Map<String, dynamic> row) async {
    try {
      final code = await AdminService.approveMember(row['id'] as String);
      if (!mounted) return;
      await showDialog<void>(context: context, builder: (_) => AlertDialog(
        title: const Text('Member approved'),
        content: SelectableText('Reference code generated:\n$code'),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
      ));
      await load();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Approval failed: $e')));
    }
  }

  Future<void> reject(Map<String, dynamic> row) async {
    final reason = TextEditingController();
    final confirmed = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
      title: const Text('Reject application?'),
      content: TextField(controller: reason, maxLines: 3, decoration: const InputDecoration(labelText: 'Reason (optional)')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Reject')),
      ],
    ));
    if (confirmed != true) return;
    try {
      await AdminService.rejectMember(row['id'] as String, reason: reason.text.trim().isEmpty ? null : reason.text.trim());
      await load();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Rejection failed: $e')));
    } finally {
      reason.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lokal Admin • Membership')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(child: Padding(padding: const EdgeInsets.all(20), child: Text('Could not load admin dashboard.\n$error', textAlign: TextAlign.center)))
              : !authorized
                  ? const Center(child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.lock_outline, size: 52),
                        SizedBox(height: 12),
                        Text('Admin access required', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        SizedBox(height: 8),
                        Text('Your account does not have an active, server-authorized admin role. A generated code or self-declared tungkulin is not sufficient.', textAlign: TextAlign.center),
                      ]),
                    ))
                  : RefreshIndicator(
                      onRefresh: load,
                      child: ListView(padding: const EdgeInsets.all(16), children: [
                        Text('Pending Member Applications', style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 6),
                        Text('${applications.length} application(s) awaiting review'),
                        const SizedBox(height: 12),
                        if (applications.isEmpty)
                          const Card(child: Padding(padding: EdgeInsets.all(18), child: Text('No pending applications.')))
                        else
                          ...applications.map((row) => Card(
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(row['full_name'] ?? 'Unnamed applicant', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                const SizedBox(height: 6),
                                Text('Age: ${row['age']}  •  Lokal: ${row['lokal']}'),
                                Text('Distrito: ${row['district'] ?? '-'}'),
                                Text('Purok-Grupo: ${row['purok_group'] ?? '-'}'),
                                Text('Kapisanan: ${row['kapisanan'] ?? '-'}'),
                                Text('Destinado: ${row['destinado_name'] ?? '-'}'),
                                const SizedBox(height: 12),
                                Row(children: [
                                  Expanded(child: FilledButton.icon(onPressed: () => approve(row), icon: const Icon(Icons.check), label: const Text('Approve'))),
                                  const SizedBox(width: 8),
                                  Expanded(child: OutlinedButton.icon(onPressed: () => reject(row), icon: const Icon(Icons.close), label: const Text('Reject'))),
                                ]),
                              ]),
                            ),
                          )),
                      ]),
                    ),
    );
  }
}
