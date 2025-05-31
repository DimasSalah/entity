import 'package:get/get.dart';
import 'package:entity/app/data/services/auth_service.dart';

class InitialBinding implements Bindings {
  @override
  void dependencies() {
    // Register services
    print('InitialBinding');
    Get.put(AuthService(), permanent: true);
  }
}
