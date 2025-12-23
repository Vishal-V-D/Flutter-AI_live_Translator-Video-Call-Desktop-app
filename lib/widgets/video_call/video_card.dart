import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';

class VideoCard extends StatelessWidget {
  final String? img;
  final RTCVideoRenderer? videoRenderer;
  final String name;
  final bool isMain;
  final bool isMuted;
  final bool isLocal;
  
  const VideoCard({
    super.key,
    this.img,
    this.videoRenderer,
    required this.name,
    this.isMain = false,
    this.isMuted = false,
    this.isLocal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(isMain ? 24 : 16),
        color: Colors.grey[900],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(isMain ? 24 : 16),
        child: Stack(
          children: [
            // Video or Image background
            if (videoRenderer != null && videoRenderer!.srcObject != null)
              Positioned.fill(
                child: RTCVideoView(
                  videoRenderer!,
                  mirror: isLocal,
                  objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                ),
              )
            else if (img != null && img!.isNotEmpty)
              Positioned.fill(
                child: Image.network(
                  img!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey[800],
                      child: Center(
                        child: Icon(
                          Icons.person,
                          size: isMain ? 80 : 48,
                          color: AppTheme.primaryPurple.withOpacity(0.5),
                        ),
                      ),
                    );
                  },
                ),
              )
            else
              Positioned.fill(
                child: Container(
                  color: Colors.grey[800],
                  child: Center(
                    child: CircleAvatar(
                      radius: isMain ? 48 : 32,
                      backgroundColor: AppTheme.primaryPurple.withOpacity(0.2),
                      child: Icon(
                        Icons.person,
                        size: isMain ? 48 : 32,
                        color: AppTheme.primaryPurple,
                      ),
                    ),
                  ),
                ),
              ),
            
            // Name label
            Positioned(
              bottom: 12,
              left: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.person, color: Colors.white, size: 12),
                    const SizedBox(width: 6),
                    Text(
                      name,
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Mute indicator
            if (isMuted)
              Positioned(
                bottom: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.8),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.mic_off, color: Colors.white, size: 14),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class PublisherLabel extends StatelessWidget {
  const PublisherLabel({super.key});
  @override
  Widget build(BuildContext context) {
    return Row(children: [Container(padding: const EdgeInsets.all(2), decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: CircleAvatar(radius: 18, backgroundColor: AppTheme.primaryPurple.withOpacity(0.2), child: Icon(Icons.person, size: 18, color: AppTheme.primaryPurple))), const SizedBox(width: 12), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Publisher', style: GoogleFonts.inter(color: Colors.white.withOpacity(0.8), fontSize: 11)), Text('Kate Smith', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14))])]);
  }
}

class RecordingTimer extends StatelessWidget {
  const RecordingTimer({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(20)), child: Row(mainAxisSize: MainAxisSize.min, children: [Container(width: 8, height: 8, decoration: BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 1.5))), const SizedBox(width: 8), Text('03:15', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12))]));
  }
}

class TranscriptsArea extends StatelessWidget {
  const TranscriptsArea({super.key});
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final secondaryTextColor = isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary;

    return Row(children: [CircleAvatar(radius: 16, backgroundColor: AppTheme.primaryTeal.withOpacity(0.2), child: Icon(Icons.person, size: 16, color: AppTheme.primaryTeal)), const SizedBox(width: 16), const Icon(Icons.graphic_eq_rounded, color: Color(0xFF00BFA5), size: 32), const SizedBox(width: 16), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Now', style: GoogleFonts.inter(fontSize: 10, color: secondaryTextColor)), Text('Thanks for sending all those completed transcripts...', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500, color: primaryTextColor))]))]);
  }
}
