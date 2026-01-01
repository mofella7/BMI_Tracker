import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/settings_controller.dart';
import '../../../../providers/auth_controller.dart';
import '../../../../core/constants/colors.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Consumer<SettingsController>(
        builder: (context, settings, child) {
          final auth = Provider.of<AuthController>(context, listen: false);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: SwitchListTile(
                  title: const Text('Dark Mode', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text('Enable dark theme'),
                  activeTrackColor: AppColors.primary,
                  activeThumbColor: Colors.white,
                  value: settings.isDarkMode,
                  onChanged: (val) {
                    settings.toggleTheme();
                  },
                  secondary:  Icon(
                    settings.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: const Text('Log Out', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                  onTap: () {
                    auth.signOut();
                    // AuthWrapper will handle navigation
                  },
                ),
              ),
              const SizedBox(height: 32),
              const Center(
                child: Text(
                  'Credits',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                elevation: 1,
                color: Colors.transparent, // Or minimal color
                shadowColor: Colors.transparent,
                child: Column(
                  children: const [
                    Text('Supervisor', style: TextStyle(color: Colors.grey)),
                    SizedBox(height: 4),
                    Text('Dr. Mustafa Gabaj', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    SizedBox(height: 16),
                    Text('Developeers', style: TextStyle(color: Colors.grey)),
                    SizedBox(height: 4),
                    Text('Mohammed Fellah', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text('Abdulrahman Al-Hajjaji', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text('Ahmed Al-Jamal', style: TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
