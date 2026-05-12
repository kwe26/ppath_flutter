import 'package:flutter/material.dart';

import '../../api/api_client.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});
  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  final _upi = TextEditingController();
  final _fee = TextEditingController();
  final _instr = TextEditingController();
  String? _qrB64;

  final _template = TextEditingController();
  final _bonus = TextEditingController();

  bool _loading = true;
  bool _savingUpi = false;
  bool _savingTpl = false;
  bool _savingRef = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        ApiClient.get('/upi-settings').catchError((_) => {}),
        ApiClient.get('/admin/template').catchError((_) => {}),
        ApiClient.get('/admin/referral-settings').catchError((_) => {}),
      ]);
      final upi = results[0] is Map ? results[0] as Map : {};
      _upi.text = upi['upi_id']?.toString() ?? '';
      _fee.text = upi['fee_amount']?.toString() ?? '';
      _instr.text = upi['instructions']?.toString() ?? '';
      _qrB64 = upi['qr_image_base64']?.toString();
      final tpl = results[1] is Map ? results[1] as Map : {};
      _template.text =
          tpl['template']?.toString() ??
          tpl['welcome_template']?.toString() ??
          '';
      final ref = results[2] is Map ? results[2] as Map : {};
      _bonus.text = ref['registration_bonus']?.toString() ?? '';
    } catch (_) {}
    _loading = false;
    if (mounted) setState(() {});
  }

  Future<void> _pickQr() async {
    final b = await pickImageAsBase64(
      imageQuality: 80,
      maxWidth: 1400,
      maxHeight: 1400,
    );
    if (b == null) return;
    setState(() => _qrB64 = b);
  }

  Future<void> _saveUpi() async {
    if (_upi.text.trim().isEmpty) {
      toast(context, 'UPI ID is required');
      return;
    }
    setState(() => _savingUpi = true);
    try {
      await ApiClient.put('/admin/upi-settings', {
        'upi_id': _upi.text.trim(),
        'qr_image_base64': _qrB64,
        'fee_amount': _fee.text.trim().isEmpty
            ? null
            : double.tryParse(_fee.text.trim()),
        'instructions': _instr.text.trim().isEmpty ? null : _instr.text.trim(),
      });
      if (mounted) toast(context, 'UPI saved');
    } catch (e) {
      if (mounted) toast(context, e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _savingUpi = false);
    }
  }

  Future<void> _saveTemplate() async {
    setState(() => _savingTpl = true);
    try {
      await ApiClient.put('/admin/template', {
        'template': _template.text.trim(),
      });
      if (mounted) toast(context, 'Template saved');
    } catch (e) {
      if (mounted) toast(context, e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _savingTpl = false);
    }
  }

  Future<void> _saveRef() async {
    final n = double.tryParse(_bonus.text.trim());
    if (n == null || n < 0) {
      toast(context, 'Enter a valid bonus amount');
      return;
    }
    setState(() => _savingRef = true);
    try {
      await ApiClient.put('/admin/referral-settings', {
        'registration_bonus': n,
      });
      if (mounted) toast(context, 'Referral settings saved');
    } catch (e) {
      if (mounted) toast(context, e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _savingRef = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SectionTitle('UPI payment'),
                FunCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _upi,
                        decoration: const InputDecoration(
                          labelText: 'UPI ID *',
                          prefixIcon: Icon(Icons.qr_code_2_rounded),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _fee,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Default fee (optional)',
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _instr,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Payment instructions',
                        ),
                      ),
                      const SizedBox(height: 12),
                      ImageUploadTile(
                        label: 'UPI QR image',
                        imageData: _qrB64,
                        onPick: _pickQr,
                        onRemove: () => setState(() => _qrB64 = null),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: _savingUpi ? null : _saveUpi,
                        icon: const Icon(Icons.save_rounded),
                        label: const Text('Save UPI'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const SectionTitle('Welcome message template'),
                FunCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _template,
                        maxLines: 6,
                        decoration: const InputDecoration(
                          hintText: 'Welcome to Pragati Path...',
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: _savingTpl ? null : _saveTemplate,
                        icon: const Icon(Icons.save_rounded),
                        label: const Text('Save template'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const SectionTitle('Referral bonus'),
                FunCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _bonus,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Registration bonus (₹)',
                          prefixIcon: Icon(Icons.currency_rupee_rounded),
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: _savingRef ? null : _saveRef,
                        icon: const Icon(Icons.save_rounded),
                        label: const Text('Save bonus'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
