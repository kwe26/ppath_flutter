import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../providers/auth_provider.dart';
import '../theme.dart';
import '../widgets/common.dart';

class ReferScreen extends StatelessWidget {
  const ReferScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final code = user?.referralCode;
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(title: const Text('Refer & Earn')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FunCard(
            color: AppColors.accent,
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Icon(Icons.card_giftcard_rounded,
                    color: Colors.white, size: 56),
                const SizedBox(height: 12),
                const Text('Invite friends, earn rewards! 🎁',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                const Text(
                  'When a friend joins Pragati Path using your code, '
                  'you both earn wallet credit.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (code == null || code.isEmpty)
            const FunCard(
              child: Padding(
                padding: EdgeInsets.all(8),
                child: Text(
                  'Your referral code is being generated. Please pull to refresh in a moment.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else ...[
            FunCard(
              child: Column(
                children: [
                  const Text('Your code',
                      style: TextStyle(
                          fontSize: 14, color: AppColors.muted)),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: AppColors.secondary, width: 2),
                    ),
                    child: SelectableText(
                      code,
                      style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.4),
                          width: 2),
                    ),
                    child: QrImageView(
                      data: code,
                      size: 200,
                      backgroundColor: Colors.white,
                      eyeStyle: const QrEyeStyle(
                        eyeShape: QrEyeShape.circle,
                        color: AppColors.primary,
                      ),
                      dataModuleStyle: const QrDataModuleStyle(
                        dataModuleShape: QrDataModuleShape.circle,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                      'Show this QR — they scan it on the signup screen',
                      textAlign: TextAlign.center,
                      style:
                          TextStyle(color: AppColors.muted, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: code));
                      toast(context, 'Code copied to clipboard');
                    },
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary),
                    icon: const Icon(Icons.copy_rounded),
                    label: const Text('Copy code'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _share(code, user?.name),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.tertiary),
                    icon: const Icon(Icons.share_rounded),
                    label: const Text('Share'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const SectionTitle('How it works'),
            _step(1, 'Share your code', Icons.share_rounded,
                AppColors.primary),
            _step(2, 'Friend signs up with your code',
                Icons.person_add_alt_1_rounded, AppColors.orange),
            _step(3, 'You both get wallet credit',
                Icons.account_balance_wallet_rounded, AppColors.tertiary),
            _step(4, 'Withdraw to your UPI any time',
                Icons.celebration_rounded, AppColors.pink),
          ],
        ],
      ),
    );
  }

  void _share(String code, String? name) {
    final by = (name == null || name.isEmpty) ? '' : ' by $name';
    final msg = 'Join Pragati Path — A Path Towards Excellence!\n\n'
        'Use my referral code: $code at sign up and we both earn rewards.\n\n'
        'Invitation$by 🎓';
    Share.share(msg, subject: 'Join Pragati Path');
  }

  Widget _step(int n, String text, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: FunCard(
        color: color.withValues(alpha: 0.12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text('$n',
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 16)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(text,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
            Icon(icon, color: color),
          ],
        ),
      ),
    );
  }
}
