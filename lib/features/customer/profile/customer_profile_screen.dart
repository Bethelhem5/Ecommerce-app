import 'package:flutter/material.dart';
import '../../../../core/api_service.dart';
import '../../seller/profile/profile_model.dart';

class CustomerProfileScreen extends StatefulWidget {
  const CustomerProfileScreen({super.key});

  @override
  State<CustomerProfileScreen> createState() => _CustomerProfileScreenState();
}

class _CustomerProfileScreenState extends State<CustomerProfileScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();

  final _oldPassCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      final res = await ApiService.get('api/auth/profile');
      final user = UserProfile.fromJson(res['user']);

      _nameCtrl.text = user.name;
      _emailCtrl.text = user.email;
    } catch (e) {
      showSnack('Failed to load profile');
    }
    setState(() => loading = false);
  }

  Future<void> updateProfile() async {
    try {
      await ApiService.put('api/auth/profile', {
        'name': _nameCtrl.text,
        'email': _emailCtrl.text,
      });
      showSnack('Profile updated');
    } catch (e) {
      showSnack('Update failed');
    }
  }

  Future<void> changePassword() async {
    try {
      await ApiService.put('api/authprofile/change-password', {
        'oldPassword': _oldPassCtrl.text,
        'newPassword': _newPassCtrl.text,
      });
      showSnack('Password changed');
      _oldPassCtrl.clear();
      _newPassCtrl.clear();
    } catch (e) {
      showSnack('Password change failed');
    }
  }

  void showSnack(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Profile Info',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),

            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            TextField(
              controller: _emailCtrl,
              decoration: const InputDecoration(labelText: 'Email'),
            ),

            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: updateProfile,
              child: const Text('Update Profile'),
            ),

            const Divider(height: 40),

            const Text('Change Password',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

            TextField(
              controller: _oldPassCtrl,
              obscureText: true,
              decoration:
                  const InputDecoration(labelText: 'Current Password'),
            ),
            TextField(
              controller: _newPassCtrl,
              obscureText: true,
              decoration:
                  const InputDecoration(labelText: 'New Password'),
            ),

            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: changePassword,
              child: const Text('Change Password'),
            ),
          ],
        ),
      ),
    );
  }
}
