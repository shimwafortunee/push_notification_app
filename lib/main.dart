// main.dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

// Background handler (IMPORTANT)
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print("Background message: ${message.notification?.title}");
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp();

  // Background messages
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String messageText = "No notification yet";

  @override
  void initState() {
    super.initState();

    requestPermission();
    getToken();

    // Foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      setState(() {
        messageText = message.notification?.title ?? "No Title";
      });

      print("Message received: ${message.notification?.title}");
    });
  }

  void requestPermission() async {
    NotificationSettings settings =
        await FirebaseMessaging.instance.requestPermission();

    print('Permission: ${settings.authorizationStatus}');
  }

  void getToken() async {
    String? token = await FirebaseMessaging.instance.getToken();
    print("DEVICE TOKEN: $token");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Push Notification Lab")),
      body: Center(
        child: Text(
          messageText,
          style: const TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}