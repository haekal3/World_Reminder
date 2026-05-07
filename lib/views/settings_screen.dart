import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/app_provider.dart';
import 'login_screen.dart';
import 'edit_profile_screen.dart';
import 'notifications_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileCard(context),
            const SizedBox(height: 32),
            _buildSectionTitle('Notifications'),
            const SizedBox(height: 16),
            _buildNotificationsCard(context),
            const SizedBox(height: 32),
            _buildSectionTitle('General'),
            const SizedBox(height: 16),
            _buildGeneralCard(context),
            const SizedBox(height: 40),
            _buildLogOutButton(context),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFFF8F9FA),
      elevation: 0,
      title: const Text('Settings', style: TextStyle(color: Color(0xFF0A0A5A), fontWeight: FontWeight.bold)),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_none, color: Color(0xFF0A0A5A)),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const NotificationsScreen()),
            );
          },
        ),
      ],
    );
  }

  Widget _buildProfileCard(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        final isLoggedIn = provider.isLoggedIn;
        final user = provider.currentUser;
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Container(
                  width: 70,
                  height: 70,
                  color: Colors.grey.shade300,
                  child: const Icon(Icons.person, size: 40, color: Colors.white),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isLoggedIn ? user!.name : 'Guest User',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0A0A5A)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isLoggedIn ? '@${user!.username}' : 'Sign in to sync your data',
                      style: const TextStyle(fontSize: 14, color: Colors.grey, height: 1.4),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {
                  if (isLoggedIn) {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const EditProfileScreen()));
                  } else {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: Colors.grey.shade100, shape: BoxShape.circle),
                  child: Icon(
                    isLoggedIn ? Icons.edit : Icons.login,
                    color: const Color(0xFF0A0A5A),
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0A0A5A)));
  }

  Widget _buildNotificationsCard(BuildContext context) {
    final provider = context.watch<AppProvider>();
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          _buildListTile(
            icon: Icons.alarm,
            title: 'Daily Reminders',
            subtitle: 'Get notified to study daily',
            trailing: Switch(
              value: provider.isDailyReminderEnabled,
              activeColor: const Color(0xFF0A0A5A),
              onChanged: (value) {
                provider.toggleDailyReminder(value);
              },
            ),
          ),
          Divider(height: 1, color: Colors.grey.shade200, indent: 60, endIndent: 20),
          _buildListTile(
            icon: Icons.access_time,
            title: 'Reminder Time',
            subtitle: 'When should we remind you?',
            trailing: GestureDetector(
              onTap: () async {
                final TimeOfDay? picked = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.now(),
                );
                if (picked != null && mounted) {
                  provider.setReminderTime(picked.format(context));
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(10)),
                child: Text(
                  provider.reminderTime, 
                  textAlign: TextAlign.center, 
                  style: const TextStyle(color: Color(0xFF0A0A5A), fontWeight: FontWeight.bold)
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGeneralCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          _buildListTile(
            icon: Icons.info_outline, 
            title: 'About', 
            subtitle: 'Version 1.0.0', 
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'World Reminder',
                applicationVersion: '1.0.0',
                applicationIcon: const Icon(Icons.book, color: Color(0xFF0A0A5A)),
                children: [
                  const Text('World Reminder is your personal vocabulary builder app.')
                ],
              );
            }
          ),
        ],
      ),
    );
  }

  Widget _buildListTile({
    required IconData icon, 
    required String title, 
    required String subtitle, 
    required Widget trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF0A0A5A), size: 28),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: const TextStyle(fontSize: 14, color: Colors.grey)),
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }

  Widget _buildLogOutButton(BuildContext context) {
    final isLoggedIn = context.watch<AppProvider>().isLoggedIn;
    if (!isLoggedIn) return const SizedBox.shrink();

    return SizedBox(
      width: double.infinity,
      height: 55,
      child: OutlinedButton(
        onPressed: () {
          context.read<AppProvider>().logout();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Logged Out Successfully')),
          );
        },
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Colors.redAccent),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
        child: const Text('Log Out', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.redAccent)),
      ),
    );
  }
}
