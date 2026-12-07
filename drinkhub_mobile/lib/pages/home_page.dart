
import 'package:flutter/material.dart';

import '../config/app_color.dart';
import '../models/category_model.dart';
import '../models/drink_model.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../widgets/category_item.dart';
import '../widgets/custom_bottom_navbar.dart';
import '../widgets/empty_state.dart';
import '../widgets/loading_widget.dart';
import '../widgets/product_card.dart';

import 'add_page.dart';
import 'cart_page.dart';
import 'detail_page.dart';
import 'profile_page.dart';
import 'edit_page.dart';

class HomePage extends StatefulWidget {
  final UserModel user;

  const HomePage({
    super.key,
    required this.user,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const Color forestGreen = Color(0xFF14432A);
  static const Color warmAccent = Color(0xFFD97724);
  static const Color softSurface = Color(0xFFFDFDFD);
  static const Color mutedText = Color(0xFF8A8F8C);
  static const Color charcoalInk = Color(0xFF1E2421);

  final ScrollController _scrollController = ScrollController();
  final FocusNode _searchFocusNode = FocusNode();

  List<DrinkModel> products = [];
  List<CategoryModel> categories = [];

  bool isLoading = true;
  String searchQuery = '';
  int? selectedCategory;
  int currentIndex = 0;

  bool get isAdmin => widget.user.role == 'admin';

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Route<T> _instantRoute<T>(Widget page) {
    return PageRouteBuilder<T>(
      pageBuilder: (_, __, ___) => page,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    );
  }

  Future<void> loadData() async {
    if (mounted) {
      setState(() => isLoading = true);
    }

    try {
      final productData = await ApiService.getProducts();
      final categoryData = await ApiService.getCategories();

      if (!mounted) return;

      setState(() {
        products = productData
            .map((e) => DrinkModel.fromJson(e))
            .toList();

        categories = categoryData
            .map((e) => CategoryModel.fromJson(e))
            .toList();

        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat data: $e'),
        ),
      );
    }
  }

  List<DrinkModel> get filteredProducts {
    return products.where((product) {
      final matchesSearch = product.name
          .toLowerCase()
          .contains(searchQuery.toLowerCase());

      final matchesCategory = selectedCategory == null ||
          product.categoryId == selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();
  }

  Future<void> openAddPage() async {
    final result = await Navigator.push(
      context,
      _instantRoute(const AddPage()),
    );

    if (result == true) {
      loadData();
    }
  }

  Future<void> openEditPage(DrinkModel product) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditPage(product: product),
      ),
    );

    if (result == true) {
      loadData();
    }
  }

  Future<void> deleteProduct(DrinkModel product) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Produk'),
        content: Text('Hapus ${product.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await ApiService.deleteProduct(product.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Produk berhasil dihapus'),
        ),
      );

      loadData();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus produk: $e'),
        ),
      );
    }
  }

  void changePage(int index) {
    if (index == 0) {
      setState(() => currentIndex = 0);
      return;
    }

    if (index == 1) {
      Navigator.push(
        context,
        _instantRoute(
          isAdmin ? const AddPage() : CartPage(user: widget.user),
        ),
      );
      return;
    }

    if (index == 2) {
      Navigator.push(
        context,
        _instantRoute(ProfilePage(user: widget.user)),
      );
    }
  }

  void _scrollToCatalog() {
    if (!_scrollController.hasClients) return;

    _scrollController.animateTo(
      240,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  Widget _buildTopWhiteFade() {
    final topPadding = MediaQuery.of(context).padding.top;

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: IgnorePointer(
        ignoring: true,
        child: Container(
          height: topPadding + 28,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withOpacity(0.72),
                Colors.white.withOpacity(0.28),
                Colors.white.withOpacity(0.0),
              ],
              stops: const [0.0, 0.55, 1.0],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopHeroOverlay() {
    return SizedBox(
      width: double.infinity,
      height: 270,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/HomePage.jpg',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              color: forestGreen,
              alignment: Alignment.center,
              child: const Icon(
                Icons.local_cafe_rounded,
                size: 56,
                color: Colors.white70,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  charcoalInk.withOpacity(0.35),
                  charcoalInk.withOpacity(0.35),
                  charcoalInk.withOpacity(0.82),
                ],
                stops: const [0.0, 0.45, 1.0],
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 14, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            'assets/images/maiden_seicha_logo_white.png',
                            width: 42,
                            height: 42,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Maiden Seicha',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.2,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      if (!isAdmin)
                        IconButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              _instantRoute(
                                CartPage(user: widget.user),
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.shopping_bag_outlined,
                            size: 22,
                            color: Colors.white,
                          ),
                        ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isAdmin
                            ? 'Kelola Menu\nMaiden Seicha'
                            : 'Fresh Matcha &\nTea Crafted Daily',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          height: 1.18,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Halo, ${widget.user.name}! Mau minum apa hari ini?',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          ElevatedButton(
                            onPressed: _scrollToCatalog,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: warmAccent,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 9,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Explore Menu',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton(
                            onPressed: () {
                              _scrollToCatalog();
                              _searchFocusNode.requestFocus();
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(
                                color: Colors.white.withOpacity(0.65),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 9,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Cari',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            RefreshIndicator(
              color: forestGreen,
              onRefresh: loadData,
              child: isLoading
                  ? const LoadingWidget()
                  : ListView(
                      controller: _scrollController,
                      padding: const EdgeInsets.only(bottom: 28),
                      children: [
                        _buildTopHeroOverlay(),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextField(
                                focusNode: _searchFocusNode,
                                onChanged: (value) {
                                  setState(() {
                                    searchQuery = value;
                                  });
                                },
                                decoration: InputDecoration(
                                  hintText: 'Cari menu matcha atau minuman...',
                                  hintStyle: const TextStyle(
                                    fontSize: 13.5,
                                    color: mutedText,
                                  ),
                                  prefixIcon: const Icon(
                                    Icons.search_rounded,
                                    color: mutedText,
                                    size: 20,
                                  ),
                                  filled: true,
                                  fillColor: softSurface,
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                    horizontal: 16,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: const BorderSide(
                                      color: Color(0xFFE6EAE7),
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: const BorderSide(
                                      color: forestGreen,
                                      width: 1.2,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              const Text(
                                'Kategori',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: charcoalInk,
                                ),
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                height: 40,
                                child: ListView(
                                  scrollDirection: Axis.horizontal,
                                  children: [
                                    GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          selectedCategory = null;
                                        });
                                      },
                                      child: Container(
                                        margin: const EdgeInsets.only(right: 8),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 18,
                                          vertical: 9,
                                        ),
                                        decoration: BoxDecoration(
                                          color: selectedCategory == null
                                              ? forestGreen
                                              : softSurface,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          border: Border.all(
                                            color: selectedCategory == null
                                                ? forestGreen
                                                : const Color(0xFFE2E6E3),
                                          ),
                                        ),
                                        child: Text(
                                          'Semua',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: selectedCategory == null
                                                ? Colors.white
                                                : charcoalInk,
                                          ),
                                        ),
                                      ),
                                    ),
                                    ...categories.map(
                                      (category) => Padding(
                                        padding:
                                            const EdgeInsets.only(right: 8),
                                        child: CategoryItem(
                                          category: category,
                                          selected:
                                              selectedCategory == category.id,
                                          onTap: () {
                                            setState(() {
                                              selectedCategory = category.id;
                                            });
                                          },
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 22),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Daftar Minuman',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                      color: charcoalInk,
                                    ),
                                  ),
                                  Text(
                                    '${filteredProducts.length} produk',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: mutedText,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              if (filteredProducts.isEmpty)
                                const SizedBox(
                                  height: 250,
                                  child: EmptyState(
                                    title: 'Produk tidak ditemukan',
                                    message: 'Belum ada produk yang sesuai.',
                                    icon: Icons.local_cafe_outlined,
                                  ),
                                )
                              else
                                GridView.builder(
                                  shrinkWrap: true,
                                  physics:
                                      const NeverScrollableScrollPhysics(),
                                  itemCount: filteredProducts.length,
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: 12,
                                    mainAxisSpacing: 12,
                                    childAspectRatio: 0.72,
                                  ),
                                  itemBuilder: (context, index) {
                                    final product =
                                        filteredProducts[index];

                                    return ProductCard(
                                      product: product,
                                      isAdmin: isAdmin,
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => DetailPage(
                                              product: product,
                                              isAdmin: isAdmin,
                                            ),
                                          ),
                                        ).then((_) => loadData());
                                      },
                                      onEdit: () =>
                                          openEditPage(product),
                                      onDelete: () =>
                                          deleteProduct(product),
                                    );
                                  },
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
            ),
            _buildTopWhiteFade(),
          ],
        ),
        bottomNavigationBar: CustomBottomNavbar(
          currentIndex: currentIndex,
          isAdmin: isAdmin,
          onTap: changePage,
        ),
        floatingActionButton: isAdmin
            ? FloatingActionButton(
                backgroundColor: AppColor.primary,
                foregroundColor: Colors.white,
                onPressed: openAddPage,
                child: const Icon(Icons.add),
              )
            : null,
      ),
    );
  }
}

