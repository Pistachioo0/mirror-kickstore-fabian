import 'package:get/get.dart';
import '../../cart/controllers/cart_controller.dart';
import '../controllers/checkout_controller.dart';

class CheckoutBinding extends Bindings {
  @override
  void dependencies() {
    // Pastikan CartController tersedia agar CheckoutController bisa ambil datanya
    if (!Get.isRegistered<CartController>()) {
      Get.lazyPut<CartController>(() => CartController());
    }
    Get.lazyPut<CheckoutController>(() => CheckoutController());
  }
}
