import 'package:flutter/material.dart';

class LeftSidebar extends StatelessWidget {
  const LeftSidebar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 70,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          const Icon(Icons.change_history_rounded, color: Color(0xFF00BFA5), size: 32),
          const SizedBox(height: 48),
          const SideIcon(Icons.access_time_rounded),
          const SideIcon(Icons.check_box_outlined),
          const SideIcon(Icons.remove_red_eye_outlined),
          const SideIcon(Icons.people_outline_rounded),
          const SideIcon(Icons.bar_chart_rounded),
          const SideIcon(Icons.videocam_rounded, isActive: true, hasIndicator: true),
          const Spacer(),
          const CircleAvatar(radius: 16, backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=11'))
        ],
      ),
    );
  }
}

class LeftSidebarDrawer extends StatelessWidget {
  const LeftSidebarDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
           const DrawerHeader(child: Center(child:  Icon(Icons.change_history_rounded, color: Color(0xFF00BFA5), size: 48))),
           const ListTile(leading: Icon(Icons.videocam_rounded, color: Color(0xFF00BFA5)), title: Text("Video Call"), selected: true),
           const ListTile(leading: Icon(Icons.access_time_rounded), title: Text("History")),
           const ListTile(leading: Icon(Icons.check_box_outlined), title: Text("Tasks")),
        ],
      ),
    );
  }
}

class SideIcon extends StatelessWidget {
  final IconData icon;
  final bool isActive;
  final bool hasIndicator;
  const SideIcon(this.icon, {super.key, this.isActive = false, this.hasIndicator = false});
  @override
  Widget build(BuildContext context) {
    return Container(margin: const EdgeInsets.only(bottom: 24), child: Row(children: [if (hasIndicator) Container(width: 3, height: 24, decoration: const BoxDecoration(color: Color(0xFF00BFA5), borderRadius: BorderRadius.only(topRight: Radius.circular(4), bottomRight: Radius.circular(4)))), Expanded(child: Icon(icon, color: isActive ? const Color(0xFF00BFA5) : Colors.grey[400], size: 24))]));
  }
}
