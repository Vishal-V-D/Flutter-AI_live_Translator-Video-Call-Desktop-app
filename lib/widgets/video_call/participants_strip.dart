import 'package:flutter/material.dart';

class ParticipantsStrip extends StatelessWidget {
  const ParticipantsStrip({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
         SmallVideoTile('https://i.pravatar.cc/150?img=12'),
         SizedBox(height: 12),
         SmallVideoTile('https://i.pravatar.cc/150?img=44', isMuted: true),
         SizedBox(height: 12),
         SmallVideoTile('https://i.pravatar.cc/150?img=60', isSpeaking: true),
         SizedBox(height: 12),
         SmallVideoTile('https://i.pravatar.cc/150?img=33'),
      ],
    );
  }
}

class SmallVideoTile extends StatelessWidget {
  final String img;
  final bool isMuted;
  final bool isSpeaking;
  const SmallVideoTile(this.img, {super.key, this.isMuted = false, this.isSpeaking=false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 70, height: 70,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: isSpeaking ? Border.all(color: const Color(0xFF00BFA5), width: 2) : Border.all(color: Colors.white, width: 2),
        image: (img.startsWith('http')) ? DecorationImage(image: NetworkImage(img), fit: BoxFit.cover) : null,
        color: Colors.grey[800], // Fallback color
      ),
      child: Stack(
        children: [
          if (isMuted)
             Positioned(bottom: 4, right: 4, child: Container(padding: const EdgeInsets.all(4), decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle), child: const Icon(Icons.mic_off, size: 10, color: Colors.white))),
        ],
      ),
    );
  }
}
