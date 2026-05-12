import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../models/models.dart';
import '../theme.dart';

class VideoPlayerScreen extends StatefulWidget {
  final VideoItem video;
  const VideoPlayerScreen({super.key, required this.video});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late final YoutubePlayerController _controller;
  String? _videoId;

  @override
  void initState() {
    super.initState();
    _videoId = YoutubePlayerController.convertUrlToId(widget.video.youtubeUrl);
    _controller = YoutubePlayerController(
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        strictRelatedVideos: true,
        mute: false,
        enableCaption: true,
        captionLanguage: 'en',
      ),
    );
    if (_videoId != null) {
      _controller.loadVideoById(videoId: _videoId!);
    }
  }

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_videoId == null) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.video.title)),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text("Sorry, couldn't load this video link.",
                textAlign: TextAlign.center),
          ),
        ),
      );
    }
    return YoutubePlayerScaffold(
      controller: _controller,
      aspectRatio: 16 / 9,
      autoFullScreen: false,
      builder: (context, player) {
        return Scaffold(
          appBar: AppBar(title: Text(widget.video.title)),
          body: ListView(
            padding: EdgeInsets.zero,
            children: [
              player,
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.video.title,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w700)),
                    if (widget.video.childClass != null) ...[
                      const SizedBox(height: 4),
                      Text('Class ${widget.video.childClass}',
                          style: const TextStyle(color: AppColors.muted)),
                    ],
                    if (widget.video.description != null &&
                        widget.video.description!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(widget.video.description!),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
