// admin/dashboard_page.dart
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../seller/product/models/seller_product_model.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_event.dart';
import '../../auth/ui/login_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  bool _loading = true;
  String? _error;
  List<SellerProductModel> _products = [];
  List<Map<String, dynamic>> _raw = [];
  final Map<String, String?> _imageCache = {};
  final Map<int, String?> _imageUrls = {};

  /// Extract image URL from backend data
  String? _extractImage(dynamic v) {
    if (v == null) return null;
    if (v is String) return v;
    if (v is Map) return v['url']?.toString() ?? v['path']?.toString() ?? v['filename']?.toString();
    if (v is List && v.isNotEmpty) return _extractImage(v[0]);
    return null;
  }

  /// Build absolute URL for images
  String _buildAbsolute(String raw) {
    if (raw.startsWith('http')) return raw;
    var base = ApiEndpoints.baseUrl;
    if (base.contains('localhost') && defaultTargetPlatform == TargetPlatform.android) {
      base = base.replaceFirst('localhost', '10.0.2.2');
    }
    return '$base/uploads/$raw';
  }

  Future<String?> _resolveImage(String? filename) async {
    if (filename == null || filename.isEmpty) return null;
    if (_imageCache.containsKey(filename)) return _imageCache[filename];
    final url = _buildAbsolute(filename);
    _imageCache[filename] = url;
    return url;
  }
  void _logout(BuildContext context) {
  context.read<AuthBloc>().add(LogoutRequested());

  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (_) => const LoginScreen()),
    (route) => false,
  );
}

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  Future<void> _fetchProducts() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final api = ApiClient();
      final resp = await api.dio.get(ApiEndpoints.products);
      final data = resp.data;

      List<dynamic> list = [];
      if (data is List) list = data;
      else if (data is Map && data['products'] is List) list = data['products'];

      _raw = list.map<Map<String, dynamic>>((e) {
        if (e is Map<String, dynamic>) return e;
        if (e is Map) return Map<String, dynamic>.from(e);
        return <String, dynamic>{};
      }).toList();

      // Map raw data to SellerProductModel
      _products = _raw.map((m) {
        try {
          return SellerProductModel.fromJson(m);
        } catch (_) {
          return SellerProductModel(
            id: int.tryParse((m['_id'] ?? m['id'] ?? '0').toString()) ?? 0,
            name: (m['name'] ?? 'Unnamed').toString(),
            price: double.tryParse((m['price'] ?? '0').toString()) ?? 0,
            stock: m['stock'] ?? 0,
          );
        }
      }).toList();

      // Pre-resolve image URLs
      _imageUrls.clear();
      for (var i = 0; i < _products.length; i++) {
        final img = _extractImage(_products[i].image);
        _imageUrls[i] = await _resolveImage(img);
      }

      setState(() {
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
    appBar: AppBar(
      title: const Text('Admin Dashboard'),
  actions: [
    IconButton(
      icon: const Icon(Icons.logout),
      onPressed: () => _logout(context),
    ),
  ],
),


      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text('Error: $_error'))
              : RefreshIndicator(
                  onRefresh: _fetchProducts,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _products.length,
                    itemBuilder: (context, index) {
                      final p = _products[index];
                      final imgUrl = _imageUrls[index];

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        child: ListTile(
                          leading: imgUrl != null
                              ? Image.network(
                                  imgUrl,
                                  width: 56,
                                  height: 56,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported),
                                )
                              : const CircleAvatar(child: Icon(Icons.shopping_bag)),
                          title: Text(p.name),
                          subtitle: Text('Stock: ${p.stock}'),
                          trailing: Text('\$${p.price.toStringAsFixed(2)}'),
                          onTap: () {
                            // Optional: navigate to product details/edit page
                          },
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
