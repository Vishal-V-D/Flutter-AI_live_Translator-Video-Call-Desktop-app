import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';

class ChatPanel extends StatefulWidget {
  final String roomId;
  final Map<String, dynamic>? localUserInfo;
  final List<Map<String, dynamic>> participants;

  const ChatPanel({
    super.key, 
    required this.roomId,
    this.localUserInfo,
    this.participants = const [],
  });
  
  @override
  State<ChatPanel> createState() => _ChatPanelState();
}

class _ChatPanelState extends State<ChatPanel> {
  bool _showMessages = true;
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  void _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final user = FirebaseAuth.instance.currentUser;
    final name = user?.displayName ?? widget.localUserInfo?['name'] ?? 'Guest';
    // Ensure photo is a valid URL or empty, not a file path or random string.
    String photo = user?.photoURL ?? widget.localUserInfo?['img'] ?? '';
    if (!photo.startsWith('http')) {
      photo = '';
    }

    _messageController.clear();

    try {
      await FirebaseFirestore.instance
          .collection('rooms')
          .doc(widget.roomId)
          .collection('messages')
          .add({
        'text': text,
        'senderName': name,
        'senderPhoto': photo,
        'senderId': user?.uid ?? 'guest',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Scroll to bottom
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 50, 
          duration: const Duration(milliseconds: 300), 
          curve: Curves.easeOut
        );
      }
    } catch (e) {
      print('Error sending message: $e');
      if (mounted) {
        // Show a user-friendly message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not send message. Check your connection or permissions.'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // ... (Existing style constants)
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final secondaryTextColor = isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary;
    final borderColor = isDark ? AppTheme.darkBorder : Colors.grey[200]!;
    final switcherBgColor = isDark ? AppTheme.darkBorder : Colors.grey[200];
    final activeGreenBg = isDark ? const Color(0xFF1B5E20) : const Color(0xFFD3EADD);
    final activeGreenText = isDark ? const Color(0xFFA5D6A7) : const Color(0xFF1B5E20);
    final inputFillColor = isDark ? AppTheme.darkBorder : const Color(0xFFF7F8FA);

    return Column(
      children: [
        // Tab Header
        Padding(
          padding: const EdgeInsets.all(24.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Group Chat', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: primaryTextColor)),
              Container(
                 decoration: BoxDecoration(color: switcherBgColor, borderRadius: BorderRadius.circular(20)),
                 child: Row(
                   children: [
                     GestureDetector(
                       onTap: () => setState(() => _showMessages = true),
                       child: Container(
                         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                         decoration: BoxDecoration(
                           color: _showMessages ? activeGreenBg : Colors.transparent, // Light green active
                           borderRadius: BorderRadius.circular(20),
                         ),
                         child: Text('Messages', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: _showMessages ? activeGreenText : secondaryTextColor)),
                       ),
                     ),
                     GestureDetector(
                       onTap: () => setState(() => _showMessages = false),
                       child: Padding(
                         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                         child: Text('Participants', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: !_showMessages ? activeGreenText : secondaryTextColor)),
                       ),
                     ),
                   ],
                 ),
              )
            ],
          ),
        ),
        Divider(height: 1, color: borderColor),
        
        // Content Area
        Expanded(
          child: _showMessages ? _buildMessagesList() : _buildParticipantsList(),
        ),
        
        // Input Area (Only for messages)
        if (_showMessages)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: borderColor))),
            child: Row(
              children: [
                Expanded(child: TextField(
                  controller: _messageController,
                  style: TextStyle(color: primaryTextColor),
                  decoration: InputDecoration(
                    hintText: 'Message...', 
                    hintStyle: TextStyle(color: secondaryTextColor),
                    filled: true, 
                    fillColor: inputFillColor, 
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none), 
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16)
                  ),
                  onSubmitted: (_) => _sendMessage(),
                )),
                const SizedBox(width: 12),
                InkWell(
                  onTap: _sendMessage,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: const Color(0xFF00BFA5), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                  ),
                )
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildMessagesList() {
    final currentUser = FirebaseAuth.instance.currentUser;
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('rooms')
          .doc(widget.roomId)
          .collection('messages')
          .orderBy('createdAt', descending: false)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data!.docs;
        
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollController.hasClients) {
            _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
          }
        });

        return ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.all(24),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            final isMe = data['senderId'] == currentUser?.uid;
            return ChatBubble(
              name: data['senderName'] ?? 'Guest',
              img: data['senderPhoto'] ?? '',
              text: data['text'] ?? '',
              isMe: isMe,
            );
          },
        );
      },
    );
  }

  Widget _buildParticipantsList() {
    // Merge real participants passed via props with local user self
    final participants = [
      if (widget.localUserInfo != null) widget.localUserInfo!,
      ...widget.participants,
    ];

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final secondaryTextColor = isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary;

    return ListView.separated(
      padding: const EdgeInsets.all(24),
      itemCount: participants.length,
      separatorBuilder: (c, i) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final p = participants[index];
        final name = p['name'] ?? 'Participant';
        final role = p['role'] ?? 'Guest';
        final img = p['img'];

        return Row(
          children: [
            _buildAvatar(img, 20),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 14, color: primaryTextColor)),
                Text(role, style: GoogleFonts.inter(color: secondaryTextColor, fontSize: 12)),
              ],
            ),
            const Spacer(),
            Icon(Icons.mic_off_rounded, size: 18, color: secondaryTextColor),
            const SizedBox(width: 16),
            Icon(Icons.videocam_off_rounded, size: 18, color: secondaryTextColor),
          ],
        );
      },
    );
  }

  Widget _buildAvatar(String? img, double radius) {
    bool isActive = img != null && img.isNotEmpty && (img.startsWith('http') || img.startsWith('https'));
    return CircleAvatar(
      radius: radius, 
      backgroundImage: isActive ? NetworkImage(img!) : null,
      child: !isActive ? Icon(Icons.person, size: radius) : null,
    );
  }
}

