import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../config/app_color.dart';
import '../models/drink_model.dart';
import '../services/api_service.dart';
import 'cart_page.dart';
import 'edit_page.dart';

class DetailPage extends StatefulWidget {
  final DrinkModel product;
  final bool isAdmin;

  const DetailPage({
    super.key,
    required this.product,
    this.isAdmin = false,
  });

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  static const Color forestGreen = Color(0xFF14432A);
  static const Color buttonOlive = Color(0xFF505C1B);
  static const Color warmAccent = Color(0xFFD97724);
  static const Color softSurface = Color(0xFFFDFDFD);
  static const Color mutedText = Color(0xFF8A8F8C);
  static const Color charcoalInk = Color(0xFF1E2421);

  int _quantity = 1;
  bool _isSubmitting = false;

  String _formatPrice(int price) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(price);
  }

  void _decrementQty() {
    if (_quantity > 1) {
      setState(() => _quantity--);
    }
  }

  void _incrementQty() {
    if (_quantity < widget.product.stock) {
      setState(() => _quantity++);
    }
  }

  Future<void> _addToCart({bool goToCart = false}) async {
    if (widget.product.stock <= 0 || _isSubmitting) return;

    setState(() => _isSubmitting = true);
    try {
      await ApiService.addToCart(
        productId: widget.product.id,
        quantity: _quantity,
      );

      if (!mounted) return;

      if (goToCart) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CartPage()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${_quantity}x ${widget.product.name} ditambahkan ke keranjang',
            ),
            backgroundColor: buttonOlive,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal menambahkan produk: ${e.toString().replaceFirst('Exception: ', '')}',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final hasImage = product.imageUrl != null && product.imageUrl!.isNotEmpty;
    final totalPrice = product.price * _quantity;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: charcoalInk,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Maiden Seicha',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: charcoalInk,
          ),
        ),
        actions: [
          if (!widget.isAdmin)
            IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CartPage()),
                );
              },
              icon: const Icon(Icons.shopping_bag_outlined, size: 22),
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                height: 290,
                decoration: BoxDecoration(
                  color: softSurface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFECEFED)),
                ),
                clipBehavior: Clip.antiAlias,
                child: hasImage
                    ? Image.network(
                        product.imageUrl!,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Center(
                          child: Icon(
                            Icons.local_cafe_rounded,
                            size: 84,
                            color: forestGreen,
                          ),
                        ),
                      )
                    : const Center(
                        child: Icon(
                          Icons.local_cafe_rounded,
                          size: 84,
                          color: forestGreen,
                        ),
                      ),
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Maiden Seicha',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                      color: mutedText,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: softSurface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE4E8E5)),
                    ),
                    child: Text(
                      product.categoryName ?? 'Signature Drink',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: forestGreen,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                product.name,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                  color: charcoalInk,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _formatPrice(product.price),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: forestGreen,
                ),
              ),
              const SizedBox(height: 18),
              const Divider(height: 1, color: Color(0xFFE8ECEA)),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Stok Tersedia',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: mutedText,
                    ),
                  ),
                  Text(
                    product.stock > 0 ? '${product.stock} cup' : 'Habis',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: product.stock > 0 ? charcoalInk : Colors.red,
                    ),
                  ),
                ],
              ),
              if (!widget.isAdmin) ...[
                const SizedBox(height: 18),
                const Text(
                  'Quantity',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: charcoalInk,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFD9DFDC)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: _quantity > 1 ? _decrementQty : null,
                            icon: const Icon(Icons.remove, size: 18),
                            color: charcoalInk,
                            constraints: const BoxConstraints(
                              minWidth: 40,
                              minHeight: 40,
                            ),
                          ),
                          SizedBox(
                            width: 36,
                            child: Text(
                              '$_quantity',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: charcoalInk,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: _quantity < product.stock
                                ? _incrementQty
                                : null,
                            icon: const Icon(Icons.add, size: 18),
                            color: charcoalInk,
                            constraints: const BoxConstraints(
                              minWidth: 40,
                              minHeight: 40,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          'Subtotal',
                          style: TextStyle(fontSize: 11.5, color: mutedText),
                        ),
                        Text(
                          _formatPrice(totalPrice),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: warmAccent,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          onPressed: product.stock > 0 && !_isSubmitting
                              ? () => _addToCart(goToCart: false)
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: forestGreen,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _isSubmitting
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Add to Cart',
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          onPressed: product.stock > 0 && !_isSubmitting
                              ? () => _addToCart(goToCart: true)
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: charcoalInk,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Buy It Now',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ] else ...[
                const SizedBox(height: 26),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EditPage(product: product),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: buttonOlive,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.edit_outlined, size: 19),
                    label: const Text(
                      'Edit Produk',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}