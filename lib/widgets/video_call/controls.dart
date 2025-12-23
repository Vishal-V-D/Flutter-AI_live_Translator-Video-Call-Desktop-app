import 'package:flutter/material.dart';

class ControlBar extends StatelessWidget {
  final bool isTransparent;
  final bool? isChatOpen;
  final VoidCallback? onChatToggle;
  final VoidCallback? onEndCall;
  
  const ControlBar({
    super.key,
    this.isTransparent = true,
    this.isChatOpen,
    this.onChatToggle,
    this.onEndCall,
  });

  @override
  Widget build(BuildContext context) {
     return Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: isTransparent ? Colors.black.withOpacity(0.4) : const Color(0xFF1A1D1F),
          borderRadius: BorderRadius.circular(40),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 20)],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
             const ControlIcon(Icons.fullscreen_rounded),
             const SizedBox(width: 16),
             const ControlIcon(Icons.mic_off_rounded),
             const SizedBox(width: 32),
             ControlIcon(Icons.call_end_rounded, isEnd: true, onPressed: onEndCall),
             const SizedBox(width: 32),
             const ControlIcon(Icons.videocam_rounded),
             const SizedBox(width: 16),
             const ControlIcon(Icons.settings_outlined),
          ],
        ),
      );
  }
}


class ControlIcon extends StatelessWidget {
  final IconData icon;
  final bool isEnd;
  final VoidCallback? onPressed;
  const ControlIcon(this.icon, {super.key, this.isEnd = false, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: 48, height: 48,
        decoration: BoxDecoration(color: isEnd ? const Color(0xFFFF4D4F) : Colors.white.withOpacity(0.2), shape: BoxShape.circle),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}

class VolumeSlider extends StatelessWidget {
  const VolumeSlider({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(height: 140, width: 48, decoration: BoxDecoration(color: Colors.black.withOpacity(0.3), borderRadius: BorderRadius.circular(24)), child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [Expanded(child: RotatedBox(quarterTurns: 3, child: SliderTheme(data: SliderTheme.of(context).copyWith(trackHeight: 4, thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6), overlayShape: SliderComponentShape.noOverlay, activeTrackColor: const Color(0xFF00BFA5), inactiveTrackColor: Colors.white.withOpacity(0.3), thumbColor: Colors.white), child: Slider(value: 0.7, onChanged: (v){})))), const SizedBox(height: 16), const Icon(Icons.volume_up_rounded, color: Colors.white, size: 20), const SizedBox(height: 16)]));
  }
}
