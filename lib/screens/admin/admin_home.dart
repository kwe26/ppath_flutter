import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../api/api_client.dart';
import '../../providers/auth_provider.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import 'admin_payments.dart';
import 'admin_withdrawals.dart';
import 'admin_items.dart';
import 'admin_ads.dart';
import 'admin_videos.dart';
import 'admin_attendance.dart';
import 'admin_notifications.dart';
import 'admin_feedback.dart';
import 'admin_users.dart';
import 'admin_children.dart';
import 'admin_settings.dart';
import 'admin_referrals.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});
  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  Future<Map<String, dynamic>>? _statsF;

  @override
  void initState() {
    super.initState();
    _statsF = _loadStats();
  }

  Future<Map<String, dynamic>> _loadStats() async {
    final r = await ApiClient.get('/admin/stats');
    if (r is Map) return Map<String, dynamic>.from(r);
    return {};
  }

  Future<void> _refresh() async {
    setState(() => _statsF = _loadStats());
    await _statsF;
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text('Admin Console'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Log out',
            onPressed: () async {
              await auth.logout();
              if (context.mounted) {
                Navigator.of(
                  context,
                ).pushNamedAndRemoveUntil('/login', (_) => false);
              }
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            FunCard(
              color: AppColors.primary,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hello, ${auth.user?.name ?? 'Admin'} 👋',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "Here's how your centre is doing today.",
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            FutureBuilder<Map<String, dynamic>>(
              future: _statsF,
              builder: (c, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 30),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                final s = snap.data ?? const {};
                return GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  childAspectRatio: 1.5,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  children: [
                    _stat(
                      'Users',
                      s['users'] ?? s['total_users'],
                      Icons.people_alt_rounded,
                      AppColors.primary,
                    ),
                    _stat(
                      'Children',
                      s['children'] ?? s['total_children'],
                      Icons.child_care_rounded,
                      AppColors.tertiary,
                    ),
                    _stat(
                      'Pending payments',
                      s['pending_payments'] ?? s['payments_pending'],
                      Icons.pending_actions_rounded,
                      AppColors.orange,
                    ),
                    _stat(
                      'Revenue (₹)',
                      s['revenue'] ?? s['total_revenue'] ?? s['amount'],
                      Icons.currency_rupee_rounded,
                      AppColors.accent,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            const SectionTitle('Manage'),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.95,
              children: [
                _tile(
                  'Payments',
                  Icons.receipt_long_rounded,
                  AppColors.orange,
                  const AdminPaymentsScreen(),
                ),
                _tile(
                  'Withdrawals',
                  Icons.account_balance_rounded,
                  AppColors.tertiary,
                  const AdminWithdrawalsScreen(),
                ),
                _tile(
                  'Shop items',
                  Icons.storefront_rounded,
                  AppColors.primary,
                  const AdminItemsScreen(),
                ),
                _tile(
                  'Teachers / Ads',
                  Icons.campaign_rounded,
                  AppColors.pink,
                  const AdminAdsScreen(),
                ),
                _tile(
                  'Videos',
                  Icons.play_circle_fill_rounded,
                  AppColors.accent,
                  const AdminVideosScreen(),
                ),
                _tile(
                  'Attendance',
                  Icons.event_available_rounded,
                  AppColors.teal,
                  const AdminAttendanceScreen(),
                ),
                _tile(
                  'Send notice',
                  Icons.notifications_active_rounded,
                  AppColors.secondary,
                  const AdminNotificationsScreen(),
                ),
                _tile(
                  'Feedback',
                  Icons.thumb_up_rounded,
                  AppColors.pink,
                  const AdminFeedbackScreen(),
                ),
                _tile(
                  'Users',
                  Icons.people_alt_rounded,
                  AppColors.primary,
                  const AdminUsersScreen(),
                ),
                _tile(
                  'All children',
                  Icons.groups_2_rounded,
                  AppColors.tertiary,
                  const AdminChildrenScreen(),
                ),
                _tile(
                  'Referrals',
                  Icons.share_rounded,
                  AppColors.accent,
                  const AdminReferralsScreen(),
                ),
                _tile(
                  'Settings',
                  Icons.settings_rounded,
                  AppColors.muted,
                  const AdminSettingsScreen(),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, dynamic value, IconData icon, Color color) {
    return FunCard(
      color: color.withValues(alpha: 0.16),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 28),
          Text(
            '${value ?? 0}',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _tile(String label, IconData icon, Color color, Widget page) {
    return FunCard(
      onTap: () =>
          Navigator.of(context).push(MaterialPageRoute(builder: (_) => page)),
      padding: const EdgeInsets.all(10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
