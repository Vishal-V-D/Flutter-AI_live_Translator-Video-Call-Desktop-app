import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import '../video_card.dart';

class VideoFeaturedMode extends StatelessWidget {
  final RTCVideoRenderer? localRenderer;
  final RTCVideoRenderer? remoteRenderer;
  
  const VideoFeaturedMode({
    super.key,
    this.localRenderer,
    this.remoteRenderer,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Top row - smaller videos
          Expanded(
            flex: 1,
            child: Row(
              children: [
                Expanded(child: VideoCard(img: 'https://i.pravatar.cc/150?img=12', name: 'Floyd')),
                const SizedBox(width: 16),
                Expanded(child: VideoCard(img: 'https://i.pravatar.cc/150?img=44', name: 'Cara')),
                const SizedBox(width: 16),
                Expanded(child: VideoCard(img: 'https://i.pravatar.cc/150?img=60', name: 'Martina')),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Bottom - main featured video
          Expanded(
            flex: 2,
            child: VideoCard(
              videoRenderer: remoteRenderer,
              img: 'https://i.pravatar.cc/150?img=3',
              name: 'Featured Speaker',
              isMain: true,
            ),
          ),
        ],
      ),
    );
  }
}
