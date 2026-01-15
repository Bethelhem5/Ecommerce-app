import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/api_service.dart';
import '../../../../core/network/api_client.dart';
import '../../../auth/bloc/auth_bloc.dart';
import '../../../auth/bloc/auth_state.dart';
import '../bloc/seller_product_bloc.dart';
import '../bloc/seller_product_event.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final nameCtrl = TextEditingController();
  final priceCtrl = TextEditingController();
  final stockCtrl = TextEditingController(text: '1');
  final categoryCtrl = TextEditingController(text: '1');
  final descCtrl = TextEditingController();

  XFile? pickedImage;
  Uint8List? webImageBytes;

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final res = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (res == null) return;

    pickedImage = res;
    if (kIsWeb) webImageBytes = await res.readAsBytes();

    setState(() {});
  }

  Future<void> saveProduct() async {
    final body = {
      'name': nameCtrl.text.trim(),
      'price': priceCtrl.text.trim(),
      'stock': stockCtrl.text.trim(),
      'category_id': categoryCtrl.text.trim(),
      'description': descCtrl.text.trim(),
    };

    final auth = context.read<AuthBloc>().state;
    if (auth is AuthAuthenticated) {
      ApiClient.setToken(auth.user.token);
    }

    try {
      if (pickedImage != null) {
        if (kIsWeb) {
          await ApiService.postMultipartBytes(
            'api/products',
            body,
            fileBytes: webImageBytes!,
            fileName: pickedImage!.name,
          );
        } else {
          await ApiService.postMultipart(
            'api/products',
            body,
            filePath: pickedImage!.path,
          );
        }
      } else {
        await ApiService.post('api/products', body);
      }

      // return success to previous screen
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Create product failed')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Product')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
            const SizedBox(height: 12),
            TextField(controller: priceCtrl, decoration: const InputDecoration(labelText: 'Price')),
            const SizedBox(height: 12),
            TextField(controller: stockCtrl, decoration: const InputDecoration(labelText: 'Stock')),
            const SizedBox(height: 12),
            TextField(controller: categoryCtrl, decoration: const InputDecoration(labelText: 'Category ID')),
            const SizedBox(height: 12),
            TextField(
              controller: descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            const SizedBox(height: 16),

            if (pickedImage != null)
              kIsWeb
                  ? Image.memory(webImageBytes!, height: 150)
                  : Image.network(pickedImage!.path, height: 150),

            const SizedBox(height: 12),

            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: pickImage,
                  icon: const Icon(Icons.image),
                  label: const Text('Pick Image'),
                ),
                const SizedBox(width: 8),
                if (pickedImage != null)
                  Expanded(
                    child: Text(
                      pickedImage!.name,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saveProduct,
                child: const Text('Save Product'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
