import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../resources/signaling_methods.dart';
import '../theme/app_theme.dart';
import '../widgets/common/app_sidebar.dart';

class CreateMeetingScreen extends StatefulWidget {
  const CreateMeetingScreen({super.key});

  @override
  State<CreateMeetingScreen> createState() => _CreateMeetingScreenState();
}

class _CreateMeetingScreenState extends State<CreateMeetingScreen> {
  final SignalingService _signaling = SignalingService();
  bool _isCreating = false;

  void _createNewRoom() async {
    final nameController = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        title: Text('Name your Room', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: nameController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'e.g. Daily Standup',
            hintStyle: GoogleFonts.inter(fontSize: 14),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: GoogleFonts.inter(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, nameController.text.trim()),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryTeal,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text('Create', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ],
      ),
    );

    if (name == null || name.isEmpty) return;

    setState(() => _isCreating = true);
    final roomId = DateTime.now().millisecondsSinceEpoch.toString().substring(7);
    await FirebaseFirestore.instance.collection('rooms').doc(roomId).set({
      'createdAt': FieldValue.serverTimestamp(),
      'hostId': 'unknown',
      'name': name,
    });
    setState(() => _isCreating = false);
  }

  void _renameRoom(String roomId, String currentName) async {
    final nameController = TextEditingController(text: currentName);
    final newName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        title: Text('Rename Room', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: nameController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'New Name',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, nameController.text.trim()),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryTeal),
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (newName != null && newName.isNotEmpty && newName != currentName) {
      await FirebaseFirestore.instance.collection('rooms').doc(roomId).update({'name': newName});
    }
  }

  void _deleteRoom(String roomId) async {
    await FirebaseFirestore.instance.collection('rooms').doc(roomId).delete();
  }

  void _joinRoom(String roomId) {
    Navigator.pushNamed(context, '/call', arguments: roomId);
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
                // Custom Header (was AppBar)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_back, color: textColor),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 8),
                      Text('Meeting Rooms', style: GoogleFonts.outfit(color: textColor, fontWeight: FontWeight.w600, fontSize: 20)),
                    ],
                  ),
                ),
                
                // Content Grid
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance.collection('rooms').orderBy('createdAt', descending: true).snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.folder_off_outlined, size: 64, color: Colors.grey[400]),
                              const SizedBox(height: 16),
                              Text('No rooms found', style: GoogleFonts.inter(fontSize: 18, color: Colors.grey[600], fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              Text('Create a new room to get started', style: GoogleFonts.inter(color: Colors.grey)),
                            ],
                          ),
                        );
                      }

                      return GridView.builder(
                        padding: const EdgeInsets.all(24),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4, // Medium size
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.9,
                        ),
                        itemCount: snapshot.data!.docs.length,
                        itemBuilder: (context, index) {
                          final doc = snapshot.data!.docs[index];
                          final roomId = doc.id;
                          final data = doc.data() as Map<String, dynamic>;
                          final roomName = data['name'] ?? 'Untitled';

                          return _buildRoomFolder(context, roomId, roomName, isDark, index);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createNewRoom,
        backgroundColor: AppTheme.primaryTeal,
        icon: _isCreating 
          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
          : const Icon(Icons.create_new_folder_rounded, color: Colors.white),
        label: Text(_isCreating ? 'Creating...' : 'New Room', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildRoomFolder(BuildContext context, String roomId, String roomName, bool isDark, int index) {
    final colors = [
      const Color(0xFF42A5F5), // Blue
      const Color(0xFFEF5350), // Red
      const Color(0xFFFFA726), // Orange
      const Color(0xFFAB47BC), // Purple
      const Color(0xFF66BB6A), // Green
      const Color(0xFF26A69A), // Teal
      const Color(0xFFEC407A), // Pink
      const Color(0xFF5C6BC0), // Indigo
    ];
    final folderColor = colors[index % colors.length];

    return InkWell(
        onTap: () => _joinRoom(roomId),
        onLongPress: () {
           // Fallback
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          child: Stack(
            children: [
              // Tab
              Positioned(
                top: 8,
                left: 0,
                width: 50, // Slightly smaller tab
                height: 20,
                child: Container(
                  decoration: BoxDecoration(
                    color: folderColor.withOpacity(0.8),
                    borderRadius: const BorderRadius.only(topLeft: Radius.circular(10), topRight: Radius.circular(10)),
                  ),
                ),
              ),
              // Body
              Padding(
                padding: const EdgeInsets.only(top: 24.0),
                child: Container(
                  width: double.infinity,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    color: folderColor,
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(16),
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                      topLeft: Radius.zero,
                    ),
                    boxShadow: [
                      BoxShadow(color: folderColor.withOpacity(0.4), blurRadius: 6, offset: const Offset(0, 3)),
                    ],
                  ),
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(color: Colors.black.withOpacity(0.2), borderRadius: BorderRadius.circular(6)),
                            child: const Icon(Icons.meeting_room_rounded, color: Colors.white, size: 14),
                          ),
                          // Actions Menu with Pencil
                          SizedBox(
                            width: 24, height: 24,
                            child: PopupMenuButton(
                              padding: EdgeInsets.zero,
                              icon: const Icon(Icons.more_vert, color: Colors.white70, size: 18),
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                  value: 'rename',
                                  child: Row(children: [const Icon(Icons.edit, color: Colors.blue, size: 18), const SizedBox(width: 8), const Text('Rename', style: TextStyle(color: Colors.blue))]),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Row(children: [const Icon(Icons.delete, color: Colors.red, size: 18), const SizedBox(width: 8), const Text('Delete', style: TextStyle(color: Colors.red))]),
                                ),
                                PopupMenuItem(
                                  value: 'copy',
                                  child: Row(children: [const Icon(Icons.copy, size: 18), const SizedBox(width: 8), const Text('Copy ID')]),
                                ),
                              ],
                              onSelected: (value) {
                                if (value == 'rename') _renameRoom(roomId, roomName);
                                if (value == 'delete') _deleteRoom(roomId);
                                if (value == 'copy') Clipboard.setData(ClipboardData(text: roomId));
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: Text(
                          roomName,
                          style: GoogleFonts.outfit(fontSize: 19, fontWeight: FontWeight.bold, color: Colors.white, height: 1.1),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(6)),
                        child: Text(
                          roomId, // ID big and clean
                          style: GoogleFonts.sourceCodePro(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white),
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
    );
  }
}
