import 'package:arise/screens/home_screen.dart';
import 'package:arise/screens/video_call_screen.dart';
import 'package:arise/screens/settings_screen.dart';
import 'package:arise/theme/app_theme.dart';
import 'package:arise/theme/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:arise/firebase_options.dart';
import 'package:arise/resources/auth_methods.dart';
import 'package:arise/screens/login_screen.dart';
import 'package:arise/screens/create_meeting_screen.dart';
import 'package:arise/screens/join_meeting_screen.dart';
import 'package:arise/screens/instant_meeting_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const AriseApp(),
    ),
  );
}

class AriseApp extends StatelessWidget {
  const AriseApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    
    return MaterialApp(
      title: 'Arise Video',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      home: StreamBuilder(
        stream: AuthMethods().authStateChanges,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            );
          }
          if (snapshot.hasData) {
            return const HomeScreen();
          }
          return const LoginScreen();
        },
      ),
      routes: {
        '/home': (context) => const HomeScreen(),
        '/call': (context) => const VideoCallScreen(),
        '/create': (context) => const CreateMeetingScreen(),
        '/join': (context) => const JoinMeetingScreen(),
        '/instant': (context) => const InstantMeetingScreen(),
        '/settings': (context) => const SettingsScreen(),
        '/login': (context) => const LoginScreen(),
      },
      onGenerateRoute: (settings) {
        // Handle dynamic routes
        if (settings.name == '/call') {
          final args = settings.arguments as String?;
          return MaterialPageRoute(
            builder: (context) => VideoCallScreen(roomId: args),
          );
        }
        if (settings.name == '/instant') {
          final args = settings.arguments as String?;
          return MaterialPageRoute(
            builder: (context) => InstantMeetingScreen(roomId: args),
          );
        }
        return null;
      },
    );
  }
}