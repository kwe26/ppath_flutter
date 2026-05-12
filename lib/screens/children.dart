import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../models/models.dart';
import '../theme.dart';
import '../widgets/common.dart';

class ChildrenScreen extends StatefulWidget {
  const ChildrenScreen({super.key});
  @override
  State<ChildrenScreen> createState() => _ChildrenScreenState();
}

class _ChildrenScreenState extends State<ChildrenScreen> {
  late Future<List<Child>> _f;

  @override
  void initState() {
    super.initState();
    _f = _load();
  }

  Future<List<Child>> _load() async {
    final r = await ApiClient.get('/children/me');
    return (r as List)
        .whereType<Map>()
        .map((e) => Child.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> _refresh() async {
    setState(() => _f = _load());
    await _f;
  }

  Future<void> _showForm({Child? existing}) async {
    final res = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom),
        child: _ChildForm(existing: existing),
      ),
    );
    if (res == true) _refresh();
  }

  Future<void> _delete(Child c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Remove ${c.name}?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Remove')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ApiClient.delete('/children/${c.id}');
      _refresh();
    } catch (e) {
      if (mounted) toast(context, e.toString().replaceFirst('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My children')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add child'),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<Child>>(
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
              return const EmptyBox('No children added yet',
                  icon: Icons.child_care_outlined);
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (c, i) {
                final ch = list[i];
                final color =
                    AppColors.funColors[i % AppColors.funColors.length];
                return FunCard(
                  color: color.withValues(alpha: 0.14),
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
                            ch.name.isNotEmpty
                                ? ch.name[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 18)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(ch.name,
                                style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700)),
                            Text(
                                [
                                  if (ch.childClass != null)
                                    'Class ${ch.childClass}',
                                  if (ch.age != null) '${ch.age} yrs',
                                ].join(' • '),
                                style: const TextStyle(
                                    color: AppColors.muted)),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => _showForm(existing: ch),
                        icon: const Icon(Icons.edit_outlined),
                      ),
                      IconButton(
                        onPressed: () => _delete(ch),
                        icon: const Icon(Icons.delete_outline,
                            color: AppColors.muted),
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

class _ChildForm extends StatefulWidget {
  final Child? existing;
  const _ChildForm({this.existing});

  @override
  State<_ChildForm> createState() => _ChildFormState();
}

class _ChildFormState extends State<_ChildForm> {
  late final TextEditingController _name;
  late final TextEditingController _age;
  String? _class;
  bool _busy = false;

  static const _classes = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '10'];

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.existing?.name ?? '');
    _age =
        TextEditingController(text: widget.existing?.age?.toString() ?? '');
    _class = widget.existing?.childClass;
  }

  Future<void> _submit() async {
    if (_name.text.trim().isEmpty) {
      toast(context, 'Name is required');
      return;
    }
    setState(() => _busy = true);
    try {
      final body = {
        'name': _name.text.trim(),
        if (_age.text.trim().isNotEmpty) 'age': int.tryParse(_age.text.trim()),
        if (_class != null) 'child_class': _class,
      };
      if (widget.existing == null) {
        await ApiClient.post('/children', body);
      } else {
        await ApiClient.put('/children/${widget.existing!.id}', body);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) toast(context, e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.black12,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(widget.existing == null ? 'Add child' : 'Edit child',
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          TextField(
              controller: _name,
              decoration:
                  const InputDecoration(labelText: "Child's name *")),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                    controller: _age,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Age')),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _class,
                  decoration: const InputDecoration(labelText: 'Class'),
                  items: _classes
                      .map((c) =>
                          DropdownMenuItem(value: c, child: Text('Class $c')))
                      .toList(),
                  onChanged: (v) => setState(() => _class = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _busy ? null : _submit,
            child: _busy
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2),
                  )
                : Text(widget.existing == null ? 'Add' : 'Save'),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
