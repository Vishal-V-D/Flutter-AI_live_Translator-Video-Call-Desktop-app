import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/video_layout_mode.dart';

class ModernLayoutSelector extends StatelessWidget {
  final VideoLayoutMode currentMode;
  final ValueChanged<VideoLayoutMode> onChanged;

  const ModernLayoutSelector({super.key, required this.currentMode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<VideoLayoutMode>(
      initialValue: currentMode,
      onSelected: onChanged,
      offset: const Offset(0, 50),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 8,
      shadowColor: Colors.black.withOpacity(0.1),
      surfaceTintColor: Colors.white,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_getIcon(currentMode), size: 18, color: const Color(0xFF1A1D1F)),
            const SizedBox(width: 8),
            Text(
              _getName(currentMode),
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1A1D1F),
                fontSize: 13,
              ),
            ),
            const SizedBox(width: 8),
             Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: Colors.grey[400]),
          ],
        ),
      ),
      itemBuilder: (context) => [
        _buildItem(VideoLayoutMode.speaker, Icons.person_rounded, "Speaker View"),
        _buildItem(VideoLayoutMode.grid, Icons.grid_view_rounded, "Grid View"),
        _buildItem(VideoLayoutMode.featured, Icons.featured_video_rounded, "Featured"),
        _buildItem(VideoLayoutMode.mixed, Icons.dashboard_customize_rounded, "Mixed Mode"),
      ],
    );
  }

  PopupMenuItem<VideoLayoutMode> _buildItem(VideoLayoutMode mode, IconData icon, String text) {
    final isSelected = currentMode == mode;
    return PopupMenuItem(
      value: mode,
      child: Row(
        children: [
          Icon(icon, size: 20, color: isSelected ? const Color(0xFF00BFA5) : Colors.grey[700]),
          const SizedBox(width: 12),
          Text(
            text,
            style: GoogleFonts.inter(
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected ? const Color(0xFF00BFA5) : const Color(0xFF1A1D1F),
            ),
          ),
           if (isSelected) ...[
             const Spacer(),
             const Icon(Icons.check_rounded, color: Color(0xFF00BFA5), size: 18)
           ]
        ],
      ),
    );
  }

  IconData _getIcon(VideoLayoutMode mode) {
    switch (mode) {
      case VideoLayoutMode.speaker: return Icons.person_rounded;
      case VideoLayoutMode.grid: return Icons.grid_view_rounded;
      case VideoLayoutMode.featured: return Icons.featured_video_rounded;
      case VideoLayoutMode.mixed: return Icons.dashboard_customize_rounded;
    }
  }

  String _getName(VideoLayoutMode mode) {
    switch (mode) {
      case VideoLayoutMode.speaker: return "Speaker View";
      case VideoLayoutMode.grid: return "Grid View";
      case VideoLayoutMode.featured: return "Featured";
      case VideoLayoutMode.mixed: return "Mixed";
    }
  }
}
