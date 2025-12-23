import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'bento_card.dart';
import '../../theme/app_theme.dart';

class CalendarCard extends StatelessWidget {
  const CalendarCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textSecondary = isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary;

    return BentoCard(
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.calendar_month_rounded, color: textColor, size: 20),
              const SizedBox(width: 12),
              Text('Calendar', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
              const Spacer(),
              Text('July', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: textColor)),
              Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: textSecondary),
            ],
          ),
          const SizedBox(height: 20),
          
          // Days Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: ['Fri', 'Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu'].map((d) => 
              SizedBox(width: 32, child: Center(child: Text(d, style: GoogleFonts.inter(fontSize: 11, color: textSecondary))))
            ).toList(),
          ),
          const SizedBox(height: 12),
          
          // Dates Row (Mock)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _DateCell('04', isDark: isDark),
              _DateCell('05', isDark: isDark),
              _DateCell('06', isDark: isDark),
              Container(
                width: 36, height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.primaryPurple, 
                  borderRadius: BorderRadius.circular(12), 
                  boxShadow: [BoxShadow(color: AppTheme.primaryPurple.withOpacity(0.4), blurRadius: 8, offset: const Offset(0,4))],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Mon', style: GoogleFonts.inter(fontSize: 9, color: Colors.white.withOpacity(0.8))),
                    Text('07', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white)),
                  ],
                ),
              ),
              _DateCell('08', isDark: isDark),
              _DateCell('09', isDark: isDark),
              _DateCell('10', isDark: isDark),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Meeting Preview inside Calendar
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppTheme.darkBackground : const Color(0xFFF5F7FA), 
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8), 
                  decoration: BoxDecoration(
                    color: isDark ? AppTheme.darkSurface : Colors.white, 
                    borderRadius: BorderRadius.circular(8),
                  ), 
                  child: const Icon(Icons.video_camera_front, color: AppTheme.accentOrange, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Meeting with VP', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: textColor)),
                      Text('Today • 10:00 - 11:00 am', style: GoogleFonts.inter(fontSize: 11, color: textSecondary)),
                    ],
                  ),
                ),
                const CircleAvatar(radius: 12, backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=12')),
              ],
            ),
          )
        ],
      ),
    );
  }
}

class _DateCell extends StatelessWidget {
  final String date;
  final bool isDark;
  const _DateCell(this.date, {this.isDark = false});

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    return SizedBox(width: 32, child: Center(child: Text(date, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: textColor))));
  }
}
