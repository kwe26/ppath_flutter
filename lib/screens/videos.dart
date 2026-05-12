import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../models/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'video_player.dart';

class VideosScreen extends StatefulWidget {
  const VideosScreen({super.key});
  @override
  State<VideosScreen> createState() => _VideosScreenState();
}

class _VideosScreenState extends State<VideosScreen> {
  late Future<List<VideoItem>> _f;
  String? _classFilter;

  @override
  void initState() {
    super.initState();
    _f = _load();
  }

  Future<List<VideoItem>> _load() async {
    final r = await ApiClient.get(
      '/videos',
      query: {if (_classFilter != null) 'child_class': _classFilter},
    );
    return (r as List)
        .whereType<Map>()
        .map((e) => VideoItem.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> _refresh() async {
    setState(() => _f = _load());
    await _f;
  }

  String _thumbUrl(String url) {
    final id = _ytId(url);
    if (id == null) return '';
    return 'https://img.youtube.com/vi/$id/hqdefault.jpg';
  }

  bool _looksLive(VideoItem v) {
    final hay = '${v.title} ${v.description ?? ''}'.toLowerCase();
    return hay.contains('live') ||
        v.youtubeUrl.toLowerCase().contains('/live/');
  }

  String? _ytId(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return null;
    if (uri.host.contains('youtu.be')) {
      return uri.pathSegments.isNotEmpty ? uri.pathSegments.first : null;
    }
    if (uri.queryParameters['v'] != null) return uri.queryParameters['v'];
    for (final seg in const ['shorts', 'live', 'embed']) {
      if (uri.pathSegments.contains(seg)) {
        final idx = uri.pathSegments.indexOf(seg);
        if (idx + 1 < uri.pathSegments.length) {
          return uri.pathSegments[idx + 1];
        }
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Classes')),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<VideoItem>>(
          future: _f,
          builder: (c, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return ErrorBox('Could not load videos', onRetry: _refresh);
            }
            final list = snap.data ?? [];
            if (list.isEmpty) {
              return const EmptyBox(
                'No videos yet',
                icon: Icons.play_circle_outline,
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (c, i) {
                final v = list[i];
                final thumb = _thumbUrl(v.youtubeUrl);
                final isLive = _looksLive(v);
                return FunCard(
                  padding: EdgeInsets.zero,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => VideoPlayerScreen(video: v),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(20),
                            ),
                            child: AspectRatio(
                              aspectRatio: 16 / 9,
                              child: thumb.isEmpty
                                  ? Container(
                                      color: AppColors.accent.withValues(
                                        alpha: 0.18,
                                      ),
                                    )
                                  : appImage(thumb, fit: BoxFit.cover),
                            ),
                          ),
                          const Icon(
                            Icons.play_circle_fill_rounded,
                            size: 64,
                            color: Colors.white,
                          ),
                          if (isLive)
                            Positioned(
                              top: 10,
                              left: 10,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.pink,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.circle,
                                      color: Colors.white,
                                      size: 8,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'LIVE',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              v.title,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (v.childClass != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Class ${v.childClass}',
                                style: const TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                            if (v.description != null &&
                                v.description!.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                v.description!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: AppColors.muted),
                              ),
                            ],
                          ],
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
