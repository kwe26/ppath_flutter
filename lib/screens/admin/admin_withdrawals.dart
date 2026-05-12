import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../api/api_client.dart';
import '../../models/models.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

class AdminWithdrawalsScreen extends StatefulWidget {
  const AdminWithdrawalsScreen({super.key});
  @override
  State<AdminWithdrawalsScreen> createState() =>
      _AdminWithdrawalsScreenState();
}

class _AdminWithdrawalsScreenState extends State<AdminWithdrawalsScreen> {
  String _status = 'pending';
  late Future<List<Withdrawal>> _f;

  static const _filters = [
    ['pending', 'Pending'],
    ['approved', 'Approved'],
    ['paid', 'Paid'],
    ['rejected', 'Rejected'],
    ['all', 'All'],
  ];

  @override
  void initState() {
    super.initState();
    _f = _load();
  }

  Future<List<Withdrawal>> _load() async {
    final r = await ApiClient.get('/admin/withdrawals',
        query: {if (_status != 'all') 'status': _status});
    return (r as List)
        .whereType<Map>()
        .map((e) => Withdrawal.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> _refresh() async {
    setState(() => _f = _load());
    await _f;
  }

  Future<void> _decide(Withdrawal w, String decision) async {
    final note = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('${decision.toUpperCase()} withdrawal?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Amount: ₹${w.amount.toStringAsFixed(0)}'),
            if (w.upiId != null) Text('UPI: ${w.upiId}'),
            const SizedBox(height: 12),
            TextField(
                controller: note,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Admin note (optional)',
                )),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(decision)),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ApiClient.post('/admin/withdrawals/${w.id}/decide', {
        'decision': decision,
        if (note.text.trim().isNotEmpty) 'admin_note': note.text.trim(),
      });
      _refresh();
    } catch (e) {
      if (mounted) toast(context, e.toString().replaceFirst('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    return Scaffold(
      appBar: AppBar(title: const Text('Withdrawals')),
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
              child: FutureBuilder<List<Withdrawal>>(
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
                    return const EmptyBox('No withdrawals here',
                        icon: Icons.account_balance_outlined);
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (c, i) {
                      final w = list[i];
                      return FunCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(fmt.format(w.amount),
                                      style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w800)),
                                ),
                                StatusChip(w.status),
                              ],
                            ),
                            if (w.upiId != null) Text('UPI: ${w.upiId}'),
                            if (w.createdAt != null)
                              Text(_dt(w.createdAt!),
                                  style: const TextStyle(
                                      color: AppColors.muted, fontSize: 12)),
                            if (w.status == 'pending') ...[
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () => _decide(w, 'approve'),
                                      style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              AppColors.tertiary),
                                      child: const Text('Approve'),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () => _decide(w, 'paid'),
                                      style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              AppColors.primary),
                                      child: const Text('Paid'),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: OutlinedButton(
                                        onPressed: () =>
                                            _decide(w, 'reject'),
                                        child: const Text('Reject')),
                                  ),
                                ],
                              ),
                            ] else if (w.status == 'approved')
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: ElevatedButton.icon(
                                  onPressed: () => _decide(w, 'paid'),
                                  style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary),
                                  icon: const Icon(Icons.check_rounded),
                                  label: const Text('Mark as paid'),
                                ),
                              ),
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
