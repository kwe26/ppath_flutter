import 'package:flutter/material.dart';

import '../../api/api_client.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

class AdminNotificationsScreen extends StatefulWidget {
  const AdminNotificationsScreen({super.key});
  @override
  State<AdminNotificationsScreen> createState() =>
      _AdminNotificationsScreenState();
}

class _AdminNotificationsScreenState extends State<AdminNotificationsScreen> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  final _userId = TextEditingController();
  String _recipient = 'all';
  String? _imgB64;
  bool _busy = false;

  List<Map<String, dynamic>> _users = [];
  bool _loadingUsers = false;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => _loadingUsers = true);
    try {
      final r = await ApiClient.get('/admin/users');
      _users = (r as List)
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } catch (_) {}
    if (mounted) setState(() => _loadingUsers = false);
  }

  Future<void> _pickImage() async {
    final b = await pickImageAsBase64(
      imageQuality: 75,
      maxWidth: 1800,
      maxHeight: 1800,
    );
    if (b == null) return;
    setState(() => _imgB64 = b);
  }

  Future<void> _send() async {
    if (_title.text.trim().isEmpty || _body.text.trim().isEmpty) {
      toast(context, 'Title and body are required');
      return;
    }
    if (_recipient == 'user' && _userId.text.trim().isEmpty) {
      toast(context, 'Pick a user');
      return;
    }
    setState(() => _busy = true);
    try {
      await ApiClient.post('/admin/notifications', {
        'title': _title.text.trim(),
        'body': _body.text.trim(),
        'image_base64': _imgB64,
        'recipient': _recipient,
        if (_recipient == 'user') 'user_id': _userId.text.trim(),
      });
      _title.clear();
      _body.clear();
      _userId.clear();
      _imgB64 = null;
      if (mounted) {
        toast(context, 'Sent!');
        setState(() {});
      }
    } catch (e) {
      if (mounted) toast(context, e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Send notice')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'all', label: Text('Everyone')),
              ButtonSegment(value: 'user', label: Text('One user')),
            ],
            selected: {_recipient},
            onSelectionChanged: (s) => setState(() => _recipient = s.first),
          ),
          const SizedBox(height: 12),
          if (_recipient == 'user') ...[
            if (_loadingUsers)
              const Center(child: CircularProgressIndicator())
            else
              DropdownButtonFormField<String>(
                initialValue: _userId.text.isEmpty ? null : _userId.text,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'User'),
                items: _users
                    .map(
                      (u) => DropdownMenuItem<String>(
                        value: '${u['id'] ?? u['_id']}',
                        child: Text(
                          '${u['name'] ?? ''} (${u['email'] ?? ''})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _userId.text = v ?? ''),
              ),
            const SizedBox(height: 8),
          ],
          TextField(
            controller: _title,
            decoration: const InputDecoration(labelText: 'Title *'),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _body,
            maxLines: 5,
            decoration: const InputDecoration(labelText: 'Message *'),
          ),
          const SizedBox(height: 12),
          ImageUploadTile(
            label: 'notice image (optional)',
            imageData: _imgB64,
            onPick: _pickImage,
            onRemove: () => setState(() => _imgB64 = null),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _busy ? null : _send,
            icon: const Icon(Icons.send_rounded),
            label: _busy
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Text('Send notice'),
          ),
        ],
      ),
    );
  }
}
