import 'package:entity/app/data/models/detected_song_model.dart';
import 'package:entity/app/data/services/auth_service.dart';
import 'package:entity/app/data/services/song_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../data/models/user_model.dart';
import '../../../routes/app_pages.dart';
import 'add_location_mixin.dart';
class AdminController extends GetxController with AddLocationMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final SongService _songService = SongService();
  final AuthService _authService = AuthService();

  // Calendar state
  final Rx<DateTime> selectedDate = DateTime.now().obs;
  final Rx<DateTime> currentWeekStart = DateTime.now().obs;
  final RxList<DateTime> currentWeekDays = <DateTime>[].obs;

  // Songs and users state
  final RxList<DetectedSongModel> detectedSongs = <DetectedSongModel>[].obs;
  final RxMap<String, UserModel> userMap = <String, UserModel>{}.obs;

  final RxBool isLoading = false.obs;

  final RxInt totalUsers = 0.obs;
  final RxInt totalLocations = 0.obs;

  @override
  void onInit() {
    super.onInit();
    _initializeWeek();
    _fetchUsers();
    fetchSongsForSelectedDate();
  }

  // Initialize current week starting from Sunday
  void _initializeWeek() {
    final now = DateTime.now();
    // Get the first day of the week (Sunday)
    final firstDayOfWeek = now.subtract(Duration(days: now.weekday % 7));
    currentWeekStart.value = firstDayOfWeek;
    _generateWeekDays();
  }

  // Generate 7 days of the current week
  void _generateWeekDays() {
    final List<DateTime> days = [];

    for (int i = 0; i < 7; i++) {
      days.add(currentWeekStart.value.add(Duration(days: i)));
    }

    currentWeekDays.value = days;
    update(['calendar']);
  }

  // Move to the previous week
  void previousWeek() {
    currentWeekStart.value = currentWeekStart.value.subtract(Duration(days: 7));
    _generateWeekDays();
    update(['calendar']);
  }

  // Move to the next week
  void nextWeek() {
    currentWeekStart.value = currentWeekStart.value.add(Duration(days: 7));
    _generateWeekDays();
    update(['calendar']);
  }

  // Fetch all users and create a map of userId -> userData
  Future<void> _fetchUsers() async {
    try {
      final usersSnapshot = await _firestore.collection('users').get();
      final Map<String, UserModel> users = {};

      for (var doc in usersSnapshot.docs) {
        users[doc.id] = UserModel.fromFirestore(doc);
      }

      userMap.value = users;
      totalUsers.value = users.length;

      final locationsSnapshot =
          await _firestore.collection('detected_songs').get();

      final Set<String> uniqueLocations = {};
      for (var doc in locationsSnapshot.docs) {
        Map<String, dynamic> data = doc.data();
        if (data['userId'] != null) {
          uniqueLocations.add(data['userId']);
        }
      }

      totalLocations.value = uniqueLocations.length;
    } catch (e) {
      print('Error fetching users: $e');
    }
  }

  // Select a date and fetch songs for that date
  void selectDate(DateTime date) {
    selectedDate.value = date;
    fetchSongsForSelectedDate();
    update(['calendar']);
  }

  // Fetch songs detected on the selected date
  Future<void> fetchSongsForSelectedDate() async {
    try {
      isLoading.value = true;

      // Get start and end of the selected day
      final startOfDay = DateTime(
        selectedDate.value.year,
        selectedDate.value.month,
        selectedDate.value.day,
        0,
        0,
        0,
      );

      final endOfDay = DateTime(
        selectedDate.value.year,
        selectedDate.value.month,
        selectedDate.value.day,
        23,
        59,
        59,
      );

      final Timestamp startTimestamp = Timestamp.fromDate(startOfDay);
      final Timestamp endTimestamp = Timestamp.fromDate(endOfDay);

      // Query Firestore for songs detected on this date
      final snapshot =
          await _firestore
              .collection('detected_songs')
              .where('timestamp', isGreaterThanOrEqualTo: startTimestamp)
              .where('timestamp', isLessThanOrEqualTo: endTimestamp)
              .orderBy('timestamp', descending: true)
              .get();

      // Convert to List of DetectedSongModel
      final List<DetectedSongModel> songs = [];

      for (var doc in snapshot.docs) {
        DetectedSongModel song = DetectedSongModel.fromFirestore(doc);
        songs.add(song);
      }

      detectedSongs.value = songs;
    } catch (e) {
      print('Error fetching songs: $e');
    } finally {
      isLoading.value = false;
    }
  }

  String getUserName(String userId) {
    if (userMap.containsKey(userId)) {
      return userMap[userId]!.name;
    }
    return 'Unknown User';
  }

  // Format date to display in the UI
  String formatDate(DateTime date, String format) {
    return DateFormat(format).format(date);
  }

  // Check if the date is today
  bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  // Format timestamp for display
  String formatTimestamp(Timestamp timestamp) {
    return DateFormat('HH:mm').format(timestamp.toDate());
  }

}
