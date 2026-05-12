import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../api/api_client.dart';
import '../../models/models.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

class AdminPaymentsScreen extends StatefulWidget {
  const AdminPaymentsScreen({super.key});
  @override
  State<AdminPaymentsScreen> createState() => _AdminPaymentsScreenState();
}

class _AdminPaymentsScreenState extends State<AdminPaymentsScreen> {
  String _status = 'pending';
  late Future<List<Payment>> _f;

  static const _filters = [
    ['pending', 'Pending'],
    ['approved', 'Approved'],
    ['rejected', 'Rejected'],
    ['all', 'All'],
  ];

  @override
  void initState() {
    super.initState();
    _f = _load();
  }

  Future<List<Payment>> _load() async {
    final r = await ApiClient.get(
      '/admin/payments',
      query: {if (_status != 'all') 'status': _status},
    );
    return (r as List)
        .whereType<Map>()
        .map((e) => Payment.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> _refresh() async {
    setState(() => _f = _load());
    await _f;
  }

  Future<void> _decide(Payment p, String decision) async {
    final note = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(decision == 'approve' ? 'Approve payment?' : 'Reject?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Amount: ₹${p.amount.toStringAsFixed(0)}'),
            const SizedBox(height: 12),
            TextField(
              controller: note,
              decoration: const InputDecoration(
                labelText: 'Admin note (optional)',
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: decision == 'approve'
                  ? AppColors.tertiary
                  : AppColors.muted,
            ),
            child: Text(decision == 'approve' ? 'Approve' : 'Reject'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ApiClient.post('/admin/payments/${p.id}/decide', {
        'decision': decision,
        if (note.text.trim().isNotEmpty) 'admin_note': note.text.trim(),
      });
      _refresh();
    } catch (e) {
      if (mounted) toast(context, e.toString().replaceFirst('Exception: ', ''));
    }
  }

  void _view(Payment p) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.black12,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '₹${p.amount.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  StatusChip(p.status),
                ],
              ),
              if (p.createdAt != null)
                Text(
                  _dt(p.createdAt!),
                  style: const TextStyle(color: AppColors.muted),
                ),
              const SizedBox(height: 12),
              if (p.utr != null) Text('UTR: ${p.utr}'),
              if (p.note != null && p.note!.isNotEmpty) Text('Note: ${p.note}'),
              if (p.adminNote != null && p.adminNote!.isNotEmpty)
                Text('Admin: ${p.adminNote}'),
              const SizedBox(height: 12),
              if (p.screenshotBase64 != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: appImage(p.screenshotBase64, fit: BoxFit.contain),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    return Scaffold(
      appBar: AppBar(title: const Text('Payments')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _filters.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (c, i) {
                  final f = _filters[i];
                  return ChoiceChip(
                    label: Text(f[1]),
                    selected: f[0] == _status,
                    onSelected: (_) => setState(() {
                      _status = f[0];
                      _f = _load();
                    }),
                  );
                },
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: FutureBuilder<List<Payment>>(
                future: _f,
                builder: (c, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snap.hasError) {
                    return ErrorBox('Could not load', onRetry: _refresh);
                  }
                  final list = snap.data ?? [];
                  if (list.isEmpty) {
                    return const EmptyBox(
                      'No payments here',
                      icon: Icons.receipt_long_outlined,
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (c, i) {
                      final p = list[i];
                      return FunCard(
                        onTap: () => _view(p),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    fmt.format(p.amount),
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                StatusChip(p.status),
                              ],
                            ),
                            if (p.createdAt != null)
                              Text(
                                _dt(p.createdAt!),
                                style: const TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 12,
                                ),
                              ),
                            if (p.utr != null && p.utr!.isNotEmpty)
                              Text('UTR: ${p.utr}'),
                            if (p.status == 'pending') ...[
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: () => _decide(p, 'approve'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.tertiary,
                                      ),
                                      icon: const Icon(Icons.check_rounded),
                                      label: const Text('Approve'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () => _decide(p, 'reject'),
                                      icon: const Icon(Icons.close_rounded),
                                      label: const Text('Reject'),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _dt(String iso) {
  final d = DateTime.tryParse(iso);
  if (d == null) return iso;
  return DateFormat('d MMM y, h:mm a').format(d.toLocal());
}
