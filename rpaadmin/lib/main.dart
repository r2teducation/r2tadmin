import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gt/offlinewidget.dart';
import 'package:provider/provider.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:gt/login.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 🔒 IMPORTANT: Disable Google Fonts runtime fetch (WEB OFFLINE FIX)
  GoogleFonts.config.allowRuntimeFetching = false;

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  bool dbConnected = false;

  try {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyB8lDBZYn8ArJTSMNqM81aApCQtRKmNvyk",
        authDomain: "r2tinstitute.firebaseapp.com",
        projectId: "r2tinstitute",
        storageBucket: "r2tinstitute.firebasestorage.app",
        messagingSenderId: "7425739378",
        appId: "1:7425739378:web:9d3b67b70dbd72b79a10eb",
      ),
    );

    await ensureAuth();

    await FirebaseFirestore.instance
        .collection('_healthcheck')
        .limit(1)
        .get();

    dbConnected = true;
  } catch (_) {
    dbConnected = false;
  }

  runApp(
    ChangeNotifierProvider(
      create: (_) => GlobalData(),
      child: MainWidget(dbConnected: dbConnected),
    ),
  );
}

Future<void> ensureAuth() async {
  final auth = FirebaseAuth.instance;
  if (auth.currentUser == null) {
    await auth.signInAnonymously();
  }
}

class MainWidget extends StatelessWidget {
  final bool dbConnected;
  const MainWidget({super.key, required this.dbConnected});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'R2T Admin',
      theme: ThemeData(
        useMaterial3: true,
        // ⛔ GoogleFonts now SAFE (no network)
        textTheme: GoogleFonts.outfitTextTheme(),
        scaffoldBackgroundColor: const Color(0xFFF6F7F9),
      ),
      home: dbConnected ? const LoginWidget() : const OfflineWidget(),
    );
  }
}

class GlobalData extends ChangeNotifier {
  bool _isUserLoggedIn = false;
  bool get isUserLoggedIn => _isUserLoggedIn;
  void setIsUserLoggedIn(bool value) {
    _isUserLoggedIn = value;
    notifyListeners();
  }
}