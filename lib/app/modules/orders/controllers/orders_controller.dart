import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../../../data/models/order_model.dart';

class OrdersController extends GetxController {
  final orders = <OrderModel>[].obs;
  final isLoading = true.obs;
  final selectedTabIndex = 0.obs;

  StreamSubscription? _ordersSubscription;
  final db = FirebaseFirestore.instance;

  @override
  void onInit() {
    super.onInit();
    initOrderStream();
  }

  void initOrderStream() {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      isLoading.value = false;
      return;
    }

    _ordersSubscription = db
        .collection('orders')
        .where('userId', isEqualTo: currentUser.uid)
        .snapshots()
        .listen(
          (snapshot) {
            final fetched = snapshot.docs.map((doc) {
              return OrderModel.fromMap(doc.data(), doc.id);
            }).toList();

            fetched.sort((a, b) => b.createdAt.compareTo(a.createdAt));
            orders.assignAll(fetched);
            isLoading.value = false;
          },
          onError: (e) {
            isLoading.value = false;
          },
        );
  }

  List<OrderModel> get filteredOrders {
    if (selectedTabIndex.value == 0) return orders;
    if (selectedTabIndex.value == 1) {
      return orders.where((o) => o.status == 'Diproses').toList();
    }
    if (selectedTabIndex.value == 2) {
      return orders.where((o) => o.status == 'Dikirim').toList();
    }
    return orders.where((o) => o.status == 'Selesai').toList();
  }

  @override
  void onClose() {
    _ordersSubscription?.cancel();
    super.onClose();
  }
}
