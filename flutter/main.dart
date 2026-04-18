// Guardian AI — Flutter App Entry Point
// ========================================
// Sets up Firebase, theme, routing, and the Riverpod provider scope.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';

import 'services/notification_service.dart';
import 'services/websocket_service.dart';
import 'router.dart';
import 'theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialise Firebase (FCM push notifications)
  await Firebase.initializeApp();

  runApp(
    // ProviderScope is the root of all Riverpod providers
    const ProviderScope(
      child: GuardianApp(),
    ),
  );
}

class GuardianApp extends ConsumerStatefulWidget {
  const GuardianApp({super.key});

  @override
  ConsumerState<GuardianApp> createState() => _GuardianAppState();
}

class _GuardianAppState extends ConsumerState<GuardianApp> {
  @override
  void initState() {
    super.initState();
    // Start services after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(notificationServiceProvider).initialize(context);
      ref.read(websocketServiceProvider).connect();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title           : 'Guardian AI',
      debugShowCheckedModeBanner: false,
      theme           : GuardianTheme.light,
      darkTheme       : GuardianTheme.dark,
      themeMode       : ThemeMode.system,
      routerConfig    : appRouter,
      localizationsDelegates: const [
        // Add GlobalMaterialLocalizations.delegate etc. for full i18n
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('hi'),  // Hindi for Sahayak AI
      ],
    );
  }
}
