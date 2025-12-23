import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/common/app_sidebar.dart';

class JoinMeetingScreen extends StatefulWidget {
  const JoinMeetingScreen({super.key});

  @override
  State<JoinMeetingScreen> createState() => _JoinMeetingScreenState();
}

class _JoinMeetingScreenState extends State<JoinMeetingScreen> {
  final TextEditingController _roomController = TextEditingController();
  bool _isButtonEnabled = false;

  @override
  void initState() {
    super.initState();
    _roomController.addListener(() {
      setState(() {
        _isButtonEnabled = _roomController.text.trim().isNotEmpty;
      });
    });
  }

  @override
  void dispose() {
    _roomController.dispose();
    super.dispose();
  }

  void _joinMeeting() {
    if (_isButtonEnabled) {
      Navigator.pushReplacementNamed(context, '/call', arguments: _roomController.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppTheme.darkBackground : AppTheme.lightBackground;
    final textColor = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;

    return Scaffold(
      backgroundColor: bgColor,
      body: Row(
        children: [
          // Sidebar
          const AppSidebar(activeTab: SidebarTab.meeting, initialExpanded: false),

          // Main Content
          Expanded(
            child: Column(
              children: [
                 // Custom Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_back, color: textColor),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 8),
                      Text('Join Meeting', style: GoogleFonts.outfit(color: textColor, fontWeight: FontWeight.w600, fontSize: 20)),
                    ],
                  ),
                ),

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisAlignment: MainAxisAlignment.center, // Center vertically? Or top? Original was stretch/start
                      children: [
                         Text(
                          'Enter Room ID',
                          style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: textColor),
                          textAlign: TextAlign.center,
                        ),
                         const SizedBox(height: 12),
                         Text(
                          'Enter the ID shared by the meeting host.',
                          style: GoogleFonts.inter(fontSize: 16, color: Colors.grey),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 48),
                        
                        // ID Input Box
                        TextFormField(
                          controller: _roomController,
                          decoration: InputDecoration(
                            hintText: 'e.g. 123456',
                            filled: true,
                            fillColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: isDark ? Colors.grey[800]! : Colors.grey[300]!),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: isDark ? Colors.grey[800]! : Colors.grey[300]!),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: const BorderSide(color: AppTheme.primaryPurple, width: 2),
                            ),
                            contentPadding: const EdgeInsets.all(20),
                          ),
                          style: GoogleFonts.inter(fontSize: 18),
                          textAlign: TextAlign.center,
                        ),
                        
                        const SizedBox(height: 48), // Spacer replacement for better visual flow in sidebar layout
                        
                        SizedBox(
                          height: 56,
                          child: ElevatedButton.icon(
                            onPressed: _isButtonEnabled ? _joinMeeting : null,
                            icon: const Icon(Icons.login_rounded),
                            label: Text('Join Meeting', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w600)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryPurple,
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: Colors.grey[400],
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              elevation: 4,
                            ),
                          ),
                        ),
                         const SizedBox(height: 64),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