class ChatBubble extends StatelessWidget {
  final String name;
  final String img;
  final String text;
  final bool isMe;
  const ChatBubble({super.key, required this.name, required this.img, required this.text, required this.isMe});
  
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final secondaryTextColor = isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary;
    // Bubble colors
    final myBubbleColor = isDark ? AppTheme.primaryTeal.withOpacity(0.2) : const Color(0xFFE2E4E8); 
    final otherBubbleColor = isDark ? AppTheme.darkBorder : Colors.white;
    final bubbleTextColor = isDark ? AppTheme.darkTextPrimary : const Color(0xFF1A1D1F);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16), 
      child: Column(
        crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start, 
        children: [
          Row(
            mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
            children: [
               if (!isMe) ...[
                 _buildBubbleAvatar(img),
                 const SizedBox(width: 8)
               ],
               Text(name, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: isMe ? secondaryTextColor : primaryTextColor)),
               if (isMe) ...[
                 const SizedBox(width: 8),
                 _buildBubbleAvatar(img),
               ],
            ]
          ),
          const SizedBox(height: 8), 
          Row(
            mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start, 
            crossAxisAlignment: CrossAxisAlignment.start, 
            children: [
              if (!isMe) const SizedBox(width: 32), 
              Flexible(
                child: Container(
                  padding: const EdgeInsets.all(16), 
                  decoration: BoxDecoration(
                    color: isMe ? myBubbleColor : otherBubbleColor, 
                    borderRadius: BorderRadius.only(topLeft: isMe ? const Radius.circular(16) : Radius.zero, topRight: const Radius.circular(16), bottomLeft: const Radius.circular(16), bottomRight: isMe ? Radius.zero : const Radius.circular(16)), 
                    boxShadow: !isMe ? [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 5, offset: const Offset(0, 2))] : null
                  ), 
                  child: Text(text, style: GoogleFonts.inter(fontSize: 13, color: bubbleTextColor, height: 1.4))
                )
              ), 
              if (isMe) const SizedBox(width: 32)
            ]
          )
        ]
      )
    );
  }

  Widget _buildBubbleAvatar(String img) {
    bool isValid = img.isNotEmpty && (img.startsWith('http') || img.startsWith('https'));
    return CircleAvatar(
      radius: 12, 
      backgroundImage: isValid ? NetworkImage(img) : null,
      child: !isValid ? const Icon(Icons.person, size: 12) : null,
    );
  }
}
