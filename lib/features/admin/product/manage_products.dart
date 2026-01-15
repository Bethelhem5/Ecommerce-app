import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/api_service.dart';
import '../../../core/network/api_client.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_state.dart';

class ManageProductsPage extends StatefulWidget {
  const ManageProductsPage({Key? key}) : super(key: key);

  @override
  State<ManageProductsPage> createState() => _ManageProductsPageState();
}

class _ManageProductsPageState extends State<ManageProductsPage> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data = await ApiService.getList('api/products');
      setState(() {
        _items = data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('fetchProducts error: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _createOrEdit({Map<String, dynamic>? item}) async {
    final nameCtrl = TextEditingController(text: item?['name']?.toString() ?? '');
    final priceCtrl = TextEditingController(text: item?['price']?.toString() ?? '');
    final descCtrl = TextEditingController(text: item?['description']?.toString() ?? '');
    final imageCtrl = TextEditingController(text: item?['image']?.toString() ?? item?['imageUrl']?.toString() ?? '');

    final res = await showDialog<bool>(context: context, builder: (_) {
      return AlertDialog(
        title: Text(item == null ? 'Add Product' : 'Edit Product'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
            TextField(controller: priceCtrl, decoration: const InputDecoration(labelText: 'Price'), keyboardType: TextInputType.number),
            TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description')),
            TextField(controller: imageCtrl, decoration: const InputDecoration(labelText: 'Image URL (or leave blank)')),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Save')),
        ],
      );
    });

    if (res != true) return;

    final body = {
      'name': nameCtrl.text,
      'price': priceCtrl.text,
      'description': descCtrl.text,
      'image': imageCtrl.text,
    };

    try {
      setState(() => _loading = true);
      // ensure token is attached from AuthBloc
      final auth = context.read<AuthBloc>().state;
      if (auth is AuthAuthenticated && auth.user.token != null) ApiClient.setToken(auth.user.token);

      if (item == null) {
        await ApiService.post('api/products', body);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Product created')));
      } else {
        final id = _extractId(item);
        await ApiService.put('api/products/$id', body);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Product updated')));
      }
      await _load();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('saveProduct error: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _delete(Map<String, dynamic> item) async {
    final ok = await showDialog<bool>(context: context, builder: (_) {
      return AlertDialog(
        title: const Text('Delete product?'),
        content: Text('Delete "${item['name'] ?? 'item'}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      );
    });
    if (ok != true) return;

    try {
      setState(() => _loading = true);
      final auth = context.read<AuthBloc>().state;
      if (auth is AuthAuthenticated && auth.user.token != null) ApiClient.setToken(auth.user.token);
      final id = _extractId(item);
      await ApiService.delete('api/products/$id');
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Product deleted')));
      await _load();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('deleteProduct error: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  String _extractId(Map<String, dynamic> item) {
    final id = item['id'] ?? item['_id'] ?? item['productId'] ?? item['product_id'];
    return id?.toString() ?? 'unknown';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Products'),
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: () => _createOrEdit()),
          IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView.builder(
                itemCount: _items.length,
                itemBuilder: (ctx, i) {
                  final it = _items[i];
                  return ListTile(
                    leading: (it['image'] is String && (it['image'] as String).isNotEmpty)
                        ? Image.network(it['image'] ?? it['imageUrl'] ?? '', width: 56, height: 56, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.image))
                        : const CircleAvatar(child: Icon(Icons.shopping_bag)),
                    title: Text(it['name']?.toString() ?? 'Unnamed'),
                    subtitle: Text('Price: ${it['price'] ?? 'N/A'}'),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      IconButton(icon: const Icon(Icons.edit), onPressed: () => _createOrEdit(item: it)),
                      IconButton(icon: const Icon(Icons.delete), onPressed: () => _delete(it)),
                    ]),
                  );
                }),
      ),
    );
  }
}
