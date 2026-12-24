import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _name = 'Ubaid GUl';

  Future<void> _editProfile() async {
    final newName = await Navigator.pushNamed(
      context,
      '/editProfile',
      arguments: _name,
    );
    if (!mounted) return;
    if (newName is String) {
      setState(() => _name = newName);
    }
  }

  void _showInfo(String title, String message) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _showInfo('Logged out', 'You have been logged out.');
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Column(
            children: [
              CircleAvatar(
                radius: 55,
                backgroundColor: AppColors.lime,
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/profile.png',
                    width: 102,
                    height: 102,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.person, size: 55),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _name,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text('Hayatabad, Peshawar'),
            ],
          ),
          const SizedBox(height: 24),
          _option(Icons.edit, 'Edit Profile', _editProfile),
          _option(
            Icons.notifications,
            'Notifications',
            () => _showInfo('Notifications', 'You have no new notifications.'),
          ),
          _option(
            Icons.lock,
            'Privacy',
            () => _showInfo('Privacy', 'This demo app does not collect data.'),
          ),
          _option(Icons.logout, 'Logout', _confirmLogout),
        ],
      ),
    );
  }

  Widget _option(IconData icon, String title, VoidCallback onTap) {
    return Card(
      color: Colors.white,
      child: ListTile(
        leading: Icon(icon, color: AppColors.darkGreen),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
