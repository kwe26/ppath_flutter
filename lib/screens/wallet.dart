import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../api/api_client.dart';
import '../models/models.dart';
import '../providers/auth_provider.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'refer.dart';
import 'withdrawals.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});
  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  late Future<Wallet> _f;

  @override
  void initState() {
    super.initState();
    _f = _load();
  }

  Future<Wallet> _load() async {
    final r = await ApiClient.get('/wallet/me');
    return Wallet.fromJson(Map<String, dynamic>.from(r as Map));
  }

  Future<void> _refresh() async {
    setState(() => _f = _load());
    await _f;
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    final user = context.watch<AuthProvider>().user;
    final code = user?.referralCode;
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
          title: const Text('Wallet & Refer'),
          automaticallyImplyLeading: false),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<Wallet>(
          future: _f,
          builder: (c, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return ErrorBox('Could not load wallet', onRetry: _refresh);
            }
            final w = snap.data!;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                FunCard(
                  color: AppColors.tertiary,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Available balance',
                          style: TextStyle(color: Colors.white70)),
                      const SizedBox(height: 6),
                      Text(fmt.format(w.balance),
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.w800)),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: w.balance <= 0
                                  ? null
                                  : () => _withdrawSheet(w.balance),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.tertiary,
                              ),
                              icon: const Icon(Icons.account_balance_rounded),
                              label: const Text('Withdraw'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                    builder: (_) =>
                                        const WithdrawalsScreen()),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side:
                                    const BorderSide(color: Colors.white70),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 13),
                                shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(16)),
                              ),
                              icon: const Icon(Icons.history_rounded),
                              label: const Text('History'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                FunCard(
                  color: AppColors.accent,
                  padding: const EdgeInsets.all(16),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ReferScreen()),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.card_giftcard_rounded,
                            color: AppColors.accent, size: 30),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Refer & Earn 🎁',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800)),
                            const SizedBox(height: 2),
                            Text(
                              code == null || code.isEmpty
                                  ? 'Invite friends and earn credits'
                                  : 'Your code: $code',
                              style:
                                  const TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded,
                          color: Colors.white),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const SectionTitle('Transactions'),
                if (w.transactions.isEmpty)
                  const EmptyBox('No transactions yet',
                      icon: Icons.swap_horiz_rounded)
                else
                  for (final t in w.transactions) _txRow(t, fmt),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _txRow(dynamic t, NumberFormat fmt) {
    final m = t is Map ? Map<String, dynamic>.from(t) : <String, dynamic>{};
    final amount = (m['amount'] is num)
        ? (m['amount'] as num).toDouble()
        : double.tryParse('${m['amount'] ?? 0}') ?? 0;
    final type = (m['type'] ?? '').toString();
    final note = (m['note'] ?? m['description'] ?? '').toString();
    final created = m['created_at']?.toString();
    final isCredit = type.toLowerCase().contains('credit') ||
        type.toLowerCase().contains('commission') ||
        amount > 0 && !type.toLowerCase().contains('withdraw');
    final color = isCredit ? AppColors.tertiary : AppColors.orange;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: FunCard(
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                  isCredit
                      ? Icons.arrow_downward_rounded
                      : Icons.arrow_upward_rounded,
                  color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(note.isEmpty ? type : note,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  if (created != null)
                    Text(_dt(created),
                        style: const TextStyle(
                            color: AppColors.muted, fontSize: 12)),
                ],
              ),
            ),
            Text(
              '${isCredit ? '+' : '-'}${fmt.format(amount.abs())}',
              style:
                  TextStyle(color: color, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _withdrawSheet(double balance) async {
    final amount = TextEditingController();
    final upi = TextEditingController();
    final note = TextEditingController();
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Request withdrawal',
                style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            TextField(
                controller: amount,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Amount (₹)',
                  prefixIcon: Icon(Icons.currency_rupee_rounded),
                )),
            const SizedBox(height: 10),
            TextField(
                controller: upi,
                decoration: const InputDecoration(
                  labelText: 'UPI ID',
                  prefixIcon: Icon(Icons.account_balance_rounded),
                )),
            const SizedBox(height: 10),
            TextField(
                controller: note,
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  prefixIcon: Icon(Icons.notes_rounded),
                )),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                final a = double.tryParse(amount.text.trim()) ?? 0;
                if (a <= 0 || a > balance) {
                  toast(context, 'Enter a valid amount up to balance');
                  return;
                }
                try {
                  await ApiClient.post('/wallet/withdraw', {
                    'amount': a,
                    if (upi.text.trim().isNotEmpty) 'upi_id': upi.text.trim(),
                    if (note.text.trim().isNotEmpty) 'note': note.text.trim(),
                  });
                  if (mounted) Navigator.pop(context, true);
                } catch (e) {
                  if (mounted) {
                    toast(context,
                        e.toString().replaceFirst('Exception: ', ''));
                  }
                }
              },
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
    if (ok == true) {
      _refresh();
      if (mounted) toast(context, 'Withdrawal requested');
    }
  }
}

String _dt(String iso) {
  final d = DateTime.tryParse(iso);
  if (d == null) return iso;
  return DateFormat('d MMM y, h:mm a').format(d.toLocal());
}
