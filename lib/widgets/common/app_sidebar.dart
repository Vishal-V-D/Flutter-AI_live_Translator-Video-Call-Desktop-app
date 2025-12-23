import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../screens/video_call_screen.dart';
import '../../screens/home_screen.dart';
import '../../screens/settings_screen.dart';
import '../../theme/app_theme.dart';
import '../../resources/auth_methods.dart';

enum SidebarTab { home, team, analytics, meeting, settings }

class AppSidebar extends StatefulWidget {
  final SidebarTab activeTab;
  final bool initialExpanded;

  const AppSidebar({super.key, required this.activeTab, this.initialExpanded = false});

  @override
  State<AppSidebar> createState() => _AppSidebarState();
}

class _AppSidebarState extends State<AppSidebar> {
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initialExpanded;
  }

  void _toggleSidebar() {
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppTheme.darkSurface : AppTheme.lightSurface;
    final borderColor = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;
    final textColor = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textSecondary = isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: _isExpanded ? 240 : 70,
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(right: BorderSide(color: borderColor)),
      ),
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: 0,
          maxWidth: double.infinity,
          child: SizedBox(
            width: _isExpanded ? 240 : 70,
            child: Column(
              children: [
                const SizedBox(height: 24),
                // Logo Area & Toggle
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0),
                  child: Row(
                    mainAxisAlignment: _isExpanded ? MainAxisAlignment.spaceBetween : MainAxisAlignment.center,
                    children: [
                      if (_isExpanded)
                        Row(
                          children: [
                            const Icon(Icons.change_history_rounded, color: AppTheme.primaryTeal, size: 32),
                            const SizedBox(width: 12),
                            Text('Arise', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: textColor)),
                          ],
                        )
                      else
                        const Icon(Icons.change_history_rounded, color: AppTheme.primaryTeal, size: 32),
                        
                      if (_isExpanded)
                        IconButton(onPressed: _toggleSidebar, icon: Icon(Icons.chevron_left, color: textSecondary)),
                    ],
                  ),
                ),
                
                if (!_isExpanded)
                  IconButton(onPressed: _toggleSidebar, icon: Icon(Icons.chevron_right, color: textSecondary)),
                  
                const SizedBox(height: 32),
                
                // Menu Items (Simplified: Home, Team, Analytics, Meeting)
                SidebarItem(
                  icon: Icons.home_filled, 
                  label: 'Home', 
                  isExpanded: _isExpanded, 
                  isActive: widget.activeTab == SidebarTab.home,
                  isDark: isDark,
                  onTap: () {
                    if (widget.activeTab != SidebarTab.home) {
                      Navigator.of(context).pushReplacementNamed('/home');
                    }
                  }
                ),
                SidebarItem(
                  icon: Icons.people_outline_rounded, 
                  label: 'Team', 
                  isExpanded: _isExpanded, 
                  isActive: widget.activeTab == SidebarTab.team,
                  isDark: isDark,
                ),
                SidebarItem(
                  icon: Icons.bar_chart_rounded, 
                  label: 'Analytics', 
                  isExpanded: _isExpanded, 
                  isActive: widget.activeTab == SidebarTab.analytics,
                  isDark: isDark,
                ),
                SidebarItem(
                  icon: Icons.videocam_rounded, 
                  label: 'Meeting', 
                  isExpanded: _isExpanded, 
                  isActive: widget.activeTab == SidebarTab.meeting, 
                  hasIndicator: true,
                  isDark: isDark,
                  onTap: () {
                    if (widget.activeTab != SidebarTab.meeting) {
                      Navigator.of(context).pushNamed('/call');
                    }
                  }
                ),
                
                const Spacer(),
                
                // Settings Icon
                SidebarItem(
                  icon: Icons.settings_outlined, 
                  label: 'Settings', 
                  isExpanded: _isExpanded, 
                  isActive: widget.activeTab == SidebarTab.settings,
                  isDark: isDark,
                  onTap: () {
                    if (widget.activeTab != SidebarTab.settings) {
                      Navigator.of(context).pushNamed('/settings');
                    }
                  }
                ),
                
                const SizedBox(height: 16),
                
                // Profile
                if (_isExpanded)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24),
                    child: StreamBuilder(
                      stream: AuthMethods().authStateChanges,
                      builder: (context, snapshot) {
                        final user = snapshot.data;
                        return Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isDark ? Colors.grey[900] : Colors.grey[50], 
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 16,
                                backgroundColor: AppTheme.primaryPurple.withOpacity(0.1),
                                backgroundImage: (user?.photoURL != null && user!.photoURL!.isNotEmpty && user!.photoURL!.startsWith('http'))
                                    ? NetworkImage(user!.photoURL!)
                                    : null,
                                child: (user?.photoURL == null || user!.photoURL!.isEmpty || !user!.photoURL!.startsWith('http'))
                                    ? Icon(Icons.person, size: 16, color: AppTheme.primaryPurple)
                                    : null,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      user?.displayName ?? user?.email?.split('@')[0] ?? 'User',
                                      style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: textColor),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text('Online', style: GoogleFonts.inter(fontSize: 11, color: AppTheme.primaryTeal)),
                                  ],
                                ),
                              )
                            ],
                          ),
                        );
                      }
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: StreamBuilder(
                      stream: AuthMethods().authStateChanges,
                      builder: (context, snapshot) {
                        final user = snapshot.data;
                        return CircleAvatar(
                          radius: 16,
                          backgroundColor: AppTheme.primaryPurple.withOpacity(0.1),
                          backgroundImage: (user?.photoURL != null && user!.photoURL!.startsWith('http')) 
                              ? NetworkImage(user!.photoURL!) 
                              : null,
                          child: (user?.photoURL == null || !user!.photoURL!.startsWith('http'))
                              ? Icon(Icons.person, size: 16, color: AppTheme.primaryPurple)
                              : null,
                        );
                      }
                    ),
                  )
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isExpanded;
  final bool isActive;
  final bool hasIndicator;
  final bool isDark;
  final VoidCallback? onTap;
  
  const SidebarItem({
    super.key, 
    required this.icon, 
    required this.label, 
    required this.isExpanded, 
    this.isActive = false, 
    this.hasIndicator = false,
    this.isDark = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textSecondary = isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary;

    return Tooltip(
      message: isExpanded ? '' : label,
      waitDuration: const Duration(milliseconds: 500),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap ?? () {},
            borderRadius: BorderRadius.circular(isExpanded ? 12 : 0),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                mainAxisAlignment: isExpanded ? MainAxisAlignment.start : MainAxisAlignment.center,
                children: [
                  // Active indicator (shows for any active item)
                  if (isActive && isExpanded)
                    Container(width: 3, height: 24, decoration: BoxDecoration(color: AppTheme.primaryTeal, borderRadius: BorderRadius.circular(4))),
                  
                  if (isExpanded) const SizedBox(width: 16),
                  
                  // Icon with optional background highlight in collapsed mode
                  if (!isExpanded && isActive)
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryTeal.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(icon, color: AppTheme.primaryTeal, size: 24),
                    )
                  else
                    Icon(icon, color: isActive ? AppTheme.primaryTeal : textSecondary, size: 24),
                  
                  if (isExpanded) ...[
                    const SizedBox(width: 16),
                    Text(label, style: GoogleFonts.inter(fontWeight: isActive ? FontWeight.w600 : FontWeight.w500, color: isActive ? textColor : textSecondary, fontSize: 14)),
                  ]
                ]
              ),
            ),
          ),
        ),
      ),
    );
  }
}
