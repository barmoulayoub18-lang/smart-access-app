import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../logic/providers/store_provider.dart';
import '../../../data/models/product_model.dart';
import '../../../data/services/cloudinary_service.dart';
import 'package:image_picker/image_picker.dart';

class ManageProductsScreen extends StatefulWidget {
  const ManageProductsScreen({super.key});

  @override
  State<ManageProductsScreen> createState() => _ManageProductsScreenState();
}

class _ManageProductsScreenState extends State<ManageProductsScreen> {
  final CloudinaryService _cloudinaryService = CloudinaryService();

  @override
  void initState() {
    super.initState();
    // تحديث البيانات فور فتح الصفحة لضمان الدقة بصرامة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<StoreProvider>().fetchProducts();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('إدارة المنتجات', 
          style: TextStyle(fontFamily: 'Almarai', fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showProductDialog(context),
        backgroundColor: Colors.teal,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('إضافة منتج', style: TextStyle(fontFamily: 'Almarai', color: Colors.white)),
      ),
      body: Consumer<StoreProvider>(
        builder: (context, storeProvider, child) {
          if (storeProvider.isLoading) {
            return const Center(child: CircularProgressIndicator(color: Colors.teal));
          }

          if (storeProvider.products.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inventory_2_outlined, size: 60, color: Colors.grey[400]),
                  const SizedBox(height: 10),
                  const Text('لا توجد منتجات حالياً', 
                    style: TextStyle(fontFamily: 'Almarai', color: Colors.grey)),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => storeProvider.fetchProducts(),
            color: Colors.teal,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: storeProvider.products.length,
              itemBuilder: (context, index) {
                final product = storeProvider.products[index];
                return _buildProductItem(product, storeProvider);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductItem(ProductModel product, StoreProvider provider) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(10),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network(
            product.imageUrl,
            width: 60,
            height: 60,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => 
                Container(
                  width: 60, height: 60, color: Colors.grey[200],
                  child: const Icon(Icons.image_not_supported, size: 30, color: Colors.grey)
                ),
          ),
        ),
        title: Text(product.title, 
            style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Almarai', fontSize: 14)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(product.formattedPrice, 
              style: const TextStyle(color: Colors.teal, fontWeight: FontWeight.bold, fontSize: 13)),
            Text("المخزون: ${product.stockQuantity}",
              style: TextStyle(color: product.stockQuantity < 5 ? Colors.red : Colors.grey, fontSize: 11)),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: Colors.blue, size: 22),
              onPressed: () => _showProductDialog(context, product: product),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red, size: 22),
              onPressed: () => _confirmDelete(context, product, provider),
            ),
          ],
        ),
      ),
    );
  }

  void _showProductDialog(BuildContext context, {ProductModel? product}) {
    final isEdit = product != null;
    final titleController = TextEditingController(text: product?.title ?? '');
    final descController = TextEditingController(text: product?.description ?? '');
    final priceController = TextEditingController(text: product?.price.toString() ?? '');
    final stockController = TextEditingController(text: product?.stockQuantity.toString() ?? '');
    String? currentImageUrl = product?.imageUrl;
    bool isUploading = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20, right: 20, top: 20
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
                const SizedBox(height: 15),
                Text(isEdit ? 'تعديل المنتج' : 'إضافة منتج جديد', 
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Almarai')),
                const SizedBox(height: 20),
                
                // اختيار الصورة
                GestureDetector(
                  onTap: isUploading ? null : () async {
                    final picker = ImagePicker();
                    final image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
                    if (image != null) {
                      setDialogState(() => isUploading = true);
                      final url = await _cloudinaryService.uploadImage(
                        filePath: image.path, 
                        folderName: 'products'
                      );
                      setDialogState(() {
                        if (url != null) currentImageUrl = url;
                        isUploading = false;
                      });
                    }
                  },
                  child: Container(
                    height: 140, width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.grey[300]!, width: 1),
                      image: currentImageUrl != null ? DecorationImage(image: NetworkImage(currentImageUrl!), fit: BoxFit.contain) : null
                    ),
                    child: isUploading 
                      ? const Center(child: CircularProgressIndicator(color: Colors.teal))
                      : currentImageUrl == null 
                        ? const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_a_photo_outlined, size: 40, color: Colors.teal),
                              Text("اضغط لإضافة صورة", style: TextStyle(fontSize: 12, color: Colors.grey)),
                            ],
                          ) 
                        : const Align(
                            alignment: Alignment.bottomRight,
                            child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child: CircleAvatar(backgroundColor: Colors.teal, child: Icon(Icons.edit, color: Colors.white, size: 20)),
                            ),
                          ),
                  ),
                ),
                
                const SizedBox(height: 20),
                _buildTextField(titleController, 'اسم المنتج'),
                _buildTextField(descController, 'الوصف (اختياري)', maxLines: 3),
                Row(
                  children: [
                    Expanded(child: _buildTextField(priceController, 'السعر (د.ج)', isNumber: true)),
                    const SizedBox(width: 15),
                    Expanded(child: _buildTextField(stockController, 'الكمية المتوفرة', isNumber: true)),
                  ],
                ),
                
                const SizedBox(height: 25),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    minimumSize: const Size(double.infinity, 55),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    elevation: 0,
                  ),
                  onPressed: isUploading ? null : () async {
                    if (titleController.text.isEmpty || priceController.text.isEmpty || currentImageUrl == null) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("يرجى ملء البيانات الأساسية والصورة")));
                      return;
                    }
                    
                    final newProduct = ProductModel(
                      id: product?.id ?? '',
                      title: titleController.text.trim(),
                      description: descController.text.trim(),
                      price: double.tryParse(priceController.text) ?? 0.0,
                      imageUrl: currentImageUrl!,
                      stockQuantity: int.tryParse(stockController.text) ?? 0,
                    );

                    bool success;
                    if (isEdit) {
                      success = await context.read<StoreProvider>().updateProduct(newProduct);
                    } else {
                      success = await context.read<StoreProvider>().addProduct(newProduct);
                    }

                    if (success && mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(isEdit ? "تم تحديث المنتج" : "تمت إضافة المنتج بنجاح"),
                        backgroundColor: Colors.green,
                      ));
                    }
                  },
                  child: Text(isEdit ? 'حفظ التعديلات النهائية' : 'إضافة المنتج للمتجر', 
                      style: const TextStyle(color: Colors.white, fontFamily: 'Almarai', fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, {bool isNumber = false, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        keyboardType: isNumber ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
        maxLines: maxLines,
        style: const TextStyle(fontSize: 14),
        decoration: InputDecoration(
          labelText: hint,
          labelStyle: const TextStyle(fontFamily: 'Almarai', fontSize: 13, color: Colors.teal),
          filled: true,
          fillColor: Colors.grey[50],
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[200]!)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.teal, width: 1.5)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, ProductModel product, StoreProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text('حذف المنتج؟', style: TextStyle(fontFamily: 'Almarai', fontWeight: FontWeight.bold)),
        content: Text('هل أنت متأكد من حذف "${product.title}"؟ لا يمكن التراجع عن هذا الإجراء.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, elevation: 0),
            onPressed: () async {
              final success = await provider.deleteProduct(product.id);
              if (mounted) {
                Navigator.pop(context);
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("تم حذف المنتج")));
                }
              }
            },
            child: const Text('تأكيد الحذف', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}