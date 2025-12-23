import 'package:arise/widgets/home/upcoming_meetings_card.dart';
import 'package:arise/widgets/home/quick_actions_card.dart';
import 'package:arise/widgets/home/calendar_card.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../widgets/common/app_sidebar.dart';
import '../theme/app_theme.dart';
import 'package:arise/widgets/home/modern_background.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      body: Row(
        children: [
          // 1. Shared Sidebar (Expanded)
          const AppSidebar(activeTab: SidebarTab.home, initialExpanded: true),
          
          // 2. Main Content
          Expanded(
            child: ModernBackground(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(40.0),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: constraints.maxHeight - 80),
                      child: IntrinsicHeight(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header
                            _buildHeader(context, isDark),
                            const SizedBox(height: 32),
                            
                            // BENTO GRID LAYOUT
                            Expanded(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // COLUMN 1: Quick Actions (Flex 4)
                                  Expanded(
                                    flex: 4,
                                    child: QuickActionsCard(
                                      onNewMeeting: () {
                                        Navigator.pushNamed(context, '/create');
                                      },
                                      onJoinMeeting: () {
                                        Navigator.pushNamed(context, '/join');
                                      },
                                      onSchedule: () {},
                                      onShareScreen: () {},
                                    ),
                                  ),
                                  
                                  const SizedBox(width: 24),
                                  
                                  // COLUMN 2: Upcoming + Calendar (Flex 5)
                                  Expanded(
                                    flex: 5,
                                    child: Column(
                                      children: [
                                        Expanded(flex: 3, child: UpcomingMeetingsCard()),
                                        const SizedBox(height: 24),
                                        Expanded(flex: 2, child: CalendarCard()),
                                        const SizedBox(height: 24),
                                        // Reminders / Extra
                                        Container(
                                          padding: const EdgeInsets.all(24),
                                          decoration: BoxDecoration(
                                            color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface, 
                                            borderRadius: BorderRadius.circular(24), 
                                            border: Border.all(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
                                          ),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Icon(Icons.notifications_none_rounded, size: 16, color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary), 
                                                  const SizedBox(width: 8), 
                                                  Text('Reminders', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary)),
                                                ],
                                              ),
                                              const SizedBox(height: 12),
                                              Text(
                                                "Assess new risks identified in morning meeting.", 
                                                style: GoogleFonts.inter(fontSize: 13, color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark) {
    final now = DateTime.now();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              DateFormat('EEEE, d MMMM').format(now), 
              style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary),
            ),
            const SizedBox(height: 8),
            Text(
              'Good Morning, Vishal!', 
              style: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.bold, color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface, 
            borderRadius: BorderRadius.circular(20), 
            border: Border.all(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
          ),
          child: Row(
            children: [
              Icon(Icons.search, size: 20, color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary),
              const SizedBox(width: 8),
              Text('Search meetings...', style: GoogleFonts.inter(color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary)),
              const SizedBox(width: 32),
            ],
          ),
        ),
      ],
    );
  }
}
