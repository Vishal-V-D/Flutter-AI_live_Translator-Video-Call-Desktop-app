import 'package:arise/resources/signaling_methods.dart';
import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/common/app_sidebar.dart';
import '../widgets/video_call/video_card.dart';

class InstantMeetingScreen extends StatefulWidget {
  final String? roomId;
  const InstantMeetingScreen({super.key, this.roomId});

  @override
  State<InstantMeetingScreen> createState() => _InstantMeetingScreenState();
}

class _InstantMeetingScreenState extends State<InstantMeetingScreen> {
  final RTCVideoRenderer _localRenderer = RTCVideoRenderer();
  final List<RTCVideoRenderer> _remoteRenderers = [];
  final SignalingService _signaling = SignalingService();
  
  String? _roomId;
  bool _isAudioMuted = false;
  bool _isVideoOff = false;
  bool _isConnecting = true;
  List<String> _participants = []; // Track participant IDs

  @override
  void initState() {
    super.initState();
    _initializeCall();
  }

  Future<void> _initializeCall() async {
    try {
      await _localRenderer.initialize();

      // Request camera and microphone permissions
      await _signaling.openUserMedia(_localRenderer, _localRenderer);

      setState(() {
        _isConnecting = false;
        _participants = ['local']; // Add self
      });

      // Defer room logic
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final args = ModalRoute.of(context)?.settings.arguments as String?;
        final roomId = widget.roomId ?? args;

        if (roomId != null && roomId.isNotEmpty) {
          // Join existing room
          setState(() {
            _roomId = roomId;
          });
          
          // Create renderer for remote participant
          final remoteRenderer = RTCVideoRenderer();
          await remoteRenderer.initialize();
          _remoteRenderers.add(remoteRenderer);
          
          await _signaling.joinRoom(roomId, remoteRenderer);
          
          setState(() {
            _participants.add('remote-1');
          });
        } else {
          // Create new room
          final remoteRenderer = RTCVideoRenderer();
          await remoteRenderer.initialize();
          _remoteRenderers.add(remoteRenderer);
          
          final id = await _signaling.createRoom(remoteRenderer);
          setState(() {
            _roomId = id;
          });
        }
      });
    } catch (e) {
      print('Error initializing call: $e');
      setState(() {
        _isConnecting = false;
      });
    }
  }

  @override
  void dispose() {
    _localRenderer.dispose();
    for (var renderer in _remoteRenderers) {
      renderer.dispose();
    }
    _signaling.hangUp(_localRenderer);
    super.dispose();
  }

  void _toggleAudio() {
    setState(() {
      _isAudioMuted = !_isAudioMuted;
    });
    _signaling.localStream?.getAudioTracks().forEach((track) {
      track.enabled = !_isAudioMuted;
    });
  }

  void _toggleVideo() {
    setState(() {
      _isVideoOff = !_isVideoOff;
    });
    _signaling.localStream?.getVideoTracks().forEach((track) {
      track.enabled = !_isVideoOff;
    });
  }

  void _endCall() {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= 1100;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Row(
            children: [
              if (isDesktop)
                const AppSidebar(
                  activeTab: SidebarTab.meeting,
                  initialExpanded: false,
                ),
              Expanded(
                child: _buildDynamicLayout(),
              ),
            ],
          ),

          // Top bar
          Positioned(
            top: 0,
            left: isDesktop ? 70 : 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.7),
                    Colors.transparent,
                  ],
                ),
              ),
              child: Row(
                children: [
                  if (_roomId != null) ...[
                    Icon(Icons.videocam, color: AppTheme.primaryTeal, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Room: $_roomId',
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ] else
                    Text(
                      _isConnecting ? 'Connecting...' : 'Creating room...',
                      style: GoogleFonts.inter(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  const Spacer(),
                  Text(
                    '${_participants.length} participant${_participants.length > 1 ? 's' : ''}',
                    style: GoogleFonts.inter(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom controls
          Positioned(
            bottom: 0,
            left: isDesktop ? 70 : 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withOpacity(0.8),
                    Colors.transparent,
                  ],
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildControlButton(
                    icon: _isAudioMuted ? Icons.mic_off : Icons.mic,
                    label: _isAudioMuted ? 'Unmute' : 'Mute',
                    onPressed: _toggleAudio,
                    color: _isAudioMuted ? Colors.red : AppTheme.primaryTeal,
                  ),
                  const SizedBox(width: 16),
                  _buildControlButton(
                    icon: _isVideoOff ? Icons.videocam_off : Icons.videocam,
                    label: _isVideoOff ? 'Start Video' : 'Stop Video',
                    onPressed: _toggleVideo,
                    color: _isVideoOff ? Colors.red : AppTheme.primaryTeal,
                  ),
                  const SizedBox(width: 16),
                  _buildControlButton(
                    icon: Icons.call_end,
                    label: 'End Call',
                    onPressed: _endCall,
                    color: Colors.red,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDynamicLayout() {
    final participantCount = _participants.length;

    if (participantCount == 1) {
      // Only local user - waiting screen
      return _buildWaitingLayout();
    } else if (participantCount == 2) {
      // Speaker mode - remote main, local PiP
      return _buildSpeakerLayout();
    } else {
      // Grid mode for 3+ participants
      return _buildGridLayout();
    }
  }

  Widget _buildWaitingLayout() {
    return Stack(
      children: [
        // Local video fullscreen
        Center(
          child: VideoCard(
            videoRenderer: _localRenderer,
            name: 'You',
            isMain: true,
            isMuted: _isAudioMuted,
            isLocal: true,
          ),
        ),
        // Waiting overlay
        Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.6),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(color: AppTheme.primaryTeal),
                const SizedBox(height: 16),
                Text(
                  'Waiting for others to join...',
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (_roomId != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Share Room ID: $_roomId',
                    style: GoogleFonts.inter(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSpeakerLayout() {
    return Stack(
      children: [
        // Remote video (main)
        Center(
          child: _remoteRenderers.isNotEmpty
              ? VideoCard(
                  videoRenderer: _remoteRenderers[0],
                  name: 'Participant',
                  isMain: true,
                  isMuted: false,
                )
              : Container(color: Colors.grey[900]),
        ),
        // Local video (PiP)
        Positioned(
          top: 20,
          right: 20,
          child: SizedBox(
            width: 200,
            height: 150,
            child: VideoCard(
              videoRenderer: _localRenderer,
              name: 'You',
              isMuted: _isAudioMuted,
              isLocal: true,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGridLayout() {
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 4 / 3,
      ),
      itemCount: _participants.length,
      itemBuilder: (context, index) {
        if (index == 0) {
          // Local video
          return VideoCard(
            videoRenderer: _localRenderer,
            name: 'You',
            isMuted: _isAudioMuted,
            isLocal: true,
          );
        } else {
          // Remote videos
          final remoteIndex = index - 1;
          return remoteIndex < _remoteRenderers.length
              ? VideoCard(
                  videoRenderer: _remoteRenderers[remoteIndex],
                  name: 'Participant ${index}',
                  isMuted: false,
                )
              : Container(color: Colors.grey[900]);
        }
      },
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    required Color color,
  }) {
    return Tooltip(
      message: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(50),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 2),
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
        ),
      ),
    );
  }
}
