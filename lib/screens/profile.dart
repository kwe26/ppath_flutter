import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'children.dart';
import 'feedback.dart';
import 'my_payments.dart';
import 'refer.dart';
import 'withdrawals.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(title: const Text('My profile'), automaticallyImplyLeading: false),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FunCard(
            color: AppColors.accent,
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: Colors.white,
                  child: Text(
                    (user?.name.isNotEmpty == true)
                        ? user!.name[0].toUpperCase()
                        : '?',
                    style: const TextStyle(
                        fontSize: 28,
                        color: AppColors.accent,
                        fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(height: 10),
                Text(user?.name ?? '',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700)),
                Text(user?.email ?? '',
                    style: const TextStyle(color: Colors.white70)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _tile(context, Icons.card_giftcard_rounded, 'Refer & Earn',
              const ReferScreen(), AppColors.accent),
          _tile(context, Icons.child_care_rounded, 'My children',
              const ChildrenScreen(), AppColors.tertiary),
          _tile(context, Icons.receipt_long_rounded, 'My orders',
              const MyPaymentsScreen(), AppColors.orange),
          _tile(context, Icons.account_balance_rounded, 'Withdrawals',
              const WithdrawalsScreen(), AppColors.primary),
          _tile(context, Icons.thumb_up_rounded, 'Feedback',
              const FeedbackScreen(), AppColors.pink),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Log out?'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel')),
                    ElevatedButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Log out')),
                  ],
                ),
              );
              if (ok == true && context.mounted) {
                await context.read<AuthProvider>().logout();
                if (context.mounted) {
                  Navigator.of(context)
                      .pushNamedAndRemoveUntil('/login', (_) => false);
                }
              }
            },
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Log out'),
          ),
          const SizedBox(height: 24),
          const Center(
            child: Text('Pragati Path • A Path Towards Excellence',
                style: TextStyle(color: AppColors.muted)),
          ),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, IconData icon, String label, Widget page,
      Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: FunCard(
        onTap: () =>
            Navigator.of(context).push(MaterialPageRoute(builder: (_) => page)),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(label,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}
