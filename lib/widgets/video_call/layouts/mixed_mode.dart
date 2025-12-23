import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import '../video_card.dart';

class VideoMixedMode extends StatelessWidget {
  final RTCVideoRenderer? localRenderer;
  final RTCVideoRenderer? remoteRenderer;
  
  const VideoMixedMode({
    super.key,
    this.localRenderer,
    this.remoteRenderer,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          // Left side - main video
          Expanded(
            flex: 3,
            child: VideoCard(
              videoRenderer: remoteRenderer,
              img: 'https://i.pravatar.cc/150?img=5',
              name: 'Main Speaker',
              isMain: true,
            ),
          ),
          const SizedBox(width: 16),
          // Right side - smaller videos
          Expanded(
            flex: 2,
            child: Column(
              children: [
                Expanded(child: VideoCard(img: 'https://i.pravatar.cc/150?img=59', name: 'Albert')),
                const SizedBox(height: 16),
                Expanded(child: VideoCard(img: 'https://i.pravatar.cc/150?img=32', name: 'Wanda')),
                const SizedBox(height: 16),
                Expanded(
                  child: VideoCard(
                    videoRenderer: localRenderer,
                    name: 'You',
                    isLocal: true,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
