import 'package:get_storage/get_storage.dart';

class GLocalStorage {
  static final GLocalStorage _instance = GLocalStorage._internal();

  factory GLocalStorage() {
    return _instance;
  }

  GLocalStorage._internal();

  final _storage = GetStorage();

  /// Ensure GetStorage is initialized
  Future<void> init() async {
    await GetStorage.init();
  }

  Future<void> saveData<T>(String key, T value) async {
    await _storage.write(key, value);
  }

  T? readData<T>(String key) {
    return _storage.read<T>(key);
  }

  Future<void> removeData(String key) async {
    await _storage.remove(key);
  }

  Future<void> clearAll() async {
    await _storage.erase();
  }


  /// Checks if data exists for the given key
  bool hasData(String key) {
    return _storage.hasData(key);
  }

  void printAllData() {
    print(_storage.getKeys());
    print(_storage.getValues());
  }

  /// Checks if data exists for the given StorageKey enum
  

}

class StorageKey {
  static const String isLogin = 'userLogin';
  static const String userCredential = 'userCredential';
}

/// *** *** *** *** *** Example *** *** *** *** *** ///

// LocalStorage localStorage = LocalStorage();
//
// // Save data
// localStorage.saveData('username', 'JohnDoe');
//
// // Read data
// String? username = localStorage.readData<String>('username');
// print('Username: $username'); // Output: Username: JohnDoe
//
// // Remove data
// localStorage.removeData('username');
//
// // Clear all data
// localStorage.clearAll();
