import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:entity/app/data/services/auth_service.dart';
import 'package:entity/core/utils/toast/toast_notification.dart';
import 'package:flutter_acrcloud/flutter_acrcloud.dart';
import 'package:get/get.dart';
import 'package:entity/app/data/models/detected_song_model.dart';

class SongService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AuthService _authService = Get.find<AuthService>();

  // Save detected song to Firestore using the model
  Future<void> saveDetectedSong(ACRCloudResponseMusicItem song) async {
    try {
      final userId = _authService.getCurrentUserId();

      if (userId == null) {
        GToast.error(content: 'Cannot save song: User not logged in');
        return;
      }

      final DetectedSongModel songModel = DetectedSongModel.fromACRCloudMusic(
        userId,
        song,
      );

      await _firestore
          .collection('detected_songs')
          .add(songModel.toFirestore());
    } catch (e) {
      GToast.error(content: 'Error saving song to Firestore: $e');
    }
  }

  // Get user's detected songs history using the model
  Future<List<DetectedSongModel>> getUserSongHistory() async {
    try {
      final userId = _authService.getCurrentUserId();

      if (userId == null) {
        GToast.error(content: 'Cannot get song history: User not logged in');
        return [];
      }

      final snapshot =
          await _firestore
              .collection('detected_songs')
              .where('userId', isEqualTo: userId)
              .orderBy('timestamp', descending: true)
              .get();

      return snapshot.docs
          .map((doc) => DetectedSongModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      GToast.error(content: 'Error getting song history: $e');
      return [];
    }
  }
}
