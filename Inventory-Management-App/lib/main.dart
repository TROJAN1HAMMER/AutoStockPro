import 'dart:async';

import 'package:app_inventory/constants/color.dart';
import 'package:app_inventory/constants/const.dart';
import 'package:app_inventory/firebase_options.dart';
import 'package:app_inventory/pages/home/main_scaffold.dart';
import 'package:app_inventory/pages/login/login.dart';
import 'package:app_inventory/restart.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FirebaseMessaging.instance.setAutoInitEnabled(true);
  FirebaseMessaging.onBackgroundMessage(_firebaseBackgroundHandler);
  // runApp(const ProviderScope(child: MyApp()));
  runApp(
    const RestartWidget(
      child: MyApp(),
    ),
  );
}

Future<void> _firebaseBackgroundHandler(RemoteMessage message) async {
  print("Handling background message: ${message.messageId}");
}

final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    Key _providerScopeKey = UniqueKey();

    return MaterialApp(
      scaffoldMessengerKey: scaffoldMessengerKey,
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: AppColors.lightTheme,
      darkTheme: AppColors.darkTheme,
      themeMode: ThemeMode.system,
      home: FutureBuilder<bool>(
        future: checkBearerToken(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: Icon(Icons.store_mall_directory_outlined));
          }
          if (snapshot.hasData && snapshot.data == true) {
            return const MainScaffold();
          } else {
            return const LoginScreen();
          }
        },
      ),
    );
  }
}

Future<bool> checkBearerToken() async {
  const storage = FlutterSecureStorage();
  String? bt = await storage.read(key: 'bearerTokenForInventoryApp');

  if (bt == null) {
    return false;
  }

  bearerToken = bt;

  return true;
}
