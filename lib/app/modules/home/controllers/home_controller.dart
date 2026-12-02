import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/network/result.dart';
import '../../../data/models/product_model.dart';
import '../../../data/repository/product_repository.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../../routes/app_pages.dart';

class HomeController extends GetxController {
  final ProductRepository _productRepository;

  HomeController(this._productRepository);

  // === Sesi 2: State Kategori & Favorit ===
  final selectedCategory = 'Semua'.obs;
  final favoriteIds = <String>{}.obs;

  // === Sesi 5: State Jaringan ===
  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final products = <ProductModel>[].obs;

  // === Sesi 11: State Pencarian & Sorting ===
  final searchQuery = ''.obs;
  final sortBy = 'default'.obs;
  final searchController = TextEditingController();
  Worker? _debounceWorker;

  CartController get cartController {
    if (Get.isRegistered<CartController>()) {
      return Get.find<CartController>();
    }
    return Get.put(CartController());
  }

  int get cartCount => cartController.totalItemCount;

  final List<String> categories = [
    'Semua', 'Lifestyle', 'Running', 'Basketball', 'Skate', 'Casual',
  ];

  final List<ProductModel> _initialFallbackProducts = [
    ProductModel(id: 'p1', name: 'Nike Air Jordan 1 Retro High', category: 'Basketball', price: 2499000, rating: 4.9, imageUrl: 'https://images.unsplash.com/photo-1552346154-21d32810aba3?w=500&q=80'),
    ProductModel(id: 'p2', name: 'Nike Air Force 1 07 Triple White', category: 'Lifestyle', price: 1549000, rating: 4.8, imageUrl: 'https://images.unsplash.com/photo-1595950653106-6c9ebd614d3a?w=500&q=80'),
    ProductModel(id: 'p3', name: 'Adidas Ultraboost Light Running', category: 'Running', price: 2899000, rating: 4.7, imageUrl: 'https://images.unsplash.com/photo-1584735935682-2f2b69dff9d2?w=500&q=80'),
  ];

  @override
  void onInit() {
    super.onInit();

    // Sesi 11: Debounce worker — eksekusi hanya setelah 300ms berhenti mengetik
    _debounceWorker = debounce(
      searchQuery,
      (_) {
        // Trigger UI: filteredProducts otomatis ter-rebuild
        print('>>> Search debounced: ${searchQuery.value}');
      },
      time: const Duration(milliseconds: 300),
    );

    favoriteIds.assignAll(_productRepository.getWishlist().map((e) => e.id));
    fetchProducts();
  }

  @override
  void onClose() {
    searchController.dispose();
    _debounceWorker?.dispose();
    super.onClose();
  }

  Future<void> fetchProducts() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final result = await _productRepository.fetchProducts();
      switch (result) {
        case Success(data: final remoteProducts):
          if (remoteProducts.isNotEmpty) products.assignAll(remoteProducts);
          Get.snackbar('Katalog Berhasil Diperbarui', 'Berhasil mengunduh ${remoteProducts.length} sepatu terbaru!',
            snackPosition: SnackPosition.BOTTOM, backgroundColor: const Color(0xFF10B981),
            colorText: Colors.white, margin: const EdgeInsets.all(16), duration: const Duration(seconds: 2),
            icon: const Icon(Icons.cloud_done_rounded, color: Colors.white));
        case Failure(error: final error):
          errorMessage.value = error;
          if (products.isEmpty) products.assignAll(_initialFallbackProducts);
          Get.snackbar('Mode Offline', 'Koneksi terputus. Menampilkan data cache.',
            snackPosition: SnackPosition.BOTTOM, backgroundColor: const Color(0xFFEF4444),
            colorText: Colors.white, margin: const EdgeInsets.all(16), duration: const Duration(seconds: 2));
      }
    } catch (e) {
      errorMessage.value = e.toString();
      if (products.isEmpty) products.assignAll(_initialFallbackProducts);
    } finally {
      isLoading.value = false;
    }
  }

  // === Sesi 11: Getter Gabungan (Kategori + Pencarian + Sorting) ===
  List<ProductModel> get filteredProducts {
    List<ProductModel> list = products.toList();

    // 1. Filter Kategori
    if (selectedCategory.value != 'Semua') {
      list = list.where((p) => p.category.toLowerCase() == selectedCategory.value.toLowerCase()).toList();
    }

    // 2. Filter Pencarian
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isNotEmpty) {
      list = list.where((p) =>
        p.name.toLowerCase().contains(query) ||
        p.description.toLowerCase().contains(query),
      ).toList();
    }

    // 3. Sorting
    switch (sortBy.value) {
      case 'price_low':
        list.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_high':
        list.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'rating':
        list.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      default:
        break;
    }

    return list;
  }

  void changeCategory(String category) => selectedCategory.value = category;

  bool isFavorite(String id) => favoriteIds.contains(id);

  Future<void> toggleFavorite(String productId) async {
    final product = products.firstWhereOrNull((p) => p.id == productId);
    if (product == null) return;
    final isNowFav = await _productRepository.toggleWishlist(product);
    if (isNowFav) {
      favoriteIds.add(productId);
    } else {
      favoriteIds.remove(productId);
    }
  }

  void addToCart(ProductModel product) {
    cartController.addItemAsync(product);
  }

  void openDetail(ProductModel product) {
    Get.toNamed(Routes.DETAIL, arguments: product);
  }

  // === Sesi 11: Helper Pencarian & Filter ===
  void onSearchChanged(String value) => searchQuery.value = value;

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
  }

  void setSortBy(String sortOption) => sortBy.value = sortOption;

  void resetFilters() {
    clearSearch();
    selectedCategory.value = 'Semua';
    sortBy.value = 'default';
  }
}
