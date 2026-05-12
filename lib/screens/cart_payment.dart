import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../api/api_client.dart';
import '../models/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'my_payments.dart';

class CartPaymentScreen extends StatefulWidget {
  final List<ShopItem> items;
  const CartPaymentScreen({super.key, required this.items});

  @override
  State<CartPaymentScreen> createState() => _CartPaymentScreenState();
}

class _CartPaymentScreenState extends State<CartPaymentScreen> {
  final Map<String, int> _qty = {};
  final _utr = TextEditingController();
  final _note = TextEditingController();
  String? _childId;
  String? _screenshotB64;
  late Future<_PayBootstrap> _boot;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    for (final i in widget.items) {
      _qty[i.id] = 1;
    }
    _boot = _loadBootstrap();
  }

  Future<_PayBootstrap> _loadBootstrap() async {
    final results = await Future.wait([
      ApiClient.get('/upi-settings').catchError((_) => {}),
      ApiClient.get('/children/me').catchError((_) => []),
    ]);
    final upi = UpiSettings.fromJson(
      Map<String, dynamic>.from(results[0] is Map ? results[0] as Map : {}),
    );
    final children = (results[1] as List)
        .whereType<Map>()
        .map((e) => Child.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    return _PayBootstrap(upi: upi, children: children);
  }

  double get _total =>
      widget.items.fold<double>(0, (a, b) => a + b.price * (_qty[b.id] ?? 1));

  Future<void> _pickScreenshot() async {
    final picker = ImagePicker();
    final f = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (f == null) return;
    final bytes = await f.readAsBytes();
    setState(() {
      _screenshotB64 = base64Encode(bytes);
    });
  }

  Future<void> _submit() async {
    if (_screenshotB64 == null) {
      toast(context, 'Please attach the payment screenshot');
      return;
    }
    setState(() => _busy = true);
    try {
      await ApiClient.post('/payments', {
        'items': widget.items
            .map((i) => {'item_id': i.id, 'qty': _qty[i.id] ?? 1})
            .toList(),
        if (_childId != null) 'child_id': _childId,
        if (_utr.text.trim().isNotEmpty) 'utr': _utr.text.trim(),
        if (_note.text.trim().isNotEmpty) 'note': _note.text.trim(),
        'screenshot_base64': _screenshotB64,
      });
      if (!mounted) return;
      toast(context, 'Submitted! We\'ll review and confirm shortly.');
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MyPaymentsScreen()),
      );
    } catch (e) {
      if (!mounted) return;
      toast(context, e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: FutureBuilder<_PayBootstrap>(
        future: _boot,
        builder: (c, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return ErrorBox(
              'Could not load checkout',
              onRetry: () => setState(() => _boot = _loadBootstrap()),
            );
          }
          final d = snap.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const SectionTitle('Items'),
              for (final it in widget.items) _itemRow(it, fmt),
              const SizedBox(height: 12),
              if (d.children.isNotEmpty) ...[
                const SectionTitle('For which child?'),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('—'),
                      selected: _childId == null,
                      onSelected: (_) => setState(() => _childId = null),
                    ),
                    for (final ch in d.children)
                      ChoiceChip(
                        label: Text(ch.name),
                        selected: _childId == ch.id,
                        onSelected: (_) => setState(() => _childId = ch.id),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
              FunCard(
                color: AppColors.tertiary.withValues(alpha: 0.18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total payable',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          fmt.format(_total),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.tertiary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const SectionTitle('Pay via UPI'),
              FunCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (d.upi.upiId != null)
                      Row(
                        children: [
                          const Icon(
                            Icons.qr_code_2_rounded,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: SelectableText(
                              d.upi.upiId!,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (d.upi.upiId != null)
                            TextButton.icon(
                              onPressed: () => _openUpi(d.upi.upiId!),
                              icon: const Icon(Icons.open_in_new_rounded),
                              label: const Text('Open'),
                            ),
                        ],
                      ),
                    if (d.upi.qrImageBase64 != null) ...[
                      const SizedBox(height: 12),
                      Center(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: appImage(
                            d.upi.qrImageBase64,
                            width: 180,
                            height: 180,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ],
                    if (d.upi.instructions != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        d.upi.instructions!,
                        style: const TextStyle(color: AppColors.muted),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _utr,
                decoration: const InputDecoration(
                  labelText: 'UPI / UTR reference (optional)',
                  prefixIcon: Icon(Icons.confirmation_number_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _note,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
              ),
              const SizedBox(height: 16),
              FunCard(
                onTap: _pickScreenshot,
                color: AppColors.secondary.withValues(alpha: 0.18),
                child: Row(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: _screenshotB64 != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: appImage(
                                _screenshotB64,
                                fit: BoxFit.cover,
                              ),
                            )
                          : const Icon(
                              Icons.upload_rounded,
                              color: AppColors.orange,
                              size: 32,
                            ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _screenshotB64 == null
                            ? 'Tap to upload payment screenshot *'
                            : 'Screenshot attached. Tap to change.',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _busy ? null : _submit,
                child: _busy
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text('Submit payment'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _openUpi(String upiId) {
    final uri = Uri.parse(
      'upi://pay?pa=$upiId&am=${_total.toStringAsFixed(0)}'
      '&cu=INR&tn=Pragati%20Path',
    );
    launchUrl(uri, mode: LaunchMode.externalApplication).catchError((_) {
      toast(context, 'No UPI app found');
      return false;
    });
  }

  Widget _itemRow(ShopItem it, NumberFormat fmt) {
    final qty = _qty[it.id] ?? 1;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: FunCard(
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
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    fmt.format(it.price),
                    style: const TextStyle(color: AppColors.muted),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: qty > 1
                  ? () => setState(() => _qty[it.id] = qty - 1)
                  : null,
              icon: const Icon(Icons.remove_circle_outline),
            ),
            Text('$qty', style: const TextStyle(fontWeight: FontWeight.w700)),
            IconButton(
              onPressed: () => setState(() => _qty[it.id] = qty + 1),
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
      ),
    );
  }
}

class _PayBootstrap {
  final UpiSettings upi;
  final List<Child> children;
  _PayBootstrap({required this.upi, required this.children});
}
