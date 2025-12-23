import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import '../video_card.dart';

class VideoGridMode extends StatelessWidget {
  final RTCVideoRenderer? localRenderer;
  final RTCVideoRenderer? remoteRenderer;
  
  const VideoGridMode({
    super.key,
    this.localRenderer,
    this.remoteRenderer,
  });

  @override
  Widget build(BuildContext context) {
    // Demo grid with placeholders - can be replaced with real participants
    final List<Map<String, dynamic>> participants = [
      {'renderer': localRenderer, 'name': 'You', 'isLocal': true},
      {'renderer': remoteRenderer, 'name': 'Participant 1', 'isLocal': false},
      {'img': 'https://i.pravatar.cc/150?img=60', 'name': 'Participant 2'},
      {'img': 'https://i.pravatar.cc/150?img=33', 'name': 'Participant 3'},
    ];

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 4 / 3,
        ),
        itemCount: participants.length,
        itemBuilder: (context, index) {
          final participant = participants[index];
          return VideoCard(
            videoRenderer: participant['renderer'],
            img: participant['img'],
            name: participant['name'],
            isLocal: participant['isLocal'] ?? false,
          );
        },
      ),
    );
  }
}
