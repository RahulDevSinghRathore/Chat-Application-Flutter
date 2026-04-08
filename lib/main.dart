import 'package:chat_app/screens/check_screen.dart';
import 'package:chat_app/services/online_service.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://voipjagacilyobbumtfc.supabase.co',
    anonKey:
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZvaXBqYWdhY2lseW9iYnVtdGZjIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTMzNzMzNDcsImV4cCI6MjA2ODk0OTM0N30.BPG34GdkvPj96H_icCj940SpKoaMyYlEWppv_7VjxTw',
  );

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    OnlineService.setOnlineStatus(true); // App started → online
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    OnlineService.setOnlineStatus(false); // App closed → last seen updated
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      // App goes to background → update last seen
      OnlineService.setOnlineStatus(false);
    } else if (state == AppLifecycleState.resumed) {
      // App comes back → online
      OnlineService.setOnlineStatus(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'VChat',
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
        ),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.deepPurple,
        scaffoldBackgroundColor: Colors.black,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
        ),
      ),
      themeMode: ThemeMode.system,
      home: const CheckScreen(),
    );
  }
}
