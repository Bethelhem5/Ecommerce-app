import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/api_service.dart';
import '../../../../core/network/api_client.dart';
import '../../../auth/bloc/auth_bloc.dart';
import '../../../auth/bloc/auth_state.dart';
import '../models/seller_product_model.dart';
import '../bloc/seller_product_bloc.dart';
import '../bloc/seller_product_event.dart';

class EditProductScreen extends StatelessWidget {
  final SellerProductModel product;

  const EditProductScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final nameCtrl = TextEditingController(text: product.name);
    final priceCtrl = TextEditingController(text: product.price.toString());
    final descCtrl = TextEditingController(text: '');
    final imageCtrl = TextEditingController(text: '');
    XFile? picked;

    Future<void> pickImage() async {
      final picker = ImagePicker();
      try {
        final res = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
        if (res != null) {
          picked = res;
          imageCtrl.text = res.path;
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Image pick failed: $e')));
      }
    }

    Future<void> save() async {
      final body = {
        'name': nameCtrl.text,
        'price': priceCtrl.text,
        'description': descCtrl.text,
        'image': imageCtrl.text,
      };
      try {
        final auth = context.read<AuthBloc>().state;
        if (auth is AuthAuthenticated && auth.user.token != null) ApiClient.setToken(auth.user.token);
        if (picked != null && picked!.path.isNotEmpty) {
          await ApiService.putMultipart('api/products/${product.id}', body, filePath: picked!.path, fileField: 'image');
        } else {
          await ApiService.put('api/products/${product.id}', body);
        }
        try {
          context.read<SellerProductBloc>().add(LoadSellerProducts());
        } catch (_) {}
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Product updated')));
        Navigator.of(context).pop(true);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Update failed: $e')));
      }
    }

    Future<void> remove() async {
      final ok = await showDialog<bool>(context: context, builder: (_) {
        return AlertDialog(
          title: const Text('Delete product?'),
          content: Text('Delete "${product.name}"?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
          ],
        );
      });
      if (ok != true) return;
      try {
        final auth = context.read<AuthBloc>().state;
        if (auth is AuthAuthenticated && auth.user.token != null) ApiClient.setToken(auth.user.token);
        await ApiService.delete('api/products/${product.id}');
        try {
          context.read<SellerProductBloc>().add(LoadSellerProducts());
        } catch (_) {}
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Product deleted')));
        Navigator.of(context).pop(true);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Delete failed: $e')));
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Product')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(children: [
          TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
          TextField(controller: priceCtrl, decoration: const InputDecoration(labelText: 'Price'), keyboardType: TextInputType.number),
          TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description')),
          Row(children: [
            Expanded(child: TextField(controller: imageCtrl, decoration: const InputDecoration(labelText: 'Image URL or local path'))),
            const SizedBox(width: 8),
            ElevatedButton(onPressed: pickImage, child: const Text('Pick')),
          ]),
          const SizedBox(height: 16),
          Row(children: [
            ElevatedButton(onPressed: save, child: const Text('Save')),
            const SizedBox(width: 12),
            OutlinedButton(onPressed: remove, child: const Text('Delete')),
            const SizedBox(width: 12),
            OutlinedButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          ])
        ]),
      ),
    );
  }
}
