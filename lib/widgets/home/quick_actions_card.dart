import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../screens/video_call_screen.dart';

class QuickActionsCard extends StatelessWidget {
  final VoidCallback onNewMeeting;
  final VoidCallback onJoinMeeting;
  final VoidCallback onSchedule;
  final VoidCallback onShareScreen;

  const QuickActionsCard({
    super.key,
    required this.onNewMeeting,
    required this.onJoinMeeting,
    required this.onSchedule,
    required this.onShareScreen,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Card 1: HOLOGRAPHIC BRIGHT (Pink -> Purple -> Blue)
        // Matches top card in image strictly
        Expanded(
          child: _BrightGradientCard(
            title: 'New Meeting',
            subtitle: 'Start an instant video call',
            icon: Icons.videocam_rounded,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFFFC3A0), // Bright Soft Pinkish-Orange
                Color(0xFFFFAFBD), // Bright Pink
                Color(0xFFC9FFBF), // Bright Lime hint
                Color(0xFFFFAFBD), // Back to Pink
              ],
              stops: [0.0, 0.4, 0.8, 1.0], // Complex colorful mix
            ),
            // Replacing with the EXACT gradient from the reference image "Top Card"
            // Pinkish Left -> Purple Mid -> Blue Right
            overrideGradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Color(0xFFFFE2D9), // Luminous Pale Pink
                Color(0xFFEBC0FD), // Luminous Lavender
                Color(0xFFD9F4FF), // Luminous Icy Blue
              ],
            ),
            onTap: onNewMeeting,
          ),
        ),
        const SizedBox(height: 12),
        // Card 2: ELECTRIC BLUE (Blue -> Cyan)
        // Matches middle card in image
        Expanded(
          child: _BrightGradientCard(
            title: 'Join Meeting',
            subtitle: 'Enter with meeting ID',
            icon: Icons.login_rounded,
            overrideGradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Color(0xFF89EBFF), // Bright Cyan
                Color(0xFF8CA5FF), // Periwinkle Blue
              ],
            ),
            onTap: onJoinMeeting,
          ),
        ),
        const SizedBox(height: 12),
        // Card 3: LUMINOUS PEACH (Rose -> Cream)
        // Matches bottom card in image
        Expanded(
          child: _BrightGradientCard(
            title: 'Schedule',
            subtitle: 'Plan upcoming meetings',
            icon: Icons.calendar_month_rounded,
            overrideGradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFFFD1FF), // Bright Pinkish
                Color(0xFFFFE7D6), // Bright Peach
                Color(0xFFFFF0D4), // Bright Cream
              ],
            ),
            onTap: onSchedule,
          ),
        ),
        const SizedBox(height: 12),
        // Card 4: MINTY FRESH (Bonus bright card)
        Expanded(
          child: _BrightGradientCard(
            title: 'Share Screen',
            subtitle: 'Present your work',
            icon: Icons.screen_share_rounded,
            overrideGradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF98FF98), // Mint Green
                Color(0xFFE0F7FA), // Ice Blue
                Color(0xFFE1BEE7), // Soft bright purple
              ],
            ),
            onTap: onShareScreen,
          ),
        ),
      ],
    );
  }
}

class _BrightGradientCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final LinearGradient? gradient;
  final LinearGradient? overrideGradient;
  final VoidCallback onTap;

  const _BrightGradientCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.gradient,
    this.overrideGradient,
    required this.onTap,
  });

  @override
  State<_BrightGradientCard> createState() => _BrightGradientCardState();
}

class _BrightGradientCardState extends State<_BrightGradientCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: Matrix4.identity()..scale(_isHovered ? 1.02 : 1.0),
          decoration: BoxDecoration(
            gradient: widget.overrideGradient ?? widget.gradient,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: _isHovered ? 20 : 10,
                offset: Offset(0, _isHovered ? 8 : 4),
              ),
              // Inner glow hack for extra brightness
              BoxShadow(
                color: Colors.white.withOpacity(0.2),
                blurRadius: 0,
                spreadRadius: 1,
                offset: const Offset(0, 0),
              ),
            ],
            // Add a subtle border for distinctness
            border: Border.all(
              color: Colors.white.withOpacity(0.5),
              width: 1.5,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
            child: Row(
              children: [
                // Icon - Dark container for contrast against bright BG
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.05), // Subtle dark tint
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    widget.icon,
                    color: const Color(0xFF1E293B), // Dark Slate
                    size: 26,
                  ),
                ),
                const SizedBox(width: 18),
                // Text - Very Dark for Max Visibility
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        widget.title,
                        style: GoogleFonts.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.black, // Pure black for sharp contrast
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.subtitle,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: const Color(0xFF334155), // Dark gray
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                // Arrow
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.4),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.black87,
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
