import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'bento_card.dart';
import '../../screens/video_call_screen.dart';
import '../../theme/app_theme.dart';

class UpcomingMeetingsCard extends StatelessWidget {
  const UpcomingMeetingsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textSecondary = isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary;

    return BentoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Icon(Icons.task_alt_rounded, color: textSecondary, size: 20),
              const SizedBox(width: 12),
              Text('Upcoming Meetings', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
              const Spacer(),
              _HeaderIconButton(icon: Icons.add, isDark: isDark),
              const SizedBox(width: 8),
              _HeaderIconButton(icon: Icons.open_in_full_rounded, isDark: isDark),
              const SizedBox(width: 8),
              _HeaderIconButton(icon: Icons.more_horiz, isDark: isDark),
            ],
          ),
          const SizedBox(height: 24),
          
          // Section Header: LIVE
          Row(
            children: [
              Icon(Icons.keyboard_arrow_up_rounded, color: textSecondary),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(color: AppTheme.primaryTeal.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: Text('LIVE NOW', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.primaryTeal)),
              ),
              const SizedBox(width: 12),
              Text('•  1 meeting', style: GoogleFonts.inter(fontSize: 13, color: textSecondary)),
            ],
          ),
          const SizedBox(height: 16),
          
          // Live Meeting Item
          _MeetingRow(
            title: 'Design Team Sync',
            time: '09:00 - 10:00 AM',
            priority: 'High',
            priorityColor: AppTheme.accentOrange,
            isLive: true,
            avatars: const ['https://i.pravatar.cc/150?img=12', 'https://i.pravatar.cc/150?img=44'],
            isDark: isDark,
          ),

          const SizedBox(height: 24),

          // Section Header: UPCOMING
          Row(
            children: [
              Icon(Icons.keyboard_arrow_down_rounded, color: textSecondary),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(color: AppTheme.accentOrange.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: Text('UPCOMING', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.accentOrange)),
              ),
              const SizedBox(width: 12),
              Text('•  2 meetings', style: GoogleFonts.inter(fontSize: 13, color: textSecondary)),
            ],
          ),
          const SizedBox(height: 16),
           
          _MeetingRow(
            title: 'Client Presentation',
            time: '11:00 AM',
            priority: 'Medium',
            priorityColor: AppTheme.primaryPurple,
            avatars: const ['https://i.pravatar.cc/150?img=5'],
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          _MeetingRow(
            title: 'Project Review',
            time: '02:00 PM',
            priority: 'Low',
            priorityColor: Colors.grey,
            avatars: const ['https://i.pravatar.cc/150?img=3', 'https://i.pravatar.cc/150?img=11'],
            isDark: isDark,
          ),
          
          const Spacer(),
          // Add Task Button styled like image
          Row(
            children: [
              Icon(Icons.add, size: 16, color: textSecondary),
              const SizedBox(width: 8),
              Text('Schedule new meeting', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: textSecondary)),
            ],
          )
        ],
      ),
    );
  }
}

class _MeetingRow extends StatelessWidget {
  final String title;
  final String time;
  final String priority;
  final Color priorityColor;
  final bool isLive;
  final List<String> avatars;
  final bool isDark;

  const _MeetingRow({
    required this.title,
    required this.time,
    required this.priority,
    required this.priorityColor,
    this.isLive = false,
    required this.avatars,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final bgColor = isLive 
      ? AppTheme.primaryTeal.withOpacity(isDark ? 0.1 : 0.05) 
      : (isDark ? AppTheme.darkBackground : Colors.white);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isLive ? AppTheme.primaryTeal.withOpacity(0.2) : Colors.transparent),
      ),
      child: Row(
        children: [
          Icon(isLive ? Icons.videocam_rounded : Icons.calendar_today_rounded, size: 18, color: isLive ? AppTheme.primaryTeal : (isDark ? AppTheme.darkTextSecondary : Colors.grey[400])),
          const SizedBox(width: 16),
          Expanded(
            child: Text(title, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600, color: textColor)),
          ),
          
          // Avatars
          SizedBox(
            width: 60,
            height: 24,
            child: Stack(
              children: [
                for (int i = 0; i < avatars.length; i++)
                  Positioned(left: i * 16.0, child: CircleAvatar(radius: 12, backgroundImage: (avatars[i].startsWith('http')) ? NetworkImage(avatars[i]) : null, backgroundColor: isDark ? AppTheme.darkSurface : Colors.white)),
              ],
            ),
          ),
          const SizedBox(width: 16),
          
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: priorityColor.withOpacity(0.15), borderRadius: BorderRadius.circular(6)),
            child: Text(priority, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: priorityColor)),
          ),
          const SizedBox(width: 24),
          
          if (isLive)
            ElevatedButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const VideoCallScreen())),
              style: ElevatedButton.styleFrom(
                backgroundColor: textColor,
                foregroundColor: isDark ? AppTheme.darkBackground : Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text("Join"),
            )
          else
            Text(time, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: textColor)),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final bool isDark;
  const _HeaderIconButton({required this.icon, required this.isDark});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(4)),
      child: Icon(icon, size: 16, color: isDark ? AppTheme.darkTextSecondary : Colors.grey[600]),
    );
  }
}
