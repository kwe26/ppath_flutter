import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../api/api_client.dart';
import '../models/models.dart';
import '../theme.dart';
import '../widgets/common.dart';

class WithdrawalsScreen extends StatefulWidget {
  const WithdrawalsScreen({super.key});
  @override
  State<WithdrawalsScreen> createState() => _WithdrawalsScreenState();
}

class _WithdrawalsScreenState extends State<WithdrawalsScreen> {
  late Future<List<Withdrawal>> _f;

  @override
  void initState() {
    super.initState();
    _f = _load();
  }

  Future<List<Withdrawal>> _load() async {
    final r = await ApiClient.get('/wallet/withdrawals/me');
    return (r as List)
        .whereType<Map>()
        .map((e) => Withdrawal.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> _refresh() async {
    setState(() => _f = _load());
    await _f;
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    return Scaffold(
      appBar: AppBar(title: const Text('Withdrawals')),
      body: RefreshIndicator(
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
              return const EmptyBox('No withdrawals yet',
                  icon: Icons.account_balance_outlined);
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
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
                      if (w.upiId != null) ...[
                        const SizedBox(height: 4),
                        Text('To: ${w.upiId}',
                            style: const TextStyle(color: AppColors.muted)),
                      ],
                      if (w.adminNote != null && w.adminNote!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text('Note: ${w.adminNote!}'),
                      ],
                      if (w.createdAt != null) ...[
                        const SizedBox(height: 4),
                        Text(_dt(w.createdAt!),
                            style: const TextStyle(
                                color: AppColors.muted, fontSize: 12)),
                      ]
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

String _dt(String iso) {
  final d = DateTime.tryParse(iso);
  if (d == null) return iso;
  return DateFormat('d MMM y, h:mm a').format(d.toLocal());
}
