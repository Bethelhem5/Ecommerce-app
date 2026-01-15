import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/foundation.dart';

import '../bloc/seller_product_bloc.dart';
import '../bloc/seller_product_event.dart';
import '../bloc/seller_product_state.dart';
import '../../../../core/network/api_endpoints.dart';
import 'add_product_screen.dart';
import 'edit_product_screen.dart';

class SellerProductsScreen extends StatelessWidget {
  const SellerProductsScreen({super.key});

  /// Same image logic as Admin Dashboard
  String _imageUrl(String? image) {
    if (image == null || image.isEmpty) {
      return 'https://dummyimage.com/150x150/cccccc/000000&text=No+Image';
    }

    String base = ApiEndpoints.baseUrl;
    if (base.endsWith('/')) base = base.substring(0, base.length - 1);

    // Android emulator localhost fix
    if (defaultTargetPlatform == TargetPlatform.android &&
        base.contains('localhost')) {
      base = base.replaceFirst('localhost', '10.0.2.2');
    }

    return image.startsWith('http')
        ? image
        : '$base/uploads/$image';
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SellerProductBloc()..add(LoadSellerProducts()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Products'),
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddProductScreen()),
                );
              },
            )
          ],
        ),
        body: BlocBuilder<SellerProductBloc, SellerProductState>(
          builder: (context, state) {
            if (state is SellerProductLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is SellerProductError) {
              return Center(child: Text(state.message));
            }

            if (state is SellerProductLoaded) {
              if (state.products.isEmpty) {
                return const Center(child: Text('No products found'));
              }

              return ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: state.products.length,
                itemBuilder: (_, i) {
                  final product = state.products[i];

                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          _imageUrl(product.image),
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const Icon(Icons.image_not_supported),
                        ),
                      ),
                      title: Text(product.name),
                      subtitle: Text(
                        '\$${product.price} | Stock: ${product.stock}',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  EditProductScreen(product: product),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
              );
            }

            return const SizedBox();
          },
        ),
      ),
    );
  }
}
