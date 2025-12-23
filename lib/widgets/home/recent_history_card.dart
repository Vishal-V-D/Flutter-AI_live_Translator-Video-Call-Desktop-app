import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'bento_card.dart';
import '../../theme/app_theme.dart';

class RecentHistoryCard extends StatelessWidget {
  const RecentHistoryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;

    return BentoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.history_edu_rounded, color: AppTheme.primaryPurple, size: 20),
              const SizedBox(width: 12),
              Text('Recent Activity', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
            ],
          ),
          const SizedBox(height: 24),
          
          _HistoryItem(
            title: 'Prepare brief status update',
            subtitle: 'Product Launch • My Projects',
            progress: 0.11,
            color: AppTheme.accentOrange,
            isDark: isDark,
          ),
          const SizedBox(height: 16),
          _HistoryItem(
            title: 'Update project documentation',
            subtitle: 'Team Brainstorm • My Projects',
            progress: 0.63,
            color: AppTheme.primaryTeal,
            isDark: isDark,
          ),
          const SizedBox(height: 16),
          _HistoryItem(
            title: 'Check Emails and Messages',
            subtitle: 'Daily Routine',
            progress: 0.73,
            color: AppTheme.primaryTeal,
            isDark: isDark,
          ),
        ],
      ),
    );
  }
}

class _HistoryItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final double progress;
  final Color color;
  final bool isDark;

  const _HistoryItem({required this.title, required this.subtitle, required this.progress, required this.color, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textSecondary = isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: textColor)),
              Text(subtitle, style: GoogleFonts.inter(fontSize: 12, color: textSecondary)),
            ],
          ),
        ),
        const SizedBox(width: 24),
        SizedBox(
          width: 60,
          child: LinearProgressIndicator(
            value: progress, 
            backgroundColor: isDark ? AppTheme.darkBorder : Colors.grey[100], 
            valueColor: AlwaysStoppedAnimation(color), 
            borderRadius: BorderRadius.circular(4), 
            minHeight: 6,
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(width: 30, child: Text('${(progress * 100).toInt()}%', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: textColor))),
      ],
    );
  }
}
