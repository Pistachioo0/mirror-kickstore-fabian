import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:e_commerce/app/core/theme/app_colors.dart';
import 'package:e_commerce/app/routes/app_pages.dart';
import 'package:e_commerce/app/core/services/auth_service.dart';
import '../controllers/home_controller.dart';
import 'components/product_card.dart';
import 'components/promo_banner.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(color: const Color.fromARGB(255, 255, 17, 0), borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.sports_basketball, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 10),
            RichText(
              text: TextSpan(
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                children: const [
                  TextSpan(text: 'Hoops'),
                  TextSpan(text: 'Point', style: TextStyle(color: Color.fromARGB(255, 225, 44, 44))),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Obx(() {
            final isLoggedIn = Get.isRegistered<AuthService>() && AuthService.to.isLoggedIn.value;
            return IconButton(
              tooltip: isLoggedIn ? 'Profil Akun' : 'Masuk',
              icon: Icon(isLoggedIn ? Icons.account_circle : Icons.person_outline, color: isLoggedIn ? AppColors.primary : null),
              onPressed: () {
                if (isLoggedIn) { _showAccountBottomSheet(context); } else { Get.toNamed(Routes.LOGIN); }
              },
            );
          }),
          IconButton(tooltip: 'Wishlist Favorit', icon: const Icon(Icons.favorite_border_rounded), onPressed: () => Get.toNamed(Routes.WISHLIST)),
          IconButton(tooltip: 'Ganti Tema', icon: Icon(isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded, color: isDark ? AppColors.accent : AppColors.lightTextPrimary),
            onPressed: () { if (Get.isDarkMode) { Get.changeThemeMode(ThemeMode.light); } else { Get.changeThemeMode(ThemeMode.dark); } },
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(tooltip: 'Keranjang Belanja', icon: const Icon(Icons.shopping_bag_outlined), onPressed: () => Get.toNamed(Routes.CART)),
              Obx(() {
                final count = controller.cartCount;
                if (count == 0) return const SizedBox.shrink();
                return Positioned(
                  right: 8, top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(color: AppColors.error, shape: BoxShape.circle),
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                    child: Text('$count', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                  ),
                );
              }),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: controller.fetchProducts,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // SEARCH BAR BARU (Sesi 11)
              Container(
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: TextField(
                  controller: controller.searchController,
                  onChanged: controller.onSearchChanged,
                  decoration: InputDecoration(
                    hintText: 'Cari sepatu impianmu...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: Obx(() => Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (controller.searchQuery.value.isNotEmpty)
                          IconButton(icon: const Icon(Icons.close_rounded, size: 20), onPressed: controller.clearSearch),
                        IconButton(
                          icon: Icon(Icons.tune_rounded, color: controller.sortBy.value != 'default' ? AppColors.primary : null),
                          onPressed: () => _showFilterSortBottomSheet(context),
                        ),
                      ],
                    )),
                    border: InputBorder.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const PromoBanner(),
              const SizedBox(height: 20),

              // KATEGORI
              Obx(() => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: controller.categories.map((category) {
                    final isSelected = controller.selectedCategory.value == category;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(category),
                        selected: isSelected,
                        onSelected: (_) => controller.changeCategory(category),
                        selectedColor: const Color.fromARGB(255, 255, 0, 0),
                        labelStyle: TextStyle(fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500, color: isSelected ? Colors.white : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)),
                        backgroundColor: isDark ? AppColors.darkSurfaceCard : Colors.white,
                        side: BorderSide(color: isSelected ? const Color.fromARGB(255, 255, 0, 0) : (isDark ? AppColors.darkBorder : AppColors.lightBorder)),
                      ),
                    );
                  }).toList(),
                ),
              )),
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Katalog Sneakers', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary)),
                  Obx(() => Text('${controller.filteredProducts.length} Produk', style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary))),
                ],
              ),
              const SizedBox(height: 12),

              // GRID PRODUK & EMPTY STATE
              Obx(() {
                if (controller.isLoading.value && controller.products.isEmpty) {
                  return const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()));
                }

                final items = controller.filteredProducts;
                if (items.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(40),
                      child: Column(
                        children: [
                          Icon(Icons.search_off_rounded, size: 80, color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted),
                          const SizedBox(height: 16),
                          Text('Sepatu Tidak Ditemukan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary)),
                          const SizedBox(height: 8),
                          Text('Coba kata kunci lain atau reset filter', textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)),
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: () { FocusScope.of(context).unfocus(); controller.resetFilters(); },
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Reset Pencarian & Filter'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: items.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.68, crossAxisSpacing: 12, mainAxisSpacing: 12),
                  itemBuilder: (context, index) {
                    final product = items[index];
                    return Obx(() {
                      final isFav = controller.isFavorite(product.id);
                      return ProductCard(
                        title: product.name,
                        category: product.category,
                        price: product.formattedPrice,
                        rating: product.rating,
                        imageUrl: product.imageUrl,
                        isFavorite: isFav,
                        onAddToCart: () => _showQuickSizeBottomSheet(context, product), // Panggil Quick Size
                        onToggleFavorite: () => controller.toggleFavorite(product.id),
                        onTap: () => controller.openDetail(product),
                      );
                    });
                  },
                );
              }),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  void _showFilterSortBottomSheet(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sortOptions = [
      {'key': 'default', 'label': 'Paling Sesuai', 'icon': Icons.star_border_rounded},
      {'key': 'price_low', 'label': 'Harga: Terendah ke Tertinggi', 'icon': Icons.trending_up},
      {'key': 'price_high', 'label': 'Harga: Tertinggi ke Terendah', 'icon': Icons.trending_down},
      {'key': 'rating', 'label': 'Rating Tertinggi', 'icon': Icons.star_rounded},
    ];

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: isDark ? AppColors.darkSurface : Colors.white, borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade400, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 20),
            Text('Urutkan Produk', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary)),
            const SizedBox(height: 12),
            ...sortOptions.map((opt) {
              final isSelected = controller.sortBy.value == opt['key'];
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(opt['icon'] as IconData, color: isSelected ? AppColors.primary : (isDark ? Colors.white70 : Colors.black54)),
                title: Text(opt['label'] as String, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, color: isSelected ? AppColors.primary : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary))),
                trailing: isSelected ? const Icon(Icons.check_circle, color: AppColors.primary) : null,
                onTap: () { controller.setSortBy(opt['key'] as String); Get.back(); },
              );
            }).toList(),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  void _showQuickSizeBottomSheet(BuildContext context, dynamic product) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedSize = 42.obs;
    final qty = 1.obs;

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: isDark ? AppColors.darkSurface : Colors.white, borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade400, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 16),
            Text(product.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(product.formattedPrice, style: const TextStyle(fontSize: 14, color: AppColors.primary, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            const Text('Pilih Ukuran (EU):', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Obx(() => Wrap(
              spacing: 8,
              children: [39, 40, 41, 42, 43, 44].map((size) {
                final isSelected = selectedSize.value == size;
                return ChoiceChip(
                  label: Text('$size'),
                  selected: isSelected,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(color: isSelected ? Colors.white : null),
                  onSelected: (_) => selectedSize.value = size,
                );
              }).toList(),
            )),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Jumlah:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                Obx(() => Row(
                  children: [
                    IconButton(icon: const Icon(Icons.remove_rounded), onPressed: () { if (qty.value > 1) qty.value--; }),
                    Text('${qty.value}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    IconButton(icon: const Icon(Icons.add_rounded), onPressed: () => qty.value++),
                  ],
                )),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.add_shopping_cart_rounded),
                label: const Text('Tambah ke Keranjang'),
                onPressed: () async {
                  await controller.cartController.addItemAsync(product, quantity: qty.value, size: selectedSize.value.toString());
                  Get.back();
                  Get.snackbar('Berhasil', '${product.name} (Size ${selectedSize.value}) ×${qty.value} ditambahkan', snackPosition: SnackPosition.BOTTOM, backgroundColor: AppColors.success, colorText: Colors.white);
                },
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  void _showAccountBottomSheet(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final auth = AuthService.to;

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: isDark ? AppColors.darkSurface : Colors.white, borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade400, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 20),
            const CircleAvatar(radius: 35, backgroundColor: AppColors.primary, child: Icon(Icons.person, size: 40, color: Colors.white)),
            const SizedBox(height: 12),
            const Text('Akun Terautentikasi', style: TextStyle(fontSize: 12, color: AppColors.success, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(auth.currentUserEmail.value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _quickAction(Icons.receipt_long, 'Pesanan', () { Get.back(); Get.toNamed(Routes.ORDERS); }),
                _quickAction(Icons.favorite, 'Wishlist', () { Get.back(); Get.toNamed(Routes.WISHLIST); }),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Get.back();
                  Get.defaultDialog(
                    title: 'Keluar Akun?',
                    middleText: 'Apakah Anda yakin ingin keluar dari akun ini?',
                    textCancel: 'Batal', textConfirm: 'Ya, Keluar', confirmTextColor: Colors.white, buttonColor: AppColors.error,
                    onConfirm: () async { Get.back(); await auth.logout(); Get.offAllNamed(Routes.HOME); },
                  );
                },
                icon: const Icon(Icons.logout), label: const Text('Keluar dari Akun'),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 12)),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _quickAction(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          CircleAvatar(radius: 24, backgroundColor: AppColors.primary.withAlpha(30), child: Icon(icon, color: AppColors.primary)),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}
