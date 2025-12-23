import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/video_layout_mode.dart';
import 'layout_selector.dart';
import '../../theme/app_theme.dart';

class TopHeader extends StatelessWidget {
  final bool isMobile;
  final VideoLayoutMode layoutMode;
  final ValueChanged<VideoLayoutMode> onLayoutChanged;
  final VoidCallback? onToggleChat;
  final VoidCallback onMenuPressed;
  final String? roomId;

  const TopHeader({
    super.key,
    required this.isMobile,
    required this.layoutMode,
    required this.onLayoutChanged,
    this.onToggleChat,
    required this.onMenuPressed,
    this.roomId,
  });

  @override
  Widget build(BuildContext context) {
    if (isMobile) {
      // Keep mobile simple
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            IconButton(icon: const Icon(Icons.menu_rounded), onPressed: onMenuPressed),
            const SizedBox(width: 8),
            Expanded(child: Text('Meeting', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis)),
            PopupMenuButton<VideoLayoutMode>(
              initialValue: layoutMode,
              onSelected: onLayoutChanged,
              icon: Icon(_getLayoutIcon(layoutMode)),
              itemBuilder: (context) => [
                const PopupMenuItem(value: VideoLayoutMode.speaker, child: Row(children: [Icon(Icons.person), SizedBox(width: 8), Text("Speaker")])),
                const PopupMenuItem(value: VideoLayoutMode.grid, child: Row(children: [Icon(Icons.grid_view), SizedBox(width: 8), Text("Grid")])),
                const PopupMenuItem(value: VideoLayoutMode.featured, child: Row(children: [Icon(Icons.featured_video), SizedBox(width: 8), Text("Featured")])),
                const PopupMenuItem(value: VideoLayoutMode.mixed, child: Row(children: [Icon(Icons.dashboard_customize), SizedBox(width: 8), Text("Mixed")])),
              ],
            ),
             if (onToggleChat != null) IconButton(onPressed: onToggleChat, icon: const Icon(Icons.chat_bubble_outline_rounded, color: Color(0xFF00BFA5))),
          ],
        ),
      );
    }

    // Desktop/Tablet Layout - Matches the provided image closely
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final secondaryTextColor = isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary;
    final buttonBgColor = isDark ? AppTheme.darkSurface : Colors.grey[100];
    final badgeBgColor = isDark ? AppTheme.darkBorder : const Color(0xFFE2E4E8);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Title and Team Badge
          Row(
            children: [
              InkWell(
                onTap: () => Navigator.maybePop(context),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(8), 
                  decoration: BoxDecoration(color: buttonBgColor, borderRadius: BorderRadius.circular(8)), 
                  child: Icon(Icons.chevron_left, size: 20, color: secondaryTextColor)
                ),
              ),
              const SizedBox(width: 16),
              Text('Overview of new real estate proposals', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: primaryTextColor)),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), 
                decoration: BoxDecoration(color: badgeBgColor, borderRadius: BorderRadius.circular(20)), 
                child: Row(children: [
                  Icon(Icons.people, size: 14, color: secondaryTextColor), 
                  const SizedBox(width: 4), 
                  Text('Team', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: secondaryTextColor))
                ])
              ),
              const Spacer(),
              // Layout Switcher
              ModernLayoutSelector(
                currentMode: layoutMode, 
                onChanged: onLayoutChanged
              ),
                 const SizedBox(width: 16),
                 if (onToggleChat != null) IconButton(onPressed: onToggleChat, icon: const Icon(Icons.chat_bubble_outline_rounded, color: Color(0xFF00BFA5))),
            ],
          ),
          const SizedBox(height: 24),
          // Row 2: Stats (Invited/Absent) and Add User Button
          Row(
            children: [
              Icon(Icons.group_add_outlined, size: 16, color: secondaryTextColor),
              const SizedBox(width: 8),
              Text('Invited to the call:', style: GoogleFonts.inter(fontSize: 13, color: secondaryTextColor, fontWeight: FontWeight.w500)),
              const SizedBox(width: 8),
              const CountBadge('6', Color(0xFFE0F2F1), Color(0xFF00695C)), // Light teal bg
              
              const SizedBox(width: 24),
              
              Icon(Icons.person_off_outlined, size: 16, color: secondaryTextColor),
              const SizedBox(width: 8),
              Text('Absent people:', style: GoogleFonts.inter(fontSize: 13, color: secondaryTextColor, fontWeight: FontWeight.w500)),
              const SizedBox(width: 8),
              const CountBadge('2', Color(0xFFFFEBEE), Color(0xFFC62828)), // Light red bg

              const Spacer(),
              
              ElevatedButton.icon(
                   onPressed: () {},
                   icon: const Icon(Icons.add_rounded, size: 16, color: Colors.white),
                   label: Text('Add user to the call', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                   style: ElevatedButton.styleFrom(
                     backgroundColor: const Color(0xFF00BFA5),
                     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                     elevation: 0,
                   ),
                 ),
            ],
          ),
        ],
      ),
    );
  }

  IconData _getLayoutIcon(VideoLayoutMode mode) {
    switch(mode) {
      case VideoLayoutMode.speaker: return Icons.person_rounded;
      case VideoLayoutMode.grid: return Icons.grid_view_rounded;
      case VideoLayoutMode.featured: return Icons.featured_video_rounded;
      case VideoLayoutMode.mixed: return Icons.dashboard_customize_rounded;
    }
  }
}

class CountBadge extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;
  const CountBadge(this.text, this.bg, this.fg, {super.key});
  @override
  Widget build(BuildContext context) {
    return Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)), child: Text(text, style: GoogleFonts.inter(color: fg, fontWeight: FontWeight.bold, fontSize: 11)));
  }
}
