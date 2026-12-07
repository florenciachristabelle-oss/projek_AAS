import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/category_model.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import 'home_page.dart';

class AddPage extends StatefulWidget {
  final UserModel? user;

  const AddPage({
    super.key,
    this.user,
  });

  @override
  State<AddPage> createState() => _AddPageState();
}

class _AddPageState extends State<AddPage> {
  static const Color forestGreen = Color(0xFF14432A);
  static const Color buttonOlive = Color(0xFF505C1B);
  static const Color warmAccent = Color(0xFFD97724);
  static const Color softSurface = Color(0xFFFDFDFD);
  static const Color blushCream = Color(0xFFF6F4EC);
  static const Color mutedText = Color(0xFF8A8F8C);
  static const Color charcoalInk = Color(0xFF1E2421);

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  final _descriptionController = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  List<CategoryModel> categories = [];
  int? selectedCategoryId;
  File? selectedImage;
  bool isLoadingCategories = true;
  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Route<T> _instantRoute<T>(Widget page) {
    return PageRouteBuilder<T>(
      pageBuilder: (_, __, ___) => page,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    );
  }

  void _handleBack({bool result = false}) {
    final activeUser = widget.user;
    if (activeUser != null) {
      Navigator.pushReplacement(
        context,
        _instantRoute(HomePage(user: activeUser)),
      );
      return;
    }

    if (Navigator.canPop(context)) {
      Navigator.pop(context, result);
    }
  }

  Future<void> loadCategories() async {
    try {
      final raw = await ApiService.getCategories();
      if (!mounted) return;

      final parsed = raw
          .whereType()
          .map((e) => CategoryModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      setState(() {
        categories = parsed;
        if (categories.isNotEmpty && selectedCategoryId == null) {
          selectedCategoryId = categories.first.id;
        }
        isLoadingCategories = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => isLoadingCategories = false);
    }
  }

  Future<void> pickImage() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (picked == null || !mounted) return;

      setState(() {
        selectedImage = File(picked.path);
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memilih gambar: $e'),
        ),
      );
    }
  }

  Future<void> submitProduct() async {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final price = int.tryParse(_priceController.text.trim()) ?? 0;
    final stock = int.tryParse(_stockController.text.trim()) ?? 0;
    final description = _descriptionController.text.trim();

    if (price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harga harus lebih dari 0')),
      );
      return;
    }

    if (stock < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Stok tidak boleh kurang dari 0')),
      );
      return;
    }

    setState(() => isSubmitting = true);

    try {
      final api = ApiService as dynamic;
      await api.addProduct(
        name: name,
        categoryId: selectedCategoryId,
        price: price,
        stock: stock,
        description: description,
        imageFile: selectedImage,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Produk berhasil ditambahkan')),
      );

      _handleBack(result: true);
    } catch (e) {
      if (!mounted) return;
      setState(() => isSubmitting = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal menyimpan produk: ${e.toString().replaceFirst('Exception: ', '')}',
          ),
        ),
      );
    }
  }

  InputDecoration _inputDecoration({
    required String hint,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontSize: 13.5,
        color: mutedText,
      ),
      suffixIcon: suffixIcon,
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
          width: 1.4,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Colors.red,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Colors.red,
          width: 1.4,
        ),
      ),
    );
  }

  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: charcoalInk,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBack();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: charcoalInk,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            onPressed: () => _handleBack(),
            icon: const Icon(
              Icons.arrow_back,
              color: charcoalInk,
            ),
          ),
          title: const Text(
            'Tambah Produk',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: charcoalInk,
            ),
          ),
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
            children: [
              GestureDetector(
                onTap: isSubmitting ? null : pickImage,
                child: Container(
                  height: 185,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: blushCream,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE6EAE7)),
                  ),
                  child: selectedImage != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.file(
                                selectedImage!,
                                fit: BoxFit.cover,
                              ),
                              Positioned(
                                right: 10,
                                bottom: 10,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: charcoalInk.withValues(alpha: 0.78),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Text(
                                    'Ganti Gambar',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: const Color(0xFFE6EAE7),
                                ),
                              ),
                              child: const Icon(
                                Icons.add_photo_alternate_outlined,
                                color: warmAccent,
                                size: 26,
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Pilih Gambar Produk',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: charcoalInk,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 20),
              _fieldLabel('Nama Produk'),
              TextFormField(
                controller: _nameController,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: charcoalInk,
                ),
                decoration: _inputDecoration(hint: 'Contoh: Matcha Latte'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama produk wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _fieldLabel('Kategori'),
              isLoadingCategories
                  ? Container(
                      height: 50,
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: softSurface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE6EAE7)),
                      ),
                      child: const Text(
                        'Memuat kategori...',
                        style: TextStyle(fontSize: 13.5, color: mutedText),
                      ),
                    )
                  : DropdownButtonFormField<int>(
                      value: selectedCategoryId,
                      icon: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: mutedText,
                      ),
                      dropdownColor: Colors.white,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: charcoalInk,
                      ),
                      decoration: _inputDecoration(hint: 'Pilih kategori'),
                      items: categories
                          .map(
                            (category) => DropdownMenuItem<int>(
                              value: category.id,
                              child: Text(category.name),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedCategoryId = value;
                        });
                      },
                    ),
              const SizedBox(height: 16),
              _fieldLabel('Harga'),
              TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: charcoalInk,
                ),
                decoration: _inputDecoration(hint: 'Contoh: 23000'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Harga wajib diisi';
                  }
                  if (int.tryParse(value.trim()) == null) {
                    return 'Masukkan angka yang valid';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _fieldLabel('Stok'),
              TextFormField(
                controller: _stockController,
                keyboardType: TextInputType.number,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: charcoalInk,
                ),
                decoration: _inputDecoration(hint: 'Contoh: 20'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Stok wajib diisi';
                  }
                  if (int.tryParse(value.trim()) == null) {
                    return 'Masukkan angka yang valid';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isSubmitting ? null : submitProduct,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: buttonOlive,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: buttonOlive.withValues(alpha: 0.45),
                    disabledForegroundColor: Colors.white70,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: isSubmitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Simpan Produk',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}