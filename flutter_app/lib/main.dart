import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:service_marketplace/core/router/app_router.dart';
import 'package:service_marketplace/core/services/fcm_service.dart';
import 'package:service_marketplace/core/utils/storage_helper.dart';
import 'package:service_marketplace/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase first — required before any Firebase service is used.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );

  // Initialize push notifications.
  await FcmService().initialize();

  await Hive.initFlutter();
  await StorageHelper.init();

  runApp(const ProviderScope(child: AppRoot()));
}
