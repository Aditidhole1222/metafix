import 'package:flutter/material.dart';
import '../../../features/user/models/product.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/firestore_service.dart';
import '../../doctor/models/doctor.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../../core/services/auth_service.dart';
import '../../../main.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  List<Product> _products = [];
  bool _loading = true;
  String _searchQuery = '';
  ProductType? _selectedType;
  late String _userId;
  List<Map<String, dynamic>> _orders = [];
  bool _ordersLoading = false;
  File? _heatmapFile;
  String? _heatmapUrl;
  bool _uploadingHeatmap = false;
  String? _uploadError;
  // 1. Add cart state
  List<Product> _cart = [];

  @override
  void initState() {
    super.initState();
    final user = AuthService().auth.currentUser;
    if (user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacementNamed('/login');
      });
      return;
    }
    _userId = user.uid;
    _loadProducts();
    _loadOrders();
  }

  Future<void> _loadProducts() async {
    try {
      setState(() {
        _products = [
          Product(
            id: '1',
            name: '3D Printed Orthopedic Insoles',
            description:
                'Custom 3D printed orthopedic insoles for foot support and comfort',
            price: 4500.0,
            type: ProductType.rubberized,
            imageUrl:
                'https://images.unsplash.com/photo-1559757148-5c350d0d3c56?w=400&h=400&fit=crop',
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
          Product(
            id: '2',
            name: '3D Printed Podiatric Insoles',
            description:
                'Advanced 3D printed insoles for podiatric needs and foot health',
            price: 4800.0,
            type: ProductType.rubberized,
            imageUrl:
                'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=400&h=400&fit=crop',
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
          Product(
            id: '3',
            name: '3D Printed Diabetic Insoles',
            description:
                'Specialized insoles for diabetic foot care and pressure relief',
            price: 5500.0,
            type: ProductType.rubberized,
            imageUrl:
                'https://images.unsplash.com/photo-1559757148-5c350d0d3c56?w=400&h=400&fit=crop&crop=center',
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
          Product(
            id: '4',
            name: 'Carbon Fiber Flat Insoles',
            description:
                'Lightweight carbon fiber insoles for daily comfort and support',
            price: 3800.0,
            type: ProductType.carbonFiber,
            imageUrl:
                'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=400&h=400&fit=crop&crop=center',
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
          Product(
            id: '5',
            name: 'Carbon Fiber Contour Insoles',
            description:
                'Premium contoured carbon fiber insoles for advanced foot support',
            price: 4800.0,
            type: ProductType.carbonFiber,
            imageUrl:
                'https://images.unsplash.com/photo-1559757148-5c350d0d3c56?w=400&h=400&fit=crop&crop=center',
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        ];
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _loadOrders() async {
    setState(() => _ordersLoading = true);
    final query =
        await FirebaseFirestore.instance
            .collection('orders')
            .where('userId', isEqualTo: _userId)
            .get();
    setState(() {
      _orders =
          query.docs
              .map(
                (doc) => {...doc.data() as Map<String, dynamic>, 'id': doc.id},
              )
              .toList();
      _ordersLoading = false;
    });
  }

  Future<void> _pickHeatmapImage(String orderId) async {
    setState(() {
      _uploadingHeatmap = true;
      _uploadError = null;
    });
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked != null) {
        setState(() {
          _heatmapFile = File(picked.path);
        });
        final url = await StorageService().uploadFile(
          'user_heatmaps/$orderId.jpg',
          _heatmapFile!,
        );
        await FirebaseFirestore.instance
            .collection('orders')
            .doc(orderId)
            .update({'userHeatmapUrl': url});
        setState(() {
          _heatmapUrl = url;
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Heatmap uploaded!')));
      }
    } catch (e) {
      setState(() {
        _uploadError = 'Failed to upload heatmap: $e';
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to upload heatmap: $e')));
    } finally {
      setState(() {
        _uploadingHeatmap = false;
      });
    }
  }

  List<Product> get _filteredProducts {
    List<Product> filtered = _products;

    if (_selectedType != null) {
      filtered =
          filtered.where((product) => product.type == _selectedType).toList();
    }

    if (_searchQuery.isNotEmpty) {
      filtered =
          filtered.where((product) {
            return product.name.toLowerCase().contains(
                  _searchQuery.toLowerCase(),
                ) ||
                product.description.toLowerCase().contains(
                  _searchQuery.toLowerCase(),
                );
          }).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFe3eee2),
      appBar: AppBar(
        leading: IconButton(
          icon: SvgPicture.asset('idea/Icons/menu.svg', width: 28, height: 28),
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
        title: const Text('MetaFix Shop'),
        actions: [
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.shopping_cart),
                if (_cart.isNotEmpty)
                  Positioned(
                    right: 0,
                    child: CircleAvatar(
                      radius: 8,
                      backgroundColor: Colors.red,
                      child: Text(
                        '${_cart.length}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: _showCart,
          ),
        ],
        backgroundColor: const Color(0xFF24522c),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search and Filter Bar
            Container(
              margin: const EdgeInsets.all(16.0),
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  TextField(
                    decoration: InputDecoration(
                      hintText: 'Search orthopedic products...',
                      prefixIcon: const Icon(
                        Icons.search,
                        color: Color(0xFF24522c),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterChip('All Products', null),
                        const SizedBox(width: 8),
                        _buildFilterChip(
                          'Orthopedic Insoles',
                          ProductType.rubberized,
                        ),
                        const SizedBox(width: 8),
                        _buildFilterChip(
                          'Carbon Fiber Insoles',
                          ProductType.carbonFiber,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Products Grid
            _loading
                ? const MetaFixLoading()
                : _filteredProducts.isEmpty
                ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.shopping_cart, size: 48, color: Colors.grey),
                      SizedBox(height: 8),
                      Text(
                        'No products found',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                )
                : GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.75,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: _filteredProducts.length,
                  itemBuilder: (context, index) {
                    final product = _filteredProducts[index];
                    return _buildProductCard(product);
                  },
                ),
            // Order Tracking Section
            Container(
              margin: const EdgeInsets.all(16.0),
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.shopping_bag,
                        color: Color(0xFF24522c),
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'My Orders',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: const Color(0xFF24522c),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  _ordersLoading
                      ? const MetaFixLoading()
                      : _orders.isEmpty
                      ? const Padding(
                        padding: EdgeInsets.all(24.0),
                        child: Text(
                          'No orders found.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                      : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _orders.length,
                        itemBuilder: (context, index) {
                          final order = _orders[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 0,
                              vertical: 8,
                            ),
                            child: ListTile(
                              leading: SvgPicture.asset(
                                'assets/icons/shopping_bag.svg',
                                width: 32,
                                height: 32,
                              ),
                              title: Text(
                                'Product: ${order['productId'] ?? ''}',
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Status: ${order['status'] ?? ''}'),
                                  Text('Doctor: ${order['doctorId'] ?? ''}'),
                                  if (order['shipmentStatus'] != null)
                                    Text(
                                      'Shipment: ${order['shipmentStatus']}',
                                    ),
                                  if (order['trackingNumber'] != null)
                                    Text(
                                      'Tracking: ${order['trackingNumber']}',
                                    ),
                                  if (order['userHeatmapUrl'] != null)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 8.0),
                                      child: Image.network(
                                        order['userHeatmapUrl'],
                                        height: 60,
                                      ),
                                    ),
                                  if (_uploadError != null)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 8.0),
                                      child: Text(
                                        _uploadError!,
                                        style: const TextStyle(
                                          color: Colors.red,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              trailing: OutlinedButton.icon(
                                icon:
                                    _uploadingHeatmap
                                        ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                        : SvgPicture.asset(
                                          'assets/icons/upload_file.svg',
                                          width: 24,
                                          height: 24,
                                        ),
                                label: const Text('Upload Heatmap'),
                                onPressed:
                                    _uploadingHeatmap
                                        ? null
                                        : () => _pickHeatmapImage(order['id']),
                              ),
                            ),
                          );
                        },
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, ProductType? type) {
    final isSelected = _selectedType == type;
    return FilterChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? Colors.white : const Color(0xFF24522c),
        ),
      ),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedType = selected ? type : null;
        });
      },
      selectedColor: const Color(0xFF24522c),
      checkmarkColor: Colors.white,
      backgroundColor: Colors.grey[100],
      side: BorderSide(
        color: isSelected ? const Color(0xFF24522c) : Colors.grey[300]!,
        width: 1,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    );
  }

  // 2. Update product card UI
  Widget _buildProductCard(Product product) {
    final inCart = _cart.contains(product);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Image
          Container(
            height: 120,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
              child:
                  product.imageUrl != null && product.imageUrl!.isNotEmpty
                      ? Image.network(
                        product.imageUrl!,
                        width: double.infinity,
                        height: 120,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF24522c).withOpacity(0.1),
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(16),
                                topRight: Radius.circular(16),
                              ),
                            ),
                            child: Center(
                              child: SvgPicture.asset(
                                'assets/icons/shopping_bag.svg',
                                width: 48,
                                height: 48,
                                colorFilter: const ColorFilter.mode(
                                  Color(0xFF24522c),
                                  BlendMode.srcIn,
                                ),
                              ),
                            ),
                          );
                        },
                      )
                      : Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF24522c).withOpacity(0.1),
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(16),
                            topRight: Radius.circular(16),
                          ),
                        ),
                        child: Center(
                          child: SvgPicture.asset(
                            'assets/icons/shopping_bag.svg',
                            width: 48,
                            height: 48,
                            colorFilter: const ColorFilter.mode(
                              Color(0xFF24522c),
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                      ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Name
                Text(
                  product.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF24522c),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                // Product Description
                Text(
                  product.description ?? '',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                // Price and Type Badge
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '₹${product.price.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF24522c),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: product.type == ProductType.rubberized
                            ? Colors.blue[100]
                            : Colors.green[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        product.type == ProductType.rubberized
                            ? 'Orthopedic'
                            : 'Carbon Fiber',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: product.type == ProductType.rubberized
                              ? Colors.blue[700]
                              : Colors.green[700],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Add to Cart Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: inCart ? null : () => _addToCart(product),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          inCart ? Colors.grey[400] : const Color(0xFF24522c),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    child: Text(
                      inCart ? 'In Cart' : 'Add to Cart',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 3. Add cart view and checkout
  void _addToCart(Product product) {
    setState(() {
      if (!_cart.contains(product)) _cart.add(product);
    });
  }

  void _removeFromCart(Product product) {
    setState(() {
      _cart.remove(product);
    });
  }

  void _showCart() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final total = _cart.fold<double>(0, (sum, p) => sum + (p.price ?? 0));
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              // Header
              Row(
                children: [
                  const Icon(
                    Icons.shopping_cart,
                    color: Color(0xFF24522c),
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Your Cart (${_cart.length})',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF24522c),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (_cart.isEmpty)
                Column(
                  children: [
                    Icon(
                      Icons.shopping_cart_outlined,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Your cart is empty',
                      style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Add some products to get started',
                      style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                    ),
                  ],
                )
              else ...[
                // Cart items
                ..._cart.map(
                  (product) => Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[200]!),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: const Color(0xFF24522c).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: SvgPicture.asset(
                              'assets/icons/shopping_bag.svg',
                              width: 24,
                              height: 24,
                              colorFilter: const ColorFilter.mode(
                                Color(0xFF24522c),
                                BlendMode.srcIn,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.name,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '₹${product.price.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF24522c),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.remove_circle_outline,
                            color: Colors.red,
                          ),
                          onPressed: () => _removeFromCart(product),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // Total and checkout
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF24522c).withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF24522c).withOpacity(0.2),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Amount:',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '₹${total.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF24522c),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _cart.isEmpty ? null : _checkout,
                          icon: const Icon(Icons.payment),
                          label: const Text(
                            'Proceed to Checkout',
                            style: TextStyle(fontSize: 16),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF24522c),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  void _checkout() {
    // TODO: Implement payment/checkout logic
    Navigator.of(context).pop();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Checkout coming soon!')));
  }
}
