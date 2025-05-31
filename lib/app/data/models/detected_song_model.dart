import 'package:cloud_firestore/cloud_firestore.dart';

class DetectedSongModel {
  final String id;
  final String userId;
  final String title;
  final String artist;
  final String album;
  final Timestamp timestamp;

  DetectedSongModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.artist,
    required this.album,
    required this.timestamp,
  });

  // Factory constructor to create a DetectedSongModel from a Firestore document
  factory DetectedSongModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return DetectedSongModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      title: data['title'] ?? '',
      artist: data['artist'] ?? '',
      album: data['album'] ?? '',
      timestamp: data['timestamp'] ?? Timestamp.now(),
    );
  }

  // Convert DetectedSongModel to a Map for storing in Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'title': title,
      'artist': artist,
      'album': album,
      'timestamp': timestamp,
    };
  }

  // Factory constructor to create a DetectedSongModel from ACRCloudResponseMusicItem
  factory DetectedSongModel.fromACRCloudMusic(
    String userId,
    dynamic musicItem,
  ) {
    return DetectedSongModel(
      id: '',
      userId: userId, 
      title: musicItem.title ?? '',
      artist:
          musicItem.artists.isNotEmpty
              ? musicItem.artists.first.name
              : 'Unknown Artist',
      album:
          musicItem.album != null && musicItem.album.name.isNotEmpty
              ? musicItem.album.name
              : 'Unknown Album',
      timestamp: Timestamp.now(),
    );
  }

  // Create a copy of the current model with updated fields
  DetectedSongModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? artist,
    String? album,
    Timestamp? timestamp,
  }) {
    return DetectedSongModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  String toString() {
    return 'DetectedSongModel(id: $id, title: $title, artist: $artist, album: $album)';
  }
}
