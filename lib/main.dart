import 'package:entity/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'app/data/bindings/initial_binding.dart';
import 'app/routes/app_pages.dart';
import 'core/location/location_service.dart';
import 'core/notification/notification_services.dart';
import 'core/utils/theme/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Create an instance of NotificationService before using it
  final notificationService = NotificationService();
  final locationService = LocationService();
  await notificationService.initNotification();
  locationService.startListeningLocation();
  await GetStorage.init();

  runApp(
    GetMaterialApp(
      title: "Application",
      initialRoute: AppPages.INITIAL,
      getPages: AppPages.routes,
      theme: GAppTheme.darkTheme,
      initialBinding: InitialBinding(),
    ),
  );
}
