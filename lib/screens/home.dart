import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api/api_client.dart';
import '../models/models.dart';
import '../providers/auth_provider.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'children.dart';
import 'attendance.dart';
import 'videos.dart';
import 'feedback.dart';
import 'my_payments.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<_HomeData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_HomeData> _load() async {
    final results = await Future.wait([
      ApiClient.get('/children/me').catchError((_) => []),
      ApiClient.get('/ads').catchError((_) => []),
    ]);
    final children = (results[0] as List)
        .whereType<Map>()
        .map((e) => Child.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    final ads = (results[1] as List)
        .whereType<Map>()
        .map((e) => Ad.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    return _HomeData(children: children, ads: ads);
  }

  Future<void> _refresh() async {
    setState(() => _future = _load());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 112),
        children: [
          _greeting(user?.name ?? 'friend'),
          const SizedBox(height: 16),
          FutureBuilder<_HomeData>(
            future: _future,
            builder: (c, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (snap.hasError) {
                return ErrorBox(
                  'Could not load. Pull to retry.',
                  onRetry: _refresh,
                );
              }
              final d = snap.data!;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (d.ads.isNotEmpty) ...[
                    const SectionTitle('Meet our teachers'),
                    _adsCarousel(d.ads),
                    const SizedBox(height: 16),
                  ],
                  const SectionTitle('Quick actions'),
                  _quickActions(),
                  const SizedBox(height: 16),
                  SectionTitle(
                    'My children',
                    action: 'Manage',
                    onAction: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ChildrenScreen()),
                    ),
                  ),
                  if (d.children.isEmpty)
                    FunCard(
                      color: AppColors.teal.withValues(alpha: 0.18),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.child_care_rounded,
                            color: AppColors.teal,
                            size: 36,
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text('Add your child to get started'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const ChildrenScreen(),
                              ),
                            ),
                            child: const Text('Add'),
                          ),
                        ],
                      ),
                    )
                  else
                    Column(
                      children: [
                        for (var i = 0; i < d.children.length; i++) ...[
                          _childCard(d.children[i], i),
                          if (i != d.children.length - 1)
                            const SizedBox(height: 8),
                        ],
                      ],
                    ),
                  const SizedBox(height: 24),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _greeting(String name) {
    return FunCard(
      color: AppColors.primary,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: Colors.white,
            radius: 26,
            child: Icon(
              Icons.waving_hand_rounded,
              color: AppColors.orange,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hi, $name!',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Ready to learn something new today?',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickActions() {
    final actions = [
      _QA(
        'Attendance',
        Icons.event_available_rounded,
        AppColors.tertiary,
        () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const AttendanceScreen())),
      ),
      _QA(
        'Classes',
        Icons.play_circle_fill_rounded,
        AppColors.accent,
        () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const VideosScreen())),
      ),
      _QA(
        'My orders',
        Icons.receipt_long_rounded,
        AppColors.orange,
        () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const MyPaymentsScreen())),
      ),
      _QA(
        'Feedback',
        Icons.thumb_up_rounded,
        AppColors.pink,
        () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const FeedbackScreen())),
      ),
    ];
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      children: actions.map(_actionTile).toList(),
    );
  }

  Widget _actionTile(_QA a) {
    return FunCard(
      onTap: a.onTap,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: a.color.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(a.icon, color: a.color),
          ),
          const SizedBox(height: 6),
          Text(
            a.label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _adsCarousel(List<Ad> ads) {
    return SizedBox(
      height: 200,
      child: PageView.builder(
        controller: PageController(viewportFraction: 0.78),
        itemCount: ads.length,
        itemBuilder: (c, i) {
          final ad = ads[i];
          final color = AppColors.funColors[i % AppColors.funColors.length];
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FunCard(
              color: color.withValues(alpha: 0.18),
              padding: EdgeInsets.zero,
              onTap: () => _showTeacherDetail(ad, color),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(20),
                          ),
                          child: SizedBox(
                            width: double.infinity,
                            child: ad.imageBase64 != null
                                ? appImage(ad.imageBase64, fit: BoxFit.cover)
                                : Container(
                                    color: color.withValues(alpha: 0.3),
                                    alignment: Alignment.center,
                                    child: const Icon(
                                      Icons.school_rounded,
                                      size: 64,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                        Positioned(
                          top: 8,
                          left: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.verified_rounded,
                                  color: color,
                                  size: 14,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Faculty',
                                  style: TextStyle(
                                    color: color,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ad.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (ad.body != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            ad.body!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showTeacherDetail(Ad ad, Color color) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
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
              const SizedBox(height: 16),
              if (ad.imageBase64 != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: appImage(
                    ad.imageBase64,
                    height: 220,
                    fit: BoxFit.cover,
                  ),
                ),
              const SizedBox(height: 12),
              Text(
                ad.title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (ad.body != null) ...[
                const SizedBox(height: 8),
                Text(ad.body!),
              ],
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _childCard(Child c, int index) {
    final color = AppColors.funColors[index % AppColors.funColors.length];
    return FunCard(
      color: color.withValues(alpha: 0.14),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: Text(
              c.name.isNotEmpty ? c.name[0].toUpperCase() : '?',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  [
                    if (c.childClass != null) 'Class ${c.childClass}',
                    if (c.age != null) '${c.age} yrs',
                  ].join(' • '),
                  style: const TextStyle(color: AppColors.muted),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => AttendanceScreen(initialChildId: c.id),
              ),
            ),
            icon: const Icon(Icons.event_available_rounded),
            tooltip: 'Attendance',
          ),
        ],
      ),
    );
  }
}

class _HomeData {
  final List<Child> children;
  final List<Ad> ads;
  _HomeData({required this.children, required this.ads});
}

class _QA {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  _QA(this.label, this.icon, this.color, this.onTap);
}
