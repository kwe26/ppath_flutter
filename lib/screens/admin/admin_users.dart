import 'package:flutter/material.dart';

import '../../api/api_client.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});
  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  late Future<List<Map<String, dynamic>>> _f;
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _f = _load();
  }

  Future<List<Map<String, dynamic>>> _load() async {
    final r = await ApiClient.get('/admin/users');
    return (r as List)
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  Future<void> _refresh() async {
    setState(() => _f = _load());
    await _f;
  }

  Future<void> _reset(Map<String, dynamic> u) async {
    final ctl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Reset password — ${u['name'] ?? ''}'),
        content: TextField(
          controller: ctl,
          obscureText: true,
          decoration: const InputDecoration(
              labelText: 'New password (leave empty to auto-generate)'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Reset')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      final r = await ApiClient.post(
          '/admin/users/${u['id'] ?? u['_id']}/reset-password', {
        if (ctl.text.isNotEmpty) 'new_password': ctl.text,
      });
      if (mounted) {
        final gen = r is Map ? (r['new_password'] ?? r['password']) : null;
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Password reset'),
            content: Text(gen != null
                ? 'New password: $gen\n\nPlease share it with the user.'
                : 'Password updated.'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('OK')),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) toast(context, e.toString().replaceFirst('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Users')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Search by name or email',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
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
                  final q = _search.text.toLowerCase().trim();
                  final list = (snap.data ?? []).where((u) {
                    if (q.isEmpty) return true;
                    return ('${u['name'] ?? ''}'.toLowerCase().contains(q) ||
                        '${u['email'] ?? ''}'.toLowerCase().contains(q));
                  }).toList();
                  if (list.isEmpty) {
                    return const EmptyBox('No users',
                        icon: Icons.people_alt_outlined);
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (c, i) {
                      final u = list[i];
                      final name = '${u['name'] ?? '?'}';
                      final role = '${u['role'] ?? 'parent'}';
                      return FunCard(
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor:
                                  AppColors.primary.withValues(alpha: 0.18),
                              child: Text(
                                  name.isNotEmpty
                                      ? name[0].toUpperCase()
                                      : '?',
                                  style: const TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w800)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w700)),
                                      ),
                                      if (role == 'admin')
                                        Container(
                                          padding:
                                              const EdgeInsets.symmetric(
                                                  horizontal: 6,
                                                  vertical: 2),
                                          decoration: BoxDecoration(
                                            color: AppColors.accent
                                                .withValues(alpha: 0.2),
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: const Text('ADMIN',
                                              style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight:
                                                      FontWeight.w800,
                                                  color: AppColors.accent)),
                                        ),
                                    ],
                                  ),
                                  Text('${u['email'] ?? ''}',
                                      style: const TextStyle(
                                          color: AppColors.muted,
                                          fontSize: 12)),
                                  if (u['phone'] != null)
                                    Text('${u['phone']}',
                                        style: const TextStyle(
                                            color: AppColors.muted,
                                            fontSize: 12)),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Reset password',
                              onPressed: () => _reset(u),
                              icon: const Icon(Icons.lock_reset_rounded),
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
