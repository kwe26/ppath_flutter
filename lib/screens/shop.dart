import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../api/api_client.dart';
import '../models/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'item_detail.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});
  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  late Future<List<ShopItem>> _future;
  String _filter = 'all';

  static const _types = [
    ['all', 'All'],
    ['course', 'Courses'],
    ['material', 'Materials'],
    ['merch', 'Merch'],
    ['other', 'Other'],
  ];

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<ShopItem>> _load() async {
    final res = await ApiClient.get('/items');
    final list = (res as List)
        .whereType<Map>()
        .map((e) => ShopItem.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    return list;
  }

  Future<void> _refresh() async {
    setState(() => _future = _load());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text('Shop'),
        automaticallyImplyLeading: false,
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<ShopItem>>(
          future: _future,
          builder: (c, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return ErrorBox('Could not load shop.', onRetry: _refresh);
            }
            final items = snap.data ?? [];
            final filtered = _filter == 'all'
                ? items
                : items.where((i) => i.itemType == _filter).toList();
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _types.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (c, i) {
                      final t = _types[i];
                      final selected = t[0] == _filter;
                      return ChoiceChip(
                        label: Text(t[1]),
                        selected: selected,
                        onSelected: (_) => setState(() => _filter = t[0]),
                        selectedColor: AppColors.primary.withValues(alpha: 0.2),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                if (filtered.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 60),
                    child: EmptyBox(
                      'No items here yet',
                      icon: Icons.shopping_bag_outlined,
                    ),
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.72,
                        ),
                    itemCount: filtered.length,
                    itemBuilder: (c, i) => _itemCard(filtered[i], i),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _itemCard(ShopItem it, int i) {
    final color = AppColors.funColors[i % AppColors.funColors.length];
    return FunCard(
      padding: EdgeInsets.zero,
      onTap: () => Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => ItemDetailScreen(item: it))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
                child: SizedBox(
                  height: 120,
                  child: it.imageBase64 != null
                      ? appImage(it.imageBase64, fit: BoxFit.cover, height: 120)
                      : Container(
                          color: color.withValues(alpha: 0.22),
                          alignment: Alignment.center,
                          child: Icon(
                            _iconFor(it.itemType),
                            size: 48,
                            color: color,
                          ),
                        ),
                ),
              ),
              if (it.comingSoon)
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Coming soon',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  it.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  NumberFormat.currency(
                    symbol: '₹',
                    decimalDigits: 0,
                  ).format(it.price),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _iconFor(String t) {
    switch (t) {
      case 'course':
        return Icons.menu_book_rounded;
      case 'material':
        return Icons.description_rounded;
      case 'merch':
        return Icons.checkroom_rounded;
      default:
        return Icons.local_offer_rounded;
    }
  }
}
