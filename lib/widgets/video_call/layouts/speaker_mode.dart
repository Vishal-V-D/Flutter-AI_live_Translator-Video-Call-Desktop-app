import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import '../video_card.dart';
import '../participants_strip.dart';
import '../controls.dart';

class VideoSpeakerMode extends StatelessWidget {
  final RTCVideoRenderer? localRenderer;
  final RTCVideoRenderer? remoteRenderer;
  
  const VideoSpeakerMode({
    super.key,
    this.localRenderer,
    this.remoteRenderer,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 700;
    
    return Stack(
      children: [
        // Main Speaker Video
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: Colors.grey[900],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: remoteRenderer != null && remoteRenderer!.srcObject != null
                ? RTCVideoView(remoteRenderer!)
                : Center(
                    child: Icon(Icons.person, size: 120, color: Colors.white24),
                  ),
          ),
        ),
        // Participants Strip (Top)
        if (!isMobile)
          const Positioned(top: 16, left: 16, right: 16, child: ParticipantsStrip()),
        // Control Bar (Bottom Center)
        Positioned(bottom: 24, left: 0, right: 0, child: Center(child: ControlBar())),
      ],
    );
  }
}
