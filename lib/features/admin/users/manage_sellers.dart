import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/api_service.dart';
import '../../../core/network/api_client.dart';
import '../../../features/auth/bloc/auth_bloc.dart';
import '../../../features/auth/bloc/auth_state.dart';

class ManageSellerPage extends StatefulWidget {
  const ManageSellerPage({super.key});

  @override
  State<ManageSellerPage> createState() => _ManageSellerPageState();
}

class _ManageSellerPageState extends State<ManageSellerPage> {
  List<Map<String, dynamic>> sellers = [];
  bool _loading = false;

  void _attachToken() {
    try {
      final authState = context.read<AuthBloc>().state;
      if (authState is AuthAuthenticated) ApiClient.setToken(authState.user.token);
    } catch (_) {}
  }

  String _extractId(dynamic item) {
    if (item == null) return '';
    if (item is String) return item;
    if (item is num) return item.toString();
    if (item is Map) {
      final map = Map<String, dynamic>.from(item);
      for (final key in ['_id', 'id', 'userId', 'user_id', 'uid']) {
        final v = map[key];
        if (v != null && v.toString().isNotEmpty) return v.toString();
      }
    }
    return '';
  }

  @override
  void initState() {
    super.initState();
    fetchSellers();
  }

  Future<void> fetchSellers() async {
    setState(() => _loading = true);
    _attachToken();
    try {
      final data = await ApiService.getList('api/admin/sellers');
      final parsed = <Map<String, dynamic>>[];
      for (var e in data) {
        if (e is Map) parsed.add(Map<String, dynamic>.from(e));
      }
      setState(() => sellers = parsed);
    } catch (e) {
      try {
        // ignore: avoid_print
        print('fetchSellers error: $e');
      } catch (_) {}
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to load sellers: $e')));
      setState(() => sellers = []);
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> createSeller() async {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create Seller'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
            TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email')),
            TextField(controller: passCtrl, decoration: const InputDecoration(labelText: 'Password'), obscureText: true),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Create')),
        ],
      ),
    );

    if (result != true) return;

    _attachToken();
    setState(() => _loading = true);
    try {
      await ApiService.post('api/admin/seller', {
        'name': nameCtrl.text.trim(),
        'email': emailCtrl.text.trim(),
        'password': passCtrl.text.trim(),
      });
      await fetchSellers();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Seller created')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Create failed: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> deleteSeller(String id) async {
    if (id.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Missing seller id')));
      return;
    }

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm delete'),
        content: const Text('Delete this seller?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );

    if (ok != true) return;

    _attachToken();
    setState(() => _loading = true);
    try {
      await ApiService.delete('api/admin/seller/$id');
      await fetchSellers();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Seller deleted')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Delete failed: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> blockSeller(String id) async {
    if (id.isEmpty) return;
    _attachToken();
    setState(() => _loading = true);
    try {
      await ApiService.put('api/admin/block/$id', {});
      await fetchSellers();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Seller blocked')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Block failed: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> reactivateSeller(String id) async {
    if (id.isEmpty) return;
    _attachToken();
    setState(() => _loading = true);
    try {
      final resp = await ApiService.put('api/admin/reactivate/$id', {});
      await fetchSellers();
      final msg = (resp is Map && resp['message'] != null) ? resp['message'].toString() : 'Seller reactivated';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Reactivate failed: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Seller Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_business),
            tooltip: 'Create seller',
            onPressed: createSeller,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: fetchSellers,
              child: sellers.isEmpty
                  ? const Center(child: Text('No sellers'))
                  : ListView.builder(
                      itemCount: sellers.length,
                      itemBuilder: (ctx, i) {
                        final s = sellers[i];
                        final id = _extractId(s);
                        final email = (s['email'] ?? '') as String;
                        final name = (s['name'] ?? s['company'] ?? '') as String;
                        final blocked = (s['status'] == 'blocked') || (s['blocked'] == true) || (s['active'] == false);

                        return ListTile(
                          leading: CircleAvatar(child: Text(email.isNotEmpty ? email[0].toUpperCase() : '?')),
                          title: Text(email),
                          subtitle: Text(name),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.refresh),
                                tooltip: 'Reactivate seller',
                                onPressed: blocked ? () => reactivateSeller(id) : null,
                              ),
                              IconButton(
                                icon: const Icon(Icons.block),
                                tooltip: 'Block seller',
                                onPressed: blocked ? null : () => blockSeller(id),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete),
                                tooltip: 'Delete seller',
                                onPressed: () => deleteSeller(id),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}
