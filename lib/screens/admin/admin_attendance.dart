import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../api/api_client.dart';
import '../../models/models.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

class AdminAttendanceScreen extends StatefulWidget {
  const AdminAttendanceScreen({super.key});
  @override
  State<AdminAttendanceScreen> createState() => _AdminAttendanceScreenState();
}

class _AdminAttendanceScreenState extends State<AdminAttendanceScreen> {
  List<Map<String, dynamic>> _children = [];
  String? _classFilter;
  DateTime _date = DateTime.now();
  final Map<String, String> _marks = {}; // childId -> present/absent/leave
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final r = await ApiClient.get('/admin/children');
      final list = (r as List).whereType<Map>().toList();
      _children = list.map((e) => Map<String, dynamic>.from(e)).toList();
      _loading = false;
      if (mounted) setState(() {});
    } catch (e) {
      _loading = false;
      if (mounted) {
        toast(context, e.toString().replaceFirst('Exception: ', ''));
        setState(() {});
      }
    }
  }

  List<Map<String, dynamic>> get _filtered {
    if (_classFilter == null) return _children;
    return _children
        .where((c) => '${c['child_class'] ?? ''}' == _classFilter)
        .toList();
  }

  List<String> get _classes {
    final s = <String>{};
    for (final c in _children) {
      final cc = c['child_class']?.toString();
      if (cc != null && cc.isNotEmpty) s.add(cc);
    }
    final l = s.toList()..sort((a, b) => int.tryParse(a)?.compareTo(int.tryParse(b) ?? 0) ?? 0);
    return l;
  }

  Future<void> _save() async {
    if (_marks.isEmpty) {
      toast(context, 'Mark at least one child first');
      return;
    }
    setState(() => _saving = true);
    final dateStr = DateFormat('yyyy-MM-dd').format(_date);
    var ok = 0, fail = 0;
    for (final entry in _marks.entries) {
      try {
        await ApiClient.post('/admin/attendance', {
          'child_id': entry.key,
          'date': dateStr,
          'status': entry.value,
        });
        ok++;
      } catch (_) {
        fail++;
      }
    }
    if (mounted) {
      toast(context, 'Saved $ok ${fail > 0 ? '($fail failed)' : ''}');
      _marks.clear();
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mark attendance')),
      floatingActionButton: _marks.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : const Icon(Icons.save_rounded),
              label: Text('Save ${_marks.length}'),
            ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final d = await showDatePicker(
                              context: context,
                              initialDate: _date,
                              firstDate: DateTime(2020),
                              lastDate: DateTime.now(),
                            );
                            if (d != null) setState(() => _date = d);
                          },
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Date',
                              prefixIcon:
                                  Icon(Icons.calendar_today_rounded),
                            ),
                            child: Text(
                                DateFormat('EEE, d MMM y').format(_date)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (_classes.isNotEmpty)
                  SizedBox(
                    height: 38,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding:
                          const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        ChoiceChip(
                          label: const Text('All'),
                          selected: _classFilter == null,
                          onSelected: (_) =>
                              setState(() => _classFilter = null),
                        ),
                        const SizedBox(width: 8),
                        for (final c in _classes) ...[
                          ChoiceChip(
                            label: Text('Class $c'),
                            selected: _classFilter == c,
                            onSelected: (_) =>
                                setState(() => _classFilter = c),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  ),
                Expanded(
                  child: _filtered.isEmpty
                      ? const EmptyBox('No children found',
                          icon: Icons.child_care_outlined)
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: _filtered.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 8),
                          itemBuilder: (c, i) {
                            final ch = _filtered[i];
                            final id = '${ch['id'] ?? ch['_id']}';
                            final mark = _marks[id];
                            return FunCard(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                      '${ch['name'] ?? '?'} ${ch['child_class'] != null ? '• Class ${ch['child_class']}' : ''}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700)),
                                  if (ch['parent_name'] != null)
                                    Text('Parent: ${ch['parent_name']}',
                                        style: const TextStyle(
                                            color: AppColors.muted,
                                            fontSize: 12)),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _statBtn(id, 'present',
                                            'Present', AppColors.tertiary,
                                            selected: mark == 'present'),
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: _statBtn(id, 'leave', 'Leave',
                                            AppColors.accent,
                                            selected: mark == 'leave'),
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: _statBtn(id, 'absent',
                                            'Absent', AppColors.muted,
                                            selected: mark == 'absent'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _statBtn(String childId, String status, String label, Color color,
      {required bool selected}) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => setState(() => _marks[childId] = status),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: selected ? color : color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: Text(label,
            style: TextStyle(
                color: selected ? Colors.white : color,
                fontWeight: FontWeight.w800)),
      ),
    );
  }
}
