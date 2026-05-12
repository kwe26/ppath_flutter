import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../api/api_client.dart';
import '../models/models.dart';
import '../theme.dart';
import '../widgets/common.dart';

class AttendanceScreen extends StatefulWidget {
  final String? initialChildId;
  const AttendanceScreen({super.key, this.initialChildId});
  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  List<Child> _children = [];
  String? _selected;
  Future<List<AttendanceRecord>>? _f;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    try {
      final r = await ApiClient.get('/children/me');
      _children = (r as List)
          .whereType<Map>()
          .map((e) => Child.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      _selected = widget.initialChildId ??
          (_children.isNotEmpty ? _children.first.id : null);
      _loading = false;
      if (_selected != null) _load();
      if (mounted) setState(() {});
    } catch (e) {
      _loading = false;
      if (mounted) setState(() {});
    }
  }

  void _load() {
    if (_selected == null) return;
    _f = ApiClient.get('/attendance/me', query: {'child_id': _selected})
        .then((r) => (r as List)
            .whereType<Map>()
            .map((e) =>
                AttendanceRecord.fromJson(Map<String, dynamic>.from(e)))
            .toList());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Attendance')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _children.isEmpty
              ? const EmptyBox('Add a child to view attendance',
                  icon: Icons.child_care_outlined)
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: SizedBox(
                        height: 40,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _children.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 8),
                          itemBuilder: (c, i) {
                            final ch = _children[i];
                            final selected = ch.id == _selected;
                            return ChoiceChip(
                              label: Text(ch.name),
                              selected: selected,
                              onSelected: (_) => setState(() {
                                _selected = ch.id;
                                _load();
                              }),
                              selectedColor: AppColors.primary
                                  .withValues(alpha: 0.18),
                            );
                          },
                        ),
                      ),
                    ),
                    Expanded(
                      child: FutureBuilder<List<AttendanceRecord>>(
                        future: _f,
                        builder: (c, snap) {
                          if (snap.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                                child: CircularProgressIndicator());
                          }
                          if (snap.hasError) {
                            return ErrorBox('Could not load',
                                onRetry: () => setState(_load));
                          }
                          final list = snap.data ?? [];
                          if (list.isEmpty) {
                            return const EmptyBox(
                                'No attendance records yet',
                                icon: Icons.event_available_outlined);
                          }
                          final summary = _summary(list);
                          return ListView(
                            padding: const EdgeInsets.all(16),
                            children: [
                              _summaryRow(summary),
                              const SizedBox(height: 16),
                              for (final rec in list) ...[
                                _row(rec),
                                const SizedBox(height: 8),
                              ]
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _summaryRow(Map<String, int> s) {
    Widget tile(String label, int n, Color c, IconData ic) => Expanded(
          child: FunCard(
            color: c.withValues(alpha: 0.16),
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
            child: Column(
              children: [
                Icon(ic, color: c),
                const SizedBox(height: 6),
                Text('$n',
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: c)),
                Text(label,
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        );
    return Row(
      children: [
        tile('Present', s['present'] ?? 0, AppColors.tertiary,
            Icons.check_circle_outline),
        const SizedBox(width: 8),
        tile('Absent', s['absent'] ?? 0, AppColors.muted,
            Icons.highlight_off),
        const SizedBox(width: 8),
        tile('Leave', s['leave'] ?? 0, AppColors.accent,
            Icons.event_busy_outlined),
      ],
    );
  }

  Map<String, int> _summary(List<AttendanceRecord> recs) {
    final m = <String, int>{};
    for (final r in recs) {
      m[r.status] = (m[r.status] ?? 0) + 1;
    }
    return m;
  }

  Widget _row(AttendanceRecord r) {
    return FunCard(
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.calendar_today_rounded,
                color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_fmt(r.date),
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                if (r.note != null && r.note!.isNotEmpty)
                  Text(r.note!,
                      style: const TextStyle(
                          color: AppColors.muted, fontSize: 12)),
              ],
            ),
          ),
          StatusChip(r.status),
        ],
      ),
    );
  }

  String _fmt(String d) {
    final dt = DateTime.tryParse(d);
    if (dt == null) return d;
    return DateFormat('EEE, d MMM y').format(dt);
  }
}
