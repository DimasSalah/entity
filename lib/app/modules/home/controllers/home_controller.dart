import 'dart:async';

import 'package:entity/app/data/services/song_service.dart';
import 'package:flutter_acrcloud/flutter_acrcloud.dart';
import 'package:get/get.dart';

import '../../../../core/notification/notification_services.dart';
import '../../../data/models/deezer_songs_model.dart';
import '../../../data/services/auth_service.dart';
import '../../../routes/app_pages.dart';

class HomeController extends GetxController {
  String accessKey = 'e39380c02a02481082014ca23abd957c';
  String accessSecret = 'OctOeIsA8ybIp6XJTPyDslJjEvRUv3CNONSn9way';
  String host = 'identify-ap-southeast-1.acrcloud.com';
  final songService = SongService();
  DeezerSongModel currentSong = DeezerSongModel();
  RxBool isRecognizing = false.obs;
  RxBool success = false.obs;
  Rx<ACRCloudResponseMusicItem?> recognizedMusic =
      Rx<ACRCloudResponseMusicItem?>(null);
  Rx<ACRCloudSession?> currentSession = Rx<ACRCloudSession?>(null);

  // Interval Detection
  RxBool isIntervalDetectionActive = false.obs;
  RxInt intervalInMinutes = 5.obs;
  Timer? intervalTimer;
  RxString detectionMode = "one-time".obs; // "one-time" or "interval"

  Future<void> initAcr() async {
    try {
      ACRCloud.setUp(ACRCloudConfig(accessKey, accessSecret, host));
    } catch (e) {
      print(e.toString());
    }
  }

  void startRecognizing() async {
    isRecognizing.value = true;
    recognizedMusic.value = null;
    success.value = false;

    final session = ACRCloud.startSession();
    currentSession.value = session;

    final result = await session.result;

    if (result == null) {
      // Cancelled
      print('Recognition cancelled');
      isRecognizing.value = false;
      return;
    } else if (result.metadata == null) {
      // No result
      print('No result');
      isRecognizing.value = false;
      return;
    }

    recognizedMusic.value = result.metadata!.music.first;
    success.value = true;
    isRecognizing.value = false;

    await songService.saveDetectedSong(recognizedMusic.value!);

    NotificationService().showNotification(
      title: recognizedMusic.value!.title,
      body: recognizedMusic.value!.artists.first.name,
    );
  }

  void stopRecognizing() {
    if (currentSession.value != null) {
      currentSession.value!.cancel();
      currentSession.value = null;
    }
    isRecognizing.value = false;
  }

  // Set detection mode (one-time or interval)
  void setDetectionMode(String mode) {
    detectionMode.value = mode;
    if (mode == "one-time") {
      stopIntervalDetection();
    }
  }

  // Start interval detection with specified minutes
  void startIntervalDetection(int minutes) {
    if (minutes <= 0) return;

    stopIntervalDetection(); // Stop previous timer if any

    intervalInMinutes.value = minutes;
    isIntervalDetectionActive.value = true;

    // Run the first detection immediately
    startRecognizing();

    // Set up a periodic timer
    intervalTimer = Timer.periodic(Duration(minutes: minutes), (_) {
      if (!isRecognizing.value) {
        startRecognizing();
      }
    });
  }

  // Stop interval detection
  void stopIntervalDetection() {
    intervalTimer?.cancel();
    intervalTimer = null;
    isIntervalDetectionActive.value = false;
  }

  // Update interval time
  void updateIntervalTime(int minutes) {
    if (minutes <= 0) return;

    intervalInMinutes.value = minutes;
    if (isIntervalDetectionActive.value) {
      // Restart with new interval
      stopIntervalDetection();
      startIntervalDetection(minutes);
    }
  }

  @override
  void onInit() {
    super.onInit();
    initAcr();
  }

  void Logout() async {
    await AuthService().logoutUser();
    Get.offAllNamed(Routes.AUTH);
  }
}
