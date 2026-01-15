// admin/sidebar.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ethiomart/features/auth/bloc/auth_bloc.dart';
import 'package:ethiomart/features/auth/bloc/auth_state.dart';

class Sidebar extends StatefulWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;

  const Sidebar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  State<Sidebar> createState() => _SidebarState();
}

class _SidebarState extends State<Sidebar> {
  bool _loading = true;
  String _name = '';
  String? _imageUrl;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  void _fetchProfile() {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final authState = context.read<AuthBloc>().state;
      if (authState is AuthAuthenticated) {
        setState(() {
          _name = authState.user.email ?? '';
          // If your user model has an avatar field, map it here.
          // _imageUrl = authState.user.avatarUrl;
          _loading = false;
        });
      } else {
        setState(() {
          _loading = false;
        });
      }
    } catch (e) {
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      color: Colors.blueGrey[900],
      child: Column(
        children: [
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12.0),
            child: Row(
              children: [
                const SizedBox(width: 12),
                if (_loading)
                  const SizedBox(
                    width: 48,
                    height: 48,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.white24,
                    backgroundImage: _imageUrl != null && _imageUrl!.isNotEmpty
                        ? NetworkImage(_imageUrl!)
                        : null,
                    child: _imageUrl == null || _imageUrl!.isEmpty
                        ? const Icon(Icons.store, color: Colors.white, size: 28)
                        : null,
                  ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _loading ? 'Loading...' : (_name.isNotEmpty ? _name : 'Admin'),
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 12),
              ],
            ),
          ),
          const Divider(color: Colors.white24),
          _item('Dashboard', 0),
          _item('Category', 1),
          _item('Users', 2),
          _item('Sellers', 3),
          
        ],
      ),
    );
  }

  Widget _item(String title, int index) {
    return ListTile(
      selected: widget.selectedIndex == index,
      selectedTileColor: Colors.blueGrey,
      title: Text(title, style: const TextStyle(color: Colors.white)),
      onTap: () => widget.onItemSelected(index),
    );
  }
}
