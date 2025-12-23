import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:arise/resources/signaling_methods.dart';
import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_theme.dart';
import '../widgets/common/app_sidebar.dart';
import '../widgets/video_call/chat_panel.dart';
import '../models/video_layout_mode.dart';

class VideoCallScreen extends StatefulWidget {
  final String? roomId;
  const VideoCallScreen({super.key, this.roomId});

  @override
  State<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends State<VideoCallScreen> {
  final RTCVideoRenderer _localRenderer = RTCVideoRenderer();
  final Map<String, RTCVideoRenderer> _remoteRenderers = {}; // Dynamic map of remote participants
  final SignalingService _signaling = SignalingService();
  String? _roomId;
  bool _isChatOpen = true;
  bool _isAudioMuted = false;
  bool _isVideoOff = false;
  VideoLayoutMode _layoutMode = VideoLayoutMode.speaker;

  // Mock participants for demonstration while keeping logic ready for real ones
  final List<Map<String, dynamic>> _mockParticipants = [
    {'name': 'John H.', 'img': 'https://i.pravatar.cc/150?img=11'},
    {'name': 'Sarah', 'img': 'https://i.pravatar.cc/150?img=5'},
    {'name': 'Mike', 'img': 'https://i.pravatar.cc/150?img=3'},
    {'name': 'Anna', 'img': 'https://i.pravatar.cc/150?img=9'},
    {'name': 'Robert', 'img': 'https://i.pravatar.cc/150?img=8'},
  ];

  @override
  void initState() {
    super.initState();
    _initializeCall();
    
    // Simulate a new user joining after 5 seconds for demonstration of dynamic grid
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) _addMockRemoteParticipant('Remote User 1');
    });
  }

  void _addMockRemoteParticipant(String id) async {
     // In a real app, this is triggered by SignalingService callbacks
     // Here we simulate it by adding a renderer to our map
     
     final renderer = RTCVideoRenderer();
     await renderer.initialize();
     
     setState(() {
       _remoteRenderers[id] = renderer;
       _remoteRenderers[id]!.srcObject = _localRenderer.srcObject; // Mirroring local for demo
     });
  }

  Future<void> _initializeCall() async {
    await _localRenderer.initialize();
    _signaling.onAddRemoteStream = ((stream) {
      final renderer = RTCVideoRenderer();
      renderer.initialize().then((_) {
        renderer.srcObject = stream;
        setState(() {
          // Use stream ID or generate a unique ID
          String id = stream.id ?? DateTime.now().millisecondsSinceEpoch.toString();
          _remoteRenderers[id] = renderer;
        });
      });
    });

    await _signaling.openUserMedia(_localRenderer, _localRenderer); // Using local as remote placeholder for now

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final args = ModalRoute.of(context)?.settings.arguments as String?;
      final roomId = widget.roomId ?? args;
      
      if (roomId != null && roomId.isNotEmpty) {
        setState(() => _roomId = roomId);
        // Check if room exists and has an offer
        final roomSnapshot = await FirebaseFirestore.instance.collection('rooms').doc(roomId).get();
        if (roomSnapshot.exists && roomSnapshot.data()!.containsKey('offer')) {
             _signaling.joinRoom(roomId, _localRenderer);
        } else {
             // Room exists but no offer (we are creator) OR room doesn't exist
             _signaling.createRoom(_localRenderer, roomId: roomId).then((id) {
               setState(() => _roomId = id);
             });
        }
      } else {
        _signaling.createRoom(_localRenderer).then((id) {
          setState(() => _roomId = id);
        });
      }
    });
  }

  @override
  void dispose() {
    _localRenderer.dispose();
    _remoteRenderers.forEach((key, renderer) => renderer.dispose());
    _signaling.hangUp(_localRenderer);
    super.dispose();
  }

  void _toggleAudio() {
    setState(() => _isAudioMuted = !_isAudioMuted);
    _signaling.localStream?.getAudioTracks().forEach((track) {
      track.enabled = !_isAudioMuted;
    });
  }

  void _toggleVideo() {
    setState(() => _isVideoOff = !_isVideoOff);
    _signaling.localStream?.getVideoTracks().forEach((track) {
      track.enabled = !_isVideoOff;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF131517) : const Color(0xFFF5F7FA);
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= 1100;

    return Scaffold(
      backgroundColor: bgColor,
      body: Row(
        children: [
          if (isDesktop) 
            const AppSidebar(activeTab: SidebarTab.meeting, initialExpanded: false),

          Expanded(
            child: Column(
              children: [
                _buildHeader(isDark),

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Main Video Area with LayoutBuilder to prevent overflow
                              Expanded(
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.black,
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: LayoutBuilder(
                                    builder: (context, constraints) {
                                      return Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          _buildDynamicLayout(constraints),
                                          _buildPersistentOverlays(),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                height: 80, // Fixed height for transcript bar to prevent unbounded height issues
                                child: _buildTranscriptBar(isDark),
                              ),
                            ],
                          ),
                        ),

                        if (_isChatOpen && isDesktop) ...[
                          const SizedBox(width: 24),
                          SizedBox(
                            width: 360,
                            child: Card(
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(24),
                                child: ChatPanel(
                                  roomId: _roomId ?? 'demo',
                                  localUserInfo: {
                                    'name': 'You', 
                                    'role': 'Host', 
                                    'img': FirebaseAuth.instance.currentUser?.photoURL ?? ''
                                  },
                                  participants: _mockParticipants, 
                                ),
                              ),
                            ),
                          ),
                        ],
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

  Widget _buildDynamicLayout(BoxConstraints constraints) {
    switch (_layoutMode) {
      case VideoLayoutMode.speaker:
        return _buildSpeakerLayout();
      case VideoLayoutMode.grid:
        return _buildGridLayout();
      case VideoLayoutMode.mixed:
      case VideoLayoutMode.featured:
        return _buildMixedLayout();
    }
  }

  // 1. SPEAKER LAYOUT - Dynamic right strip
  Widget _buildSpeakerLayout() {
    // Get list of remote participants to show in strip
    final participantsInStrip = _remoteRenderers.values.toList();
    // Fill remaining slots with mocks if we have fewer than 4 real participants
    final mockFillCount = 4 - participantsInStrip.length;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Main Speaker (Remote 0 or Placeholder)
        participantsInStrip.isNotEmpty 
          ? RTCVideoView(participantsInStrip.first, objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover)
          : Image.network('https://images.unsplash.com/photo-1573496359142-b8d87734a5a2', fit: BoxFit.cover),

        Positioned(
          top: 24, right: 24, bottom: 120,
          width: 120,
          child: SingleChildScrollView( // Allow scrolling if too many participants
            child: Column(
              children: [
                _buildThumbnailItem(_localRenderer, 'You', true),
                const SizedBox(height: 12),
                // Show Real Remote Participants (skipping the first one as they are the speaker)
                ...participantsInStrip.skip(1).map((r) => Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: _buildThumbnailItem(r, 'Remote', false),
                )),
                // Show Mocks
                if (mockFillCount > 0)
                  ..._mockParticipants.take(mockFillCount).map((m) => Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: _buildThumbnailItem(null, m['name'], false, imgUrl: m['img']),
                  )),
              ],
            ),
          ),
        ),

        Positioned(top: 24, left: 24, child: _buildPublisherLabel()),
        Positioned(top: 24, left: 0, right: 0, child: Center(child: _buildTimer())),
      ],
    );
  }

  // 2. GRID LAYOUT - Dynamic Grid
  Widget _buildGridLayout() {
    // Collect all items: Local + All Remotes + Fillers if needed
    List<Widget> gridItems = [];
    gridItems.add(_buildGridItem(_localRenderer, 'You', true));
    
    // Add all real remote renderers
    _remoteRenderers.forEach((id, renderer) {
      gridItems.add(_buildGridItem(renderer, 'Participant', false));
    });

    // Fill with mocks to look good
    int totalSlots = gridItems.length < 4 ? 4 : gridItems.length; // Minimum 4 slots styling
    int remaining = totalSlots - gridItems.length;
    for (int i = 0; i < remaining; i++) {
       final m = _mockParticipants[i % _mockParticipants.length];
       gridItems.add(_buildGridItem(null, m['name'], false, imgUrl: m['img']));
    }

    return LayoutBuilder(builder: (context, constraints) {
      // Calculate responsive crossAxisCount
      int crossAxisCount = 2;
      if (gridItems.length > 4) crossAxisCount = 3;
      if (gridItems.length > 9) crossAxisCount = 4;

      return GridView.count(
        crossAxisCount: crossAxisCount,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 1.5,
        children: gridItems,
      );
    });
  }

  // 3. MIXED LAYOUT - Dynamic Sidebar
  Widget _buildMixedLayout() {
    // Main video is first remote or placeholder
    final mainRenderer = _remoteRenderers.isNotEmpty ? _remoteRenderers.values.first : null;
    final sideRenderers = _remoteRenderers.values.skip(1).toList();

    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 8, 100),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  mainRenderer != null 
                    ? RTCVideoView(mainRenderer, objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover)
                    : Image.network('https://images.unsplash.com/photo-1573496359142-b8d87734a5a2', fit: BoxFit.cover),
                  Positioned(top: 16, left: 16, child: _buildPublisherLabel()),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          flex: 1,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 16, 16, 100),
            child: Column(
              children: [
                Expanded(child: _buildGridItem(_localRenderer, 'You', true)),
                const SizedBox(height: 16),
                // Show whatever side renderers we have or fill with mocks
                if (sideRenderers.isNotEmpty)
                   ...sideRenderers.take(2).map((r) => Expanded(child: Padding(padding: const EdgeInsets.only(bottom: 16), child: _buildGridItem(r, 'Remote', false)))),
                
                if (sideRenderers.length < 2)
                   Expanded(child: _buildGridItem(null, 'Sarah', false, imgUrl: 'https://i.pravatar.cc/150?img=5')),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // --- WIDGET HELPER FUNCTIONS (Same as before but optimized) ---
  
  Widget _buildGridItem(RTCVideoRenderer? renderer, String name, bool isLocal, {String? imgUrl}) {
    bool hasValidUrl = imgUrl != null && imgUrl.isNotEmpty && (imgUrl.startsWith('http') || imgUrl.startsWith('https'));
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        color: Colors.grey[900],
        child: Stack(
          fit: StackFit.expand,
          children: [
            renderer != null && renderer.srcObject != null
                ? RTCVideoView(renderer, objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover, mirror: isLocal)
                : Image.network(hasValidUrl ? imgUrl! : 'https://i.pravatar.cc/150', fit: BoxFit.cover),
            Positioned(
              bottom: 12, left: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(8)),
                child: Text(name, style: const TextStyle(color: Colors.white, fontSize: 12)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThumbnailItem(RTCVideoRenderer? renderer, String name, bool isMicrophoneActive, {String? imgUrl}) {
    bool hasValidUrl = imgUrl != null && imgUrl.isNotEmpty && (imgUrl.startsWith('http') || imgUrl.startsWith('https'));
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey[800],
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white24, width: 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            renderer != null && renderer.srcObject != null
                ? RTCVideoView(renderer, objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover, mirror: true)
                : Image.network(hasValidUrl ? imgUrl! : 'https://i.pravatar.cc/150', fit: BoxFit.cover),
            Positioned(
              bottom: 0, left: 0, right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [Colors.black54, Colors.transparent], begin: Alignment.bottomCenter, end: Alignment.topCenter),
                ),
                child: Text(name, style: const TextStyle(color: Colors.white, fontSize: 10)),
              ),
            ),
            if (!isMicrophoneActive)
              Positioned(
                bottom: 8, right: 8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
                  child: const Icon(Icons.mic_off, size: 10, color: Colors.white),
                ),
              )
          ],
        ),
      ),
    );
  }
  
  // ... (Header, Controls, Timer, Publisher Label, Volume Slider - same code structure, condensed for brevity)
  // I will include the existing control widgets here unchanged since they work perfectly.
  
  Widget _buildHeader(bool isDark) {
    // ... (Same header code from previous step)
    final textColor = isDark ? Colors.white : const Color(0xFF1A1D1F);
    final secondaryColor = isDark ? Colors.white70 : const Color(0xFF6F767E);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                decoration: BoxDecoration(color: isDark ? Colors.white10 : Colors.white, borderRadius: BorderRadius.circular(8)),
                child: IconButton(
                  icon: Icon(Icons.chevron_left, color: secondaryColor),
                  onPressed: () => Navigator.of(context).pop(),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                ),
              ),
              const SizedBox(width: 16),
              Text('Overview of new real estate proposals', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFEFE6FD), borderRadius: BorderRadius.circular(12)),
                child: Row(children: [const Icon(Icons.people, size: 14, color: Color(0xFF6C5DD3)), const SizedBox(width: 4), Text('Team', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFF6C5DD3)))]),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Icon(Icons.person_add_outlined, size: 18, color: secondaryColor),
              const SizedBox(width: 8),
              Text('Invited to the call:', style: GoogleFonts.inter(fontSize: 13, color: secondaryColor, fontWeight: FontWeight.w500)),
              const SizedBox(width: 8),
              _buildCountBadge('6', Colors.green.shade50, Colors.green),
              const SizedBox(width: 24),
              Icon(Icons.person_off_outlined, size: 18, color: secondaryColor),
              const SizedBox(width: 8),
              Text('Absent people:', style: GoogleFonts.inter(fontSize: 13, color: secondaryColor, fontWeight: FontWeight.w500)),
              const SizedBox(width: 8),
              _buildCountBadge('2', Colors.red.shade50, Colors.red),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(color: isDark ? Colors.white10 : Colors.white, borderRadius: BorderRadius.circular(12)),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<VideoLayoutMode>(
                    value: _layoutMode,
                    icon: Icon(Icons.grid_view_rounded, size: 20, color: secondaryColor),
                    style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: textColor),
                    onChanged: (VideoLayoutMode? newValue) {
                      if (newValue != null) setState(() => _layoutMode = newValue);
                    },
                    items: VideoLayoutMode.values.map<DropdownMenuItem<VideoLayoutMode>>((VideoLayoutMode value) {
                      return DropdownMenuItem<VideoLayoutMode>(value: value, child: Text(value.toString().split('.').last.toUpperCase()));
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 40),
                child: ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.add_rounded, size: 18, color: Colors.white),
                  label: Text('Add user to the call', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00BFA5), foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(horizontal: 16)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCountBadge(String count, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(count, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: fg)),
    );
  }

  Widget _buildPersistentOverlays() {
    return Stack(
      children: [
        Positioned(bottom: 30, left: 24, child: _buildVolumeSlider()),
        Positioned(bottom: 30, left: 0, right: 0, child: Center(child: _buildControlBar())),
      ],
    );
  }

  Widget _buildPublisherLabel() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(8),
          color: Colors.white.withOpacity(0.1),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(radius: 12, backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=9')),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Publisher', style: GoogleFonts.inter(color: Colors.white70, fontSize: 10)),
                  Text('Kate Smith', style: GoogleFonts.inter(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                ],
              ),
              const SizedBox(width: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimer() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: Colors.white.withOpacity(0.15),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 8, height: 8, decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Text('03:15', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVolumeSlider() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          height: 120, width: 48,
          decoration: BoxDecoration(color: Colors.black.withOpacity(0.3), borderRadius: BorderRadius.circular(24)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Expanded(child: Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: RotatedBox(quarterTurns: 3, child: SliderTheme(data: SliderTheme.of(context).copyWith(activeTrackColor: const Color(0xFF00BFA5), inactiveTrackColor: Colors.white24, thumbColor: Colors.white, thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6), overlayShape: SliderComponentShape.noOverlay, trackHeight: 4), child: Slider(value: 0.6, onChanged: (v) {}))))),
              const SizedBox(height: 8), const Icon(Icons.volume_up_rounded, color: Colors.white70, size: 20), const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildControlBar() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(32),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: BoxDecoration(color: const Color(0xFF131517).withOpacity(0.8)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildControlButton(Icons.grid_view_rounded, () {}, false),
              const SizedBox(width: 20),
              _buildControlButton(_isAudioMuted ? Icons.mic_off_rounded : Icons.mic_rounded, _toggleAudio, _isAudioMuted),
              const SizedBox(width: 20),
              _buildControlButton(Icons.call_end_rounded, () => Navigator.of(context).pop(), false, isDanger: true, size: 56),
              const SizedBox(width: 20),
              _buildControlButton(_isVideoOff ? Icons.videocam_off_rounded : Icons.videocam_rounded, _toggleVideo, _isVideoOff),
              const SizedBox(width: 20),
              _buildControlButton(Icons.info_outline_rounded, () {}, false),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildControlButton(IconData icon, VoidCallback onTap, bool isActive, {bool isDanger = false, double size = 44}) {
    Color bg = Colors.white.withOpacity(0.1);
    Color fg = Colors.white;
    if (isDanger) bg = const Color(0xFFFF4D4F);
    else if (isActive) { bg = Colors.white; fg = Colors.black; }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size, height: size,
        decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
        child: Icon(icon, color: fg, size: size * 0.5),
      ),
    );
  }

  Widget _buildTranscriptBar(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: isDark ? Colors.white.withOpacity(0.05) : Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          CircleAvatar(backgroundColor: const Color(0xFF00BFA5).withOpacity(0.1), radius: 20, child: const Icon(Icons.graphic_eq, color: Color(0xFF00BFA5))),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Now', style: GoogleFonts.inter(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 4),
              Text('Thanks for sending all those completed scripts through...', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: isDark ? Colors.white : Colors.black87)),
            ],
          ),
        ],
      ),
    );
  }
}
