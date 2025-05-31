import 'package:get/get.dart';

import '../../../../core/local_storage/storage_utility.dart';
import '../../../routes/app_pages.dart';

class SplashController extends GetxController {
  final GLocalStorage _storage = GLocalStorage();

  RxBool isLogin = false.obs;

  @override
  void onInit() {
    super.onInit();
    isLogin.value = _storage.readData<bool>(StorageKey.isLogin) ?? false;
  }

  @override
  void onReady() {
    super.onReady();
    if (isLogin.value) {
      Get.offAllNamed(Routes.HOME);
    } else {
      Get.offAllNamed(Routes.AUTH);
    }
  }
}
