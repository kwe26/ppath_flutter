import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'cart_payment.dart';

class ItemDetailScreen extends StatelessWidget {
  final ShopItem item;
  const ItemDetailScreen({super.key, required this.item});

  bool get _hasSample =>
      (item.sampleUrl != null && item.sampleUrl!.isNotEmpty) ||
      (item.sampleImageBase64 != null && item.sampleImageBase64!.isNotEmpty);

  @override
  Widget build(BuildContext context) {
    final price = NumberFormat.currency(
      symbol: '₹',
      decimalDigits: 0,
    ).format(item.price);
    return Scaffold(
      appBar: AppBar(title: Text(item.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 220,
              width: double.infinity,
              child: item.imageBase64 != null
                  ? appImage(item.imageBase64, fit: BoxFit.cover)
                  : Container(
                      color: AppColors.primary.withValues(alpha: 0.18),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.local_offer_rounded,
                        size: 64,
                        color: AppColors.primary,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            item.name,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            price,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 12),
          if (item.description != null && item.description!.isNotEmpty)
            Text(item.description!),
          if (_hasSample) ...[
            const SizedBox(height: 20),
            FunCard(
              color: AppColors.secondary.withValues(alpha: 0.18),
              onTap: () => _openSample(context),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.secondary,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.description_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'View sample paper',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          "Take a peek before you buy. No charge to look! 👀",
                          style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: item.comingSoon
                ? null
                : () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => CartPaymentScreen(items: [item]),
                    ),
                  ),
            icon: const Icon(Icons.shopping_cart_checkout_rounded),
            label: Text(item.comingSoon ? 'Coming soon' : 'Buy now'),
          ),
        ],
      ),
    );
  }

  void _openSample(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => _SampleViewer(item: item)));
  }
}

class _SampleViewer extends StatelessWidget {
  final ShopItem item;
  const _SampleViewer({required this.item});

  @override
  Widget build(BuildContext context) {
    final hasImage =
        item.sampleImageBase64 != null && item.sampleImageBase64!.isNotEmpty;
    final hasUrl = item.sampleUrl != null && item.sampleUrl!.isNotEmpty;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sample paper'),
        actions: [
          if (hasUrl)
            IconButton(
              tooltip: 'Open in browser',
              icon: const Icon(Icons.open_in_new_rounded),
              onPressed: () => launchUrl(
                Uri.parse(item.sampleUrl!),
                mode: LaunchMode.externalApplication,
              ),
            ),
        ],
      ),
      body: hasImage
          ? InteractiveViewer(
              minScale: 1,
              maxScale: 5,
              child: Center(
                child: appImage(item.sampleImageBase64, fit: BoxFit.contain),
              ),
            )
          : Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.description_rounded,
                      size: 64,
                      color: AppColors.secondary,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'The sample is available online.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 16),
                    if (hasUrl)
                      ElevatedButton.icon(
                        onPressed: () => launchUrl(
                          Uri.parse(item.sampleUrl!),
                          mode: LaunchMode.externalApplication,
                        ),
                        icon: const Icon(Icons.open_in_new_rounded),
                        label: const Text('Open sample'),
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}
