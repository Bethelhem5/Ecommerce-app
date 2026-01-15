import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/foundation.dart'; // kIsWeb
import '../bloc/product_bloc.dart';
import '../bloc/product_state.dart';
import '../bloc/product_event.dart';
import '../models/product_model.dart';
import 'product_card.dart';
import '../../../../core/network/api_client.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  String _searchQuery = '';
  int _selectedCategoryId = 0; // 0 = All
  List<Map<String, dynamic>> _categories = [];

  @override
  void initState() {
    super.initState();
    _loadCategories();
    context.read<ProductBloc>().add(LoadProducts()); // Load products
  }

  Future<void> _loadCategories() async {
    try {
      final response = await ApiClient(
        baseUrl: kIsWeb ? 'http://localhost:7777' : 'http://10.0.2.2:7777',
      ).dio.get('/api/categories');

      if (!mounted) return;

      setState(() {
        _categories = [
          {'id': 0, 'name': 'All'},
          ...List<Map<String, dynamic>>.from(response.data),
        ];
      });
    } catch (e) {
      if (!mounted) return;
      debugPrint('Failed to load categories: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
     
      body: Column(
        children: [
          // Search bar
          

          // Category dropdown
          Padding(
  padding: const EdgeInsets.all(8),
  child: Row(
    children: [
      Expanded(
        flex: 2,
        child: TextField(
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'Search products...',
            border: OutlineInputBorder(),
          ),
          onChanged: (value) => setState(() => _searchQuery = value),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        flex: 1,
        child: DropdownButtonFormField<int>(
          value: _selectedCategoryId,
          isExpanded: true,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          ),
          items: _categories
              .map(
                (c) => DropdownMenuItem<int>(
                  value: c['id'],
                  child: Text(
                    c['name'],
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() => _selectedCategoryId = value);
            }
          },
        ),
      ),
    ],
  ),
),




          // Product grid
          Expanded(
            child: BlocBuilder<ProductBloc, ProductState>(
              builder: (context, state) {
                if (state is ProductLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is ProductError) {
                  return Center(child: Text(state.message));
                } else if (state is ProductLoaded) {
                  // Filter products
                  final filteredProducts = state.products.where((p) {
                    final matchesSearch =
                        p.name.toLowerCase().contains(_searchQuery.toLowerCase());
                    final matchesCategory =
                        _selectedCategoryId == 0 || p.categoryId == _selectedCategoryId;
                    return matchesSearch && matchesCategory;
                  }).toList();

                  if (filteredProducts.isEmpty) {
                    return const Center(child: Text('No products found.'));
                  }

                  return GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.65,
                    ),
                    itemCount: filteredProducts.length,
                    itemBuilder: (_, index) {
                      return ProductCard(product: filteredProducts[index]);
                    },
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }
}
