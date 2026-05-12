import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../api/api_client.dart';
import '../models/models.dart' as m;
import '../theme.dart';
import '../widgets/common.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});
  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  late Future<List<m.Feedback>> _f;
  int _rating = 0;
  final _msg = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _f = _load();
  }

  Future<List<m.Feedback>> _load() async {
    final r = await ApiClient.get('/feedback/me');
    return (r as List)
        .whereType<Map>()
        .map((e) => m.Feedback.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> _refresh() async {
    setState(() => _f = _load());
    await _f;
  }

  Future<void> _submit({required String type}) async {
    if (type == 'rating' && _rating == 0) {
      toast(context, 'Tap stars to rate');
      return;
    }
    if (type == 'suggestion' && _msg.text.trim().isEmpty) {
      toast(context, 'Write your suggestion');
      return;
    }
    setState(() => _busy = true);
    try {
      await ApiClient.post('/feedback', {
        'type': type,
        if (type == 'rating') 'rating': _rating,
        if (_msg.text.trim().isNotEmpty) 'message': _msg.text.trim(),
      });
      _msg.clear();
      _rating = 0;
      if (mounted) toast(context, 'Thanks for your feedback! ⭐');
      _refresh();
    } catch (e) {
      if (mounted) toast(context, e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Feedback')),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            FunCard(
              color: AppColors.secondary.withValues(alpha: 0.18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('How are we doing?',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (i) {
                      final filled = i < _rating;
                      return IconButton(
                        iconSize: 36,
                        onPressed: () => setState(() => _rating = i + 1),
                        icon: Icon(
                            filled ? Icons.star_rounded : Icons.star_outline_rounded,
                            color: AppColors.secondary),
                      );
                    }),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: _busy ? null : () => _submit(type: 'rating'),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.secondary,
                        foregroundColor: AppColors.ink),
                    icon: const Icon(Icons.send_rounded),
                    label: const Text('Submit rating'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            FunCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Got a suggestion?',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _msg,
                    minLines: 3,
                    maxLines: 6,
                    decoration: const InputDecoration(
                        hintText: 'Tell us what you think...'),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton.icon(
                      onPressed:
                          _busy ? null : () => _submit(type: 'suggestion'),
                      icon: const Icon(Icons.send_rounded),
                      label: const Text('Send'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const SectionTitle('My feedback'),
            FutureBuilder<List<m.Feedback>>(
              future: _f,
              builder: (c, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 30),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                final list = snap.data ?? [];
                if (list.isEmpty) {
                  return const EmptyBox('No feedback yet',
                      icon: Icons.thumb_up_off_alt_outlined);
                }
                return Column(
                  children: list
                      .map((f) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _fbCard(f),
                          ))
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _fbCard(m.Feedback f) {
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
                          i < f.rating! ? Icons.star_rounded : Icons.star_outline_rounded,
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
                        color: AppColors.muted, fontSize: 12)),
            ],
          ),
          if (f.message != null && f.message!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(f.message!),
          ],
          if (f.adminReply != null && f.adminReply!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.tertiary.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.support_agent_rounded,
                      color: AppColors.tertiary),
                  const SizedBox(width: 8),
                  Expanded(child: Text(f.adminReply!)),
                ],
              ),
            ),
          ]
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
