import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../api/api_client.dart';
import '../../models/models.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

class AdminItemsScreen extends StatefulWidget {
  const AdminItemsScreen({super.key});
  @override
  State<AdminItemsScreen> createState() => _AdminItemsScreenState();
}

class _AdminItemsScreenState extends State<AdminItemsScreen> {
  late Future<List<ShopItem>> _f;

  @override
  void initState() {
    super.initState();
    _f = _load();
  }

  Future<List<ShopItem>> _load() async {
    final r = await ApiClient.get('/admin/items');
    return (r as List)
        .whereType<Map>()
        .map((e) => ShopItem.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> _refresh() async {
    setState(() => _f = _load());
    await _f;
  }

  Future<void> _form({ShopItem? existing}) async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: _ItemForm(existing: existing),
      ),
    );
    if (ok == true) _refresh();
  }

  Future<void> _delete(ShopItem it) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Delete "${it.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ApiClient.delete('/admin/items/${it.id}');
      _refresh();
    } catch (e) {
      if (mounted) toast(context, e.toString().replaceFirst('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    return Scaffold(
      appBar: AppBar(title: const Text('Shop items')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _form(),
        icon: const Icon(Icons.add),
        label: const Text('New item'),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<ShopItem>>(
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
              return const EmptyBox(
                'No items yet',
                icon: Icons.storefront_outlined,
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (c, i) {
                final it = list[i];
                return FunCard(
                  onTap: () => _form(existing: it),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          width: 56,
                          height: 56,
                          child: appImage(it.imageBase64),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              it.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${fmt.format(it.price)} • ${it.itemType}',
                              style: const TextStyle(
                                color: AppColors.muted,
                                fontSize: 12,
                              ),
                            ),
                            if (!it.active || it.comingSoon)
                              Wrap(
                                spacing: 4,
                                children: [
                                  if (!it.active)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.muted.withValues(
                                          alpha: 0.18,
                                        ),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: const Text(
                                        'Hidden',
                                        style: TextStyle(fontSize: 10),
                                      ),
                                    ),
                                  if (it.comingSoon)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.accent.withValues(
                                          alpha: 0.18,
                                        ),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: const Text(
                                        'Coming soon',
                                        style: TextStyle(fontSize: 10),
                                      ),
                                    ),
                                ],
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => _delete(it),
                        icon: const Icon(
                          Icons.delete_outline,
                          color: AppColors.muted,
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

class _ItemForm extends StatefulWidget {
  final ShopItem? existing;
  const _ItemForm({this.existing});
  @override
  State<_ItemForm> createState() => _ItemFormState();
}

class _ItemFormState extends State<_ItemForm> {
  late final TextEditingController _name;
  late final TextEditingController _desc;
  late final TextEditingController _price;
  late final TextEditingController _commission;
  late final TextEditingController _sampleUrl;
  String _type = 'other';
  bool _active = true;
  bool _comingSoon = false;
  String? _imgB64;
  String? _sampleB64;
  bool _busy = false;

  static const _types = ['course', 'material', 'merch', 'other'];

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _name = TextEditingController(text: e?.name ?? '');
    _desc = TextEditingController(text: e?.description ?? '');
    _price = TextEditingController(text: e?.price.toString() ?? '');
    _commission = TextEditingController(text: e?.commission.toString() ?? '0');
    _sampleUrl = TextEditingController(text: e?.sampleUrl ?? '');
    _type = e?.itemType ?? 'other';
    _active = e?.active ?? true;
    _comingSoon = e?.comingSoon ?? false;
    _imgB64 = e?.imageBase64;
    _sampleB64 = e?.sampleImageBase64;
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty || _price.text.trim().isEmpty) {
      toast(context, 'Name and price are required');
      return;
    }
    setState(() => _busy = true);
    try {
      final body = {
        'name': _name.text.trim(),
        'description': _desc.text.trim().isEmpty ? null : _desc.text.trim(),
        'price': double.tryParse(_price.text.trim()) ?? 0,
        'item_type': _type,
        'image_base64': _imgB64,
        'active': _active,
        'commission': double.tryParse(_commission.text.trim()) ?? 0,
        'sample_url': _sampleUrl.text.trim().isEmpty
            ? null
            : _sampleUrl.text.trim(),
        'sample_image_base64': _sampleB64,
        'coming_soon': _comingSoon,
      };
      if (widget.existing == null) {
        await ApiClient.post('/admin/items', body);
      } else {
        await ApiClient.put('/admin/items/${widget.existing!.id}', body);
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
    return SafeArea(
      child: SingleChildScrollView(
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
            Text(
              widget.existing == null ? 'New item' : 'Edit item',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            ImageUploadTile(
              label: 'Item image',
              imageData: _imgB64,
              onPick: () async {
                final b = await pickImageAsBase64(
                  imageQuality: 75,
                  maxWidth: 1600,
                  maxHeight: 1600,
                );
                if (b != null) setState(() => _imgB64 = b);
              },
              onRemove: () => setState(() => _imgB64 = null),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Name *'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _desc,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _price,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Price *'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _commission,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Commission'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Type'),
              items: _types
                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                  .toList(),
              onChanged: (v) => setState(() => _type = v ?? 'other'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _sampleUrl,
              decoration: const InputDecoration(
                labelText: 'Sample URL (optional)',
              ),
            ),
            const SizedBox(height: 8),
            ImageUploadTile(
              label: 'Sample paper image',
              imageData: _sampleB64,
              onPick: () async {
                final b = await pickImageAsBase64(
                  imageQuality: 75,
                  maxWidth: 1600,
                  maxHeight: 1600,
                );
                if (b != null) setState(() => _sampleB64 = b);
              },
              onRemove: () => setState(() => _sampleB64 = null),
            ),
            SwitchListTile(
              value: _active,
              onChanged: (v) => setState(() => _active = v),
              title: const Text('Active (visible in shop)'),
            ),
            SwitchListTile(
              value: _comingSoon,
              onChanged: (v) => setState(() => _comingSoon = v),
              title: const Text('Coming soon'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _busy ? null : _save,
              child: _busy
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
