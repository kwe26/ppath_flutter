import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../api/api_client.dart';
import '../../models/models.dart' as m;
import '../../theme.dart';
import '../../widgets/common.dart';

class AdminFeedbackScreen extends StatefulWidget {
  const AdminFeedbackScreen({super.key});
  @override
  State<AdminFeedbackScreen> createState() => _AdminFeedbackScreenState();
}

class _AdminFeedbackScreenState extends State<AdminFeedbackScreen> {
  String _type = 'all';
  late Future<List<m.Feedback>> _f;

  static const _filters = [
    ['all', 'All'],
    ['rating', 'Ratings'],
    ['suggestion', 'Suggestions'],
  ];

  @override
  void initState() {
    super.initState();
    _f = _load();
  }

  Future<List<m.Feedback>> _load() async {
    final r = await ApiClient.get('/admin/feedback',
        query: {if (_type != 'all') 'type': _type});
    return (r as List)
        .whereType<Map>()
        .map((e) => m.Feedback.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> _refresh() async {
    setState(() => _f = _load());
    await _f;
  }

  Future<void> _reply(m.Feedback f) async {
    final ctl = TextEditingController(text: f.adminReply ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Reply'),
        content: TextField(
          controller: ctl,
          maxLines: 5,
          decoration: const InputDecoration(hintText: 'Your reply'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Send')),
        ],
      ),
    );
    if (ok != true || ctl.text.trim().isEmpty) return;
    try {
      await ApiClient.post('/admin/feedback/${f.id}/reply', {
        'admin_reply': ctl.text.trim(),
      });
      _refresh();
    } catch (e) {
      if (mounted) toast(context, e.toString().replaceFirst('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Feedback')),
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
                    selected: f[0] == _type,
                    onSelected: (_) => setState(() {
                      _type = f[0];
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
              child: FutureBuilder<List<m.Feedback>>(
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
                    return const EmptyBox('No feedback yet',
                        icon: Icons.thumb_up_off_alt_outlined);
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (c, i) {
                      final f = list[i];
                      return FunCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                if (f.type == 'rating' && f.rating != null)
                                  Row(
                                    children: List.generate(
                                        5,
                                        (i) => Icon(
                                            i < f.rating!
                                                ? Icons.star_rounded
                                                : Icons.star_outline_rounded,
                                            size: 18,
                                            color: AppColors.secondary)),
                                  )
                                else
                                  const Icon(Icons.lightbulb_outline_rounded,
                                      color: AppColors.accent),
                                const Spacer(),
                                if (f.createdAt != null)
                                  Text(_dt(f.createdAt!),
                                      style: const TextStyle(
                                          color: AppColors.muted,
                                          fontSize: 12)),
                              ],
                            ),
                            if (f.message != null && f.message!.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(f.message!),
                            ],
                            if (f.adminReply != null &&
                                f.adminReply!.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppColors.tertiary
                                      .withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    const Icon(Icons.support_agent_rounded,
                                        color: AppColors.tertiary),
                                    const SizedBox(width: 8),
                                    Expanded(child: Text(f.adminReply!)),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                onPressed: () => _reply(f),
                                icon: const Icon(Icons.reply_rounded),
                                label: Text(f.adminReply == null
                                    ? 'Reply'
                                    : 'Edit reply'),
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
  return DateFormat('d MMM y').format(d.toLocal());
}
