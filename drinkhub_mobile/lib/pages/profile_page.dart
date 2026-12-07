
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../config/app_color.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../widgets/custom_bottom_navbar.dart';

import 'add_page.dart';
import 'cart_page.dart';
import 'home_page.dart';

class ProfilePage extends StatefulWidget {
  final UserModel user;

  const ProfilePage({
    super.key,
    required this.user,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  static const Color forestGreen = Color(0xFF14432A);
  static const Color buttonOlive = Color(0xFF505C1B);
  static const Color warmAccent = Color(0xFFD97724);
  static const Color softSurface = Color(0xFFFDFDFD);
  static const Color blushCream = Color(0xFFF6F4EC);
  static const Color mutedText = Color(0xFF8A8F8C);
  static const Color charcoalInk = Color(0xFF1E2421);

  Map<String, dynamic>? profile;

  bool isLoading = true;
  bool isOrdersLoading = true;

  int currentIndex = 2;

  List<Map<String, dynamic>> orderHistory = [];

  bool get isAdmin =>
      widget.user.role.toLowerCase() == 'admin';

  @override
  void initState() {
    super.initState();

    loadProfile();
    loadOrderHistory();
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

  String formatDate(dynamic value) {
    if (value == null) return '-';

    try {
      final date = DateTime.parse(value.toString());

      return DateFormat(
        'dd MMM yyyy',
        'id_ID',
      ).format(date);
    } catch (_) {
      return value.toString();
    }
  }

  int _parseInt(
    dynamic value, {
    int fallback = 0,
  }) {
    if (value == null) return fallback;

    if (value is int) return value;

    if (value is num) return value.toInt();

    return int.tryParse(
          value.toString().trim(),
        ) ??
        fallback;
  }

  Future<void> loadProfile() async {
    try {
      final data = await ApiService.getProfile();

      if (!mounted) return;

      setState(() {
        profile = data;
        isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> loadOrderHistory() async {
    if (mounted) {
      setState(() {
        isOrdersLoading = true;
      });
    }

    try {
      final data = await ApiService.getOrders();

      final parsedOrders = <Map<String, dynamic>>[];

      for (final entry in data) {
        if (entry is! Map) continue;

        final map = Map<String, dynamic>.from(entry);

        final parsedItems = <Map<String, dynamic>>[];

        final rawItems = map['items'];

        if (rawItems is Iterable) {
          for (final subEntry in rawItems) {
            if (subEntry is! Map) continue;

            final itemMap = Map<String, dynamic>.from(
              subEntry,
            );

            parsedItems.add({
              'name': (
                itemMap['name'] ??
                itemMap['product_name'] ??
                'Minuman'
              ).toString(),

              'qty': _parseInt(
                itemMap['qty'] ?? itemMap['quantity'],
                fallback: 1,
              ),

              'price': _parseInt(
                itemMap['price'],
              ),
            });
          }
        }

        parsedOrders.add({
          'id': map['id'],
          'code': (
            map['code'] ??
            map['order_code'] ??
            'MS-${map['id'] ?? ''}'
          ).toString(),

          'date': map['date'] ?? map['created_at'],

          'status': (
            map['status'] ?? 'Diproses'
          ).toString(),

          'total': _parseInt(
            map['total'] ?? map['total_price'],
          ),

          'customer_name': (
            map['customer_name'] ?? ''
          ).toString(),

          'customer_email': (
            map['customer_email'] ?? ''
          ).toString(),

          'items': parsedItems,
        });
      }

      if (!mounted) return;

      setState(() {
        orderHistory = parsedOrders;
        isOrdersLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        orderHistory = [];
        isOrdersLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal memuat riwayat pesanan: ${e.toString().replaceFirst('Exception: ', '')}',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout'),
        content: const Text(
          'Apakah kamu yakin ingin keluar?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await ApiService.clearToken();

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      '/login',
      (route) => false,
    );
  }

  void _goHome() {
    Navigator.pushReplacement(
      context,
      _instantRoute(
        HomePage(user: widget.user),
      ),
    );
  }

  void _onNavbarTap(int index) {
    if (index == 2) return;

    if (index == 0) {
      _goHome();
      return;
    }

    if (index == 1) {
      Navigator.pushReplacement(
        context,
        _instantRoute(
          isAdmin
              ? const AddPage()
              : CartPage(user: widget.user),
        ),
      );
    }
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 2,
      ),
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: blushCream,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(
          icon,
          color: forestGreen,
          size: 20,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          color: mutedText,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          fontSize: 14.5,
          color: charcoalInk,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildHistoryCard(
    Map<String, dynamic> order,
  ) {
    final itemLabels = <String>[];

    final rawItems = order['items'];

    if (rawItems is Iterable) {
      for (final entry in rawItems) {
        if (entry is Map) {
          final item = Map<String, dynamic>.from(entry);

          itemLabels.add(
            '${item['qty'] ?? 1}x ${item['name'] ?? 'Minuman'}',
          );
        }
      }
    }

    final itemsText = itemLabels.isNotEmpty
        ? itemLabels.join(', ')
        : 'Detail produk tidak tersedia';

    final status = order['status'].toString();

    final isFinished =
        status.toLowerCase() == 'selesai';

    final statusColor = isFinished
        ? forestGreen
        : warmAccent;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: softSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE6EAE7),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  (order['code'] ?? '').toString(),
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: charcoalInk,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 4),

          Text(
            formatDate(order['date']),
            style: const TextStyle(
              fontSize: 11.5,
              color: mutedText,
            ),
          ),

          if (isAdmin) ...[
            const SizedBox(height: 8),

            Row(
              children: [
                const Icon(
                  Icons.person_outline,
                  size: 15,
                  color: forestGreen,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    'Pemesan: ${order['customer_name'] ?? '-'}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: charcoalInk,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 3),

            Padding(
              padding: const EdgeInsets.only(left: 20),
              child: Text(
                (order['customer_email'] ?? '').toString(),
                style: const TextStyle(
                  fontSize: 11,
                  color: mutedText,
                ),
              ),
            ),
          ],

          const SizedBox(height: 8),

          Text(
            itemsText,
            style: const TextStyle(
              fontSize: 13,
              color: charcoalInk,
              height: 1.35,
            ),
          ),

          const Divider(
            height: 18,
            color: Color(0xFFECEFED),
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(
                  fontSize: 12.5,
                  color: mutedText,
                ),
              ),
              Text(
                formatPrice(
                  _parseInt(order['total']),
                ),
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: warmAccent,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyHistory() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 28,
      ),
      decoration: BoxDecoration(
        color: softSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE6EAE7),
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 42,
            color: mutedText.withValues(alpha: 0.7),
          ),
          const SizedBox(height: 10),
          Text(
            isAdmin
                ? 'Belum ada pesanan masuk'
                : 'Belum ada riwayat pesanan',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: charcoalInk,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isAdmin
                ? 'Pesanan dari User akan muncul di sini.'
                : 'Pesanan yang kamu buat akan muncul di sini.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: mutedText,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name =
        profile?['name']?.toString() ?? widget.user.name;

    final email =
        profile?['email']?.toString() ?? widget.user.email;

    final role =
        profile?['role']?.toString() ?? widget.user.role;

    int totalSpent = 0;

    for (final order in orderHistory) {
      totalSpent += _parseInt(order['total']);
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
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
            'Profil Saya',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: charcoalInk,
            ),
          ),
        ),

        body: isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  color: AppColor.primary,
                ),
              )
            : RefreshIndicator(
                color: forestGreen,
                onRefresh: () async {
                  await Future.wait([
                    loadProfile(),
                    loadOrderHistory(),
                  ]);
                },
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    16,
                    10,
                    16,
                    28,
                  ),
                  children: [
                    // PROFILE HEADER

                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: blushCream,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: const Color(0xFFE8E4D8),
                        ),
                      ),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 44,
                            backgroundColor: forestGreen,
                            child: Text(
                              name.isNotEmpty
                                  ? name[0].toUpperCase()
                                  : 'F',
                              style: const TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),

                          const SizedBox(height: 14),

                          Text(
                            name,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              color: charcoalInk,
                            ),
                          ),

                          const SizedBox(height: 4),

                          Text(
                            email,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 13,
                              color: mutedText,
                            ),
                          ),

                          const SizedBox(height: 12),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: buttonOlive.withValues(
                                alpha: 0.12,
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              role.toUpperCase(),
                              style: const TextStyle(
                                color: buttonOlive,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.7,
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                    horizontal: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        isOrdersLoading
                                            ? '-'
                                            : '${orderHistory.length}',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                          color: forestGreen,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      const Text(
                                        'Pesanan',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: mutedText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(width: 10),

                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                    horizontal: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        isOrdersLoading
                                            ? '-'
                                            : formatPrice(totalSpent),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w800,
                                          color: warmAccent,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        isAdmin
                                            ? 'Total Penjualan'
                                            : 'Total Pesanan',
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          color: mutedText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ACCOUNT INFORMATION

                    Container(
                      decoration: BoxDecoration(
                        color: softSurface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFFE6EAE7),
                        ),
                      ),
                      child: Column(
                        children: [
                          _buildInfoTile(
                            icon: Icons.person_outline,
                            title: 'Nama',
                            subtitle: name,
                          ),

                          const Divider(
                            height: 1,
                            indent: 14,
                            endIndent: 14,
                          ),

                          _buildInfoTile(
                            icon: Icons.email_outlined,
                            title: 'Email',
                            subtitle: email,
                          ),

                          const Divider(
                            height: 1,
                            indent: 14,
                            endIndent: 14,
                          ),

                          _buildInfoTile(
                            icon: Icons.badge_outlined,
                            title: 'Role',
                            subtitle: role,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 22),

                    // ORDER HISTORY TITLE

                    Text(
                      isAdmin
                          ? 'History Pesanan Masuk'
                          : 'History Pesanan Saya',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: charcoalInk,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // ORDER HISTORY

                    if (isOrdersLoading)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 28),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColor.primary,
                          ),
                        ),
                      )
                    else if (orderHistory.isEmpty)
                      _buildEmptyHistory()
                    else
                      for (final order in orderHistory)
                        _buildHistoryCard(order),

                    const SizedBox(height: 14),

                    // LOGOUT

                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: logout,
                        icon: const Icon(
                          Icons.logout,
                          color: AppColor.danger,
                        ),
                        label: const Text(
                          'Logout',
                          style: TextStyle(
                            color: AppColor.danger,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            vertical: 14,
                          ),
                          side: const BorderSide(
                            color: AppColor.danger,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

        bottomNavigationBar: CustomBottomNavbar(
          currentIndex: currentIndex,
          isAdmin: isAdmin,
          onTap: _onNavbarTap,
        ),
      ),
    );
  }
}
