import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/network/connectivity_service.dart';
import 'core/services/analytics_service.dart';
import 'core/services/notification_service.dart';
import 'core/services/storage_service.dart';
import 'core/utils/logger.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Create provider container for service initialization
  final container = ProviderContainer();

  // Initialize core services
  try {
    // 1. Storage Service
    final storage = container.read(storageServiceProvider);
    await storage.initialize();
    Logger.success('Storage initialized');

    // 2. Analytics & Crashlytics
    final analytics = container.read(analyticsServiceProvider);
    await analytics.initialize();
    Logger.success('Analytics initialized');

    // 3. Notifications
    final notifications = container.read(notificationServiceProvider);
    await notifications.initialize();
    Logger.success('Notifications initialized');

    // 4. Connectivity
    final connectivity = container.read(connectivityServiceProvider);
    await connectivity.initialize();
    Logger.success('Connectivity initialized');

    // Log app opened
    await analytics.logAppOpened();
  } catch (e, stack) {
    Logger.error('Service initialization error', e, stack);
  }

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const StudySpaceApp(),
    ),
  );
}
