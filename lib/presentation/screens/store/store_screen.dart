import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../logic/providers/store_provider.dart'; 
import '../../../logic/providers/cart_provider.dart'; 
import '../../../data/models/product_model.dart';
import 'cart_screen.dart'; 

class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key});

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        context.read<StoreProvider>().fetchProducts();
      }
    });
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 100) {
      final storeProvider = context.read<StoreProvider>();
      if (storeProvider.hasMore && !storeProvider.isLoading) {
        storeProvider.fetchMoreProducts();
      }
    }
  }

  void _handleAddToCart(ProductModel product) {
    final cartProvider = context.read<CartProvider>();
    if (product.stockQuantity > 0) {
      cartProvider.addToCart(product);
      _showStatusSnackBar("تم إضافة ${product.title} إلى السلة", Colors.green);
    } else {
      _showStatusSnackBar("عذراً، هذا المنتج غير متوفر حالياً", Colors.orange);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        centerTitle: true,
        elevation: 0,
        backgroundColor: const Color.fromARGB(255, 0, 0, 0),
        foregroundColor: const Color(0xFF1A237E),
        title: const Text(
          'متجر الخدمات الذكي', 
          style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Almarai'),
        ),
        actions: [
          Consumer<CartProvider>(
            builder: (context, cart, child) => Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.shopping_cart_outlined),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const CartScreen()),
                  ),
                ),
                if (cart.itemCount > 0)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                      child: Text(
                        '${cart.itemCount}',
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded), 
            onPressed: () => context.read<StoreProvider>().fetchProducts(),
          ),
        ],
      ),
      body: Consumer<StoreProvider>(
        builder: (context, storeProvider, child) {
          if (storeProvider.isLoading && storeProvider.products.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF1A237E)),
            );
          }

          if (storeProvider.errorMessage.isNotEmpty && storeProvider.products.isEmpty) {
            return _buildErrorState(storeProvider.errorMessage);
          }

          if (!storeProvider.isLoading && storeProvider.products.isEmpty) {
            return _buildEmptyStore();
          }

          return RefreshIndicator(
            onRefresh: () => storeProvider.fetchProducts(),
            color: const Color(0xFF1A237E),
            child: GridView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(12),
              physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
              // إعداد العمودين مع نسبة عرض إلى ارتفاع تضمن ظهور الأزرار
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.68, // تحسين النسبة لظهور كل المحتويات
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: storeProvider.products.length + (storeProvider.hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == storeProvider.products.length) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF1A237E)),
                    ),
                  );
                }

                final product = storeProvider.products[index];
                return _buildProductCard(product);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductCard(ProductModel product) {
    return Card(
      margin: EdgeInsets.zero, // صفر لأن المسافات تُدار بواسطة GridView
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // جزء الصورة مع الملصق
          Expanded(
            flex: 10,
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                  child: (product.imageUrl.isNotEmpty)
                      ? Image.network(
                          product.imageUrl,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          // ميزة التحميل السريع (Cache)
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return Container(
                              color: Colors.grey[100],
                              child: const Center(child: CircularProgressIndicator(strokeWidth: 1)),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) => Container(
                            color: Colors.grey[200],
                            child: const Center(child: Icon(Icons.broken_image, color: Colors.grey)),
                          ),
                        )
                      : Container(
                          color: Colors.grey[200],
                          child: const Center(child: Icon(Icons.image, color: Colors.grey, size: 40)),
                        ),
                ),
                if (product.stockQuantity <= 5 && product.stockQuantity > 0)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(color: Colors.orange, borderRadius: BorderRadius.circular(6)),
                      child: const Text("كمية محدودة", style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                    ),
                  ),
              ],
            ),
          ),
          // تفاصيل المنتج والأزرار
          Expanded(
            flex: 8,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.title, 
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14, 
                          fontWeight: FontWeight.bold, 
                          fontFamily: 'Almarai',
                          color: Color(0xFF1A237E)
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        product.formattedPrice,
                        style: const TextStyle(
                          fontSize: 13, 
                          color: Colors.green, 
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  // زر الإضافة بحجم مناسب للـ Grid
                  SizedBox(
                    width: double.infinity,
                    height: 35,
                    child: ElevatedButton.icon(
                      onPressed: () => _handleAddToCart(product),
                      icon: const Icon(Icons.add_shopping_cart_rounded, size: 14, color: Colors.white),
                      label: const Text(
                        'إضافة',
                        style: TextStyle(fontSize: 12, fontFamily: 'Almarai', color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1A237E),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        padding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- باقي الـ Widgets كما هي تماماً دون تغيير ---
  Widget _buildEmptyStore() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.storefront_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text('لا توجد منتجات متاحة حالياً.', style: TextStyle(color: Colors.grey, fontSize: 16, fontFamily: 'Almarai')),
          TextButton.icon(
            onPressed: () => context.read<StoreProvider>().fetchProducts(), 
            icon: const Icon(Icons.refresh, color: Color(0xFF1A237E)),
            label: const Text("إعادة المحاولة", style: TextStyle(color: Color(0xFF1A237E))),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded, size: 60, color: Colors.redAccent),
            const SizedBox(height: 16),
            const Text("حدث خطأ أثناء جلب المنتجات", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, fontFamily: 'Almarai')),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Almarai', color: Colors.grey)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.read<StoreProvider>().fetchProducts(),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1A237E), padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12)),
              child: const Text("تحديث الصفحة", style: TextStyle(color: Colors.white)),
            )
          ],
        ),
      ),
    );
  }

  void _showStatusSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontFamily: 'Almarai')),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}