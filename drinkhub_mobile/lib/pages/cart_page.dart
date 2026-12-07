
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../config/app_color.dart';
import '../models/cart_model.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../widgets/custom_bottom_navbar.dart';
import '../widgets/empty_state.dart';
import '../widgets/loading_widget.dart';

import 'add_page.dart';
import 'home_page.dart';
import 'profile_page.dart';

class CartPage extends StatefulWidget {
  final UserModel? user;

  const CartPage({
    super.key,
    this.user,
  });

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  static const Color forestGreen = Color(0xFF14432A);
  static const Color buttonOlive = Color(0xFF505C1B);
  static const Color warmAccent = Color(0xFFD97724);
  static const Color softSurface = Color(0xFFFDFDFD);
  static const Color mutedText = Color(0xFF8A8F8C);
  static const Color charcoalInk = Color(0xFF1E2421);

  List<CartModel> carts = [];

  bool isLoading = true;
  bool isCheckingOut = false;

  int currentIndex = 1;

  bool get isAdmin =>
      widget.user?.role.toLowerCase() == 'admin';

  @override
  void initState() {
    super.initState();
    loadCart();
  }

  Route<T> _instantRoute<T>(Widget page) {
    return PageRouteBuilder<T>(
      pageBuilder: (_, __, ___) => page,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    );
  }

  String formatPrice(int price) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(price);
  }

  int get total {
    return carts.fold(
      0,
      (sum, item) => sum + item.subtotal,
    );
  }

  Future<void> loadCart() async {
    if (mounted) {
      setState(() => isLoading = true);
    }

    try {
      final data = await ApiService.getCart();

      if (!mounted) return;

      final parsedCarts = data
          .whereType<Map>()
          .map(
            (e) => CartModel.fromJson(
              Map<String, dynamic>.from(e),
            ),
          )
          .toList();

      setState(() {
        carts = parsedCarts;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal memuat keranjang: ${e.toString().replaceFirst('Exception: ', '')}',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> changeQuantity(
    CartModel item,
    int quantity,
  ) async {
    if (quantity < 1) {
      await removeItem(item);
      return;
    }

    try {
      await ApiService.updateCart(
        id: item.id,
        quantity: quantity,
      );

      await loadCart();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal mengubah jumlah: ${e.toString().replaceFirst('Exception: ', '')}',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> removeItem(CartModel item) async {
    try {
      await ApiService.deleteCart(item.id);

      await loadCart();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal menghapus produk: ${e.toString().replaceFirst('Exception: ', '')}',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> processCheckout() async {
    if (carts.isEmpty || isCheckingOut) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(
          'Konfirmasi Checkout',
          style: TextStyle(
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          'Apakah kamu yakin ingin memesan semua produk dengan total ${formatPrice(total)}?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: buttonOlive,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Pesan Sekarang'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    setState(() {
      isCheckingOut = true;
    });

    try {
      final result = await ApiService.checkout();

      if (!mounted) return;

      final data = result['data'];

      final code = data is Map
          ? data['code']?.toString() ?? '-'
          : '-';

      await loadCart();

      if (!mounted) return;

      setState(() {
        isCheckingOut = false;
      });

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          icon: const Icon(
            Icons.check_circle_outline,
            color: forestGreen,
            size: 48,
          ),
          title: const Text(
            'Pesanan Berhasil!',
            style: TextStyle(
              fontWeight: FontWeight.w800,
            ),
          ),
          content: Text(
            'Pesanan kamu berhasil dibuat.\n\nKode pesanan:\n$code',
            textAlign: TextAlign.center,
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: buttonOlive,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Selesai'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isCheckingOut = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Checkout gagal: ${e.toString().replaceFirst('Exception: ', '')}',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _goHome() {
    final activeUser = widget.user;

    if (activeUser != null) {
      Navigator.pushReplacement(
        context,
        _instantRoute(
          HomePage(user: activeUser),
        ),
      );

      return;
    }

    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  void _onNavbarTap(int index) {
    if (index == 1) return;

    if (index == 0) {
      _goHome();
      return;
    }

    if (index == 2 && widget.user != null) {
      Navigator.pushReplacement(
        context,
        _instantRoute(
          ProfilePage(user: widget.user!),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _goHome();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: charcoalInk,
          elevation: 0,
          scrolledUnderElevation: 0,
          title: const Text(
            'Keranjang Saya',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: charcoalInk,
            ),
          ),
        ),
        body: isLoading
            ? const LoadingWidget()
            : carts.isEmpty
                ? const EmptyState(
                    title: 'Keranjang masih kosong',
                    message: 'Tambahkan minuman favoritmu terlebih dahulu.',
                    icon: Icons.shopping_cart_outlined,
                  )
                : Column(
                    children: [
                      Expanded(
                        child: ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: carts.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final item = carts[index];

                            return Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: softSurface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: const Color(0xFFE6EAE7),
                                ),
                              ),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Container(
                                      width: 76,
                                      height: 76,
                                      color: Colors.white,
                                      child: item.product.imageUrl != null &&
                                              item.product.imageUrl!.isNotEmpty
                                          ? Image.network(
                                              item.product.imageUrl!,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) {
                                                return const Icon(
                                                  Icons.local_cafe_rounded,
                                                  color: forestGreen,
                                                );
                                              },
                                            )
                                          : const Icon(
                                              Icons.local_cafe_rounded,
                                              color: forestGreen,
                                            ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.product.name,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w700,
                                            color: charcoalInk,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          formatPrice(item.product.price),
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w600,
                                            color: forestGreen,
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        Row(
                                          children: [
                                            _quantityButton(
                                              Icons.remove,
                                              () => changeQuantity(
                                                item,
                                                item.quantity - 1,
                                              ),
                                            ),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 12,
                                              ),
                                              child: Text(
                                                '${item.quantity}',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  color: charcoalInk,
                                                ),
                                              ),
                                            ),
                                            _quantityButton(
                                              Icons.add,
                                              () => changeQuantity(
                                                item,
                                                item.quantity + 1,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () => removeItem(item),
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      color: AppColor.danger,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.fromLTRB(
                          20,
                          16,
                          20,
                          22,
                        ),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          border: Border(
                            top: BorderSide(
                              color: Color(0xFFE6EAE7),
                            ),
                          ),
                        ),
                        child: SafeArea(
                          top: false,
                          child: Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Total Belanja',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: mutedText,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    formatPrice(total),
                                    style: const TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w800,
                                      color: warmAccent,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(
                                height: 46,
                                child: ElevatedButton(
                                  onPressed: isCheckingOut
                                      ? null
                                      : processCheckout,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: buttonOlive,
                                    disabledBackgroundColor:
                                        buttonOlive.withValues(alpha: 0.5),
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 22,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: isCheckingOut
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Text(
                                          'Checkout',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
        bottomNavigationBar: widget.user != null
            ? CustomBottomNavbar(
                currentIndex: currentIndex,
                isAdmin: isAdmin,
                onTap: _onNavbarTap,
              )
            : null,
      ),
    );
  }

  Widget _quantityButton(
    IconData icon,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(
            color: const Color(0xFFD9DFDC),
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 16,
          color: charcoalInk,
        ),
      ),
    );
  }
}
