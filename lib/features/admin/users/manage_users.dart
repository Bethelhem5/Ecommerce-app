import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/api_service.dart';
import '../../../core/network/api_client.dart';
import '../../../features/auth/bloc/auth_bloc.dart';
import '../../../features/auth/bloc/auth_state.dart';

class ManageUserPage extends StatefulWidget {
  const ManageUserPage({super.key});

  @override
  State<ManageUserPage> createState() => _ManageUserPageState();
}

class _ManageUserPageState extends State<ManageUserPage> {
  List<Map<String, dynamic>> users = [];
  bool _loading = false;

  /// Extracts user_id safely from backend response
  String _extractId(Map<String, dynamic> user) {
    if (user['user_id'] != null) return user['user_id'].toString();
    if (user['id'] != null) return user['id'].toString();
    if (user['_id'] != null) return user['_id'].toString();
    return '';
  }

  @override
  void initState() {
    super.initState();
    fetchUsers();
  }

  /// Attach JWT token
  void _attachToken() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      ApiClient.setToken(authState.user.token);
    }
  }

  /// Fetch customers
  Future<void> fetchUsers() async {
    setState(() => _loading = true);
    _attachToken();

    try {
      final data = await ApiService.get('api/admin/customers');
      setState(() {
        users = List<Map<String, dynamic>>.from(data['customers']);
      });
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to load users: $e')));
      setState(() => users = []);
    } finally {
      setState(() => _loading = false);
    }
  }

  /// Create customer
  Future<void> createUser() async {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create Customer'),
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
      await ApiService.post('api/admin/customer', {
        'name': nameCtrl.text.trim(),
        'email': emailCtrl.text.trim(),
        'password': passCtrl.text.trim(),
      });
      await fetchUsers();
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Customer created')));
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Create failed: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  /// Delete customer
  Future<void> deleteUser(String id) async {
    if (id.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Missing user id')));
      return;
    }

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm delete'),
        content: const Text('Delete this user?'),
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
      await ApiService.delete('api/admin/customer/$id');
      await fetchUsers();
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('User deleted')));
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Delete failed: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  /// Block user
  Future<void> blockUser(String id) async {
    if (id.isEmpty) return;
    _attachToken();
    setState(() => _loading = true);

    try {
      await ApiService.put('api/admin/block/$id', {});
      await fetchUsers();
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('User blocked')));
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Block failed: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  /// Reactivate user
  Future<void> reactivateUser(String id) async {
    if (id.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reactivate failed: missing id')));
      return;
    }

    _attachToken();
    // debug info
    try {
      // ignore: avoid_print
      print('reactivateUser -> id=$id token=${ApiClient.getToken()}');
    } catch (_) {}

    setState(() => _loading = true);
    try {
      final resp = await ApiService.put('api/admin/reactivate/$id', {});
      try {
        // ignore: avoid_print
        print('reactivateUser response: $resp');
      } catch (_) {}
      await fetchUsers();
      final msg = (resp is Map && resp['message'] != null) ? resp['message'].toString() : 'User reactivated';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } catch (e) {
      try {
        // ignore: avoid_print
        print('reactivateUser error: $e');
      } catch (_) {}
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Reactivate failed: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('User Management')),
      floatingActionButton: FloatingActionButton(
        onPressed: createUser,
        child: const Icon(Icons.add),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: fetchUsers,
              child: users.isEmpty
                  ? const Center(child: Text('No users'))
                  : ListView.builder(
                      itemCount: users.length,
                      itemBuilder: (ctx, i) {
                        final u = users[i];
                        final id = _extractId(u);
                        final email = u['email'] ?? '';
                        final name = u['name'] ?? '';
                        final blocked = (u['status'] == 'blocked') || (u['blocked'] == true) || (u['isBlocked'] == true) || (u['active'] == false);

                        return ListTile(
                          leading: CircleAvatar(
                            child: Text(email.isNotEmpty ? email[0].toUpperCase() : '?'),
                          ),
                          title: Text(email),
                          subtitle: Text(name),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Always show Reactivate, Block and Delete icons.
                              IconButton(
                                icon: const Icon(Icons.refresh),
                                tooltip: 'Reactivate user',
                                onPressed: blocked ? () => reactivateUser(id) : null,
                              ),
                              IconButton(
                                icon: const Icon(Icons.block),
                                tooltip: 'Block user',
                                onPressed: blocked ? null : () => blockUser(id),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete),
                                tooltip: 'Delete user',
                                onPressed: () => deleteUser(id),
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
