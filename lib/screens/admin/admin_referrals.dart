import 'package:flutter/material.dart';

import '../../api/api_client.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

class AdminReferralsScreen extends StatefulWidget {
  const AdminReferralsScreen({super.key});
  @override
  State<AdminReferralsScreen> createState() => _AdminReferralsScreenState();
}

class _AdminReferralsScreenState extends State<AdminReferralsScreen> {
  late Future<List<Map<String, dynamic>>> _f;

  @override
  void initState() {
    super.initState();
    _f = _load();
  }

  Future<List<Map<String, dynamic>>> _load() async {
    final r = await ApiClient.get('/admin/referrals');
    if (r is List) {
      return r
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    return [];
  }

  Future<void> _refresh() async {
    setState(() => _f = _load());
    await _f;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Referrals')),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<Map<String, dynamic>>>(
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
              return const EmptyBox('No referrals yet',
                  icon: Icons.share_outlined);
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (c, i) {
                final r = list[i];
                return FunCard(
                  child: Row(
                    children: [
                      const Icon(Icons.share_rounded,
                          color: AppColors.accent),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                'Referrer: ${r['referrer_name'] ?? r['referrer_email'] ?? r['referrer_id'] ?? '—'}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                            Text(
                              'Joined: ${r['referee_name'] ?? r['referee_email'] ?? r['referee_id'] ?? '—'}',
                              style: const TextStyle(color: AppColors.muted),
                            ),
                            if (r['bonus'] != null)
                              Text('Bonus: ₹${r['bonus']}',
                                  style: const TextStyle(
                                      color: AppColors.tertiary,
                                      fontWeight: FontWeight.w700)),
                          ],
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
    );
  }
}
