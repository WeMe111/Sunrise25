import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../theme/app_theme.dart';

/// 홈페이지를 떠나지 않고 유튜브 영상을 본다.
class VideoDialog extends StatefulWidget {
  final String id;
  final String title;
  const VideoDialog({super.key, required this.id, required this.title});

  @override
  State<VideoDialog> createState() => _VideoDialogState();
}

class _VideoDialogState extends State<VideoDialog> {
  late final _controller = YoutubePlayerController.fromVideoId(
    videoId: widget.id,
    autoPlay: true,
    params: const YoutubePlayerParams(showFullscreenButton: true, playsInline: true),
  );

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Dialog(
        insetPadding: const EdgeInsets.all(20),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: (MediaQuery.of(context).size.height - 140) * 16 / 9),
          child: SizedBox(
            width: 960,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 8, 8),
                child: Row(children: [
                  Expanded(
                    child: Text(widget.title,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.ink)),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    tooltip: '닫기',
                    iconSize: 28,
                    icon: const Icon(Icons.close, color: AppColors.ink),
                  ),
                ]),
              ),
              YoutubePlayer(controller: _controller, aspectRatio: 16 / 9),
            ]),
          ),
        ),
      );
}
