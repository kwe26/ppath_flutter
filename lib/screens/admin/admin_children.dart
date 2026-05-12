import 'package:flutter/material.dart';

import '../../api/api_client.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

class AdminChildrenScreen extends StatefulWidget {
  const AdminChildrenScreen({super.key});
  @override
  State<AdminChildrenScreen> createState() => _AdminChildrenScreenState();
}

class _AdminChildrenScreenState extends State<AdminChildrenScreen> {
  late Future<List<Map<String, dynamic>>> _f;
  String? _classFilter;

  @override
  void initState() {
    super.initState();
    _f = _load();
  }

  Future<List<Map<String, dynamic>>> _load() async {
    final r = await ApiClient.get('/admin/children');
    return (r as List)
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  Future<void> _refresh() async {
    setState(() => _f = _load());
    await _f;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('All children')),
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
            final all = snap.data ?? [];
            final classes = <String>{};
            for (final c in all) {
              final cc = c['child_class']?.toString();
              if (cc != null && cc.isNotEmpty) classes.add(cc);
            }
            final sorted = classes.toList()
              ..sort((a, b) =>
                  (int.tryParse(a) ?? 0).compareTo(int.tryParse(b) ?? 0));
            final filtered = _classFilter == null
                ? all
                : all
                    .where(
                        (c) => '${c['child_class'] ?? ''}' == _classFilter)
                    .toList();
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SizedBox(
                  height: 38,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      ChoiceChip(
                        label: Text('All (${all.length})'),
                        selected: _classFilter == null,
                        onSelected: (_) =>
                            setState(() => _classFilter = null),
                      ),
                      const SizedBox(width: 8),
                      for (final c in sorted) ...[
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
                const SizedBox(height: 12),
                if (filtered.isEmpty)
                  const EmptyBox('No children',
                      icon: Icons.child_care_outlined)
                else
                  for (var i = 0; i < filtered.length; i++) ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _row(filtered[i], i),
                    )
                  ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _row(Map<String, dynamic> c, int i) {
    final color = AppColors.funColors[i % AppColors.funColors.length];
    return FunCard(
      color: color.withValues(alpha: 0.12),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(
                '${c['name'] ?? '?'}'.isNotEmpty
                    ? '${c['name']}'[0].toUpperCase()
                    : '?',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${c['name'] ?? '?'}',
                    style:
                        const TextStyle(fontWeight: FontWeight.w700)),
                Text(
                  [
                    if (c['child_class'] != null)
                      'Class ${c['child_class']}',
                    if (c['age'] != null) '${c['age']} yrs',
                    if (c['parent_name'] != null)
                      'Parent: ${c['parent_name']}',
                  ].join(' • '),
                  style:
                      const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
