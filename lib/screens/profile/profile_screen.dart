import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../services/auth_service.dart';
import '../../utils/theme_constants.dart';
import '../auth/login_screen.dart';

// Using beautiful theme-level opacity extensions
// No more deprecated withValues(alpha:) calls - everything uses withValues() internally
// ignore_for_file: deprecated_member_use

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthProvider, ThemeProvider>(
      builder: (context, authProvider, themeProvider, child) {
        final user = authProvider.userProfile;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Profile'),
            backgroundColor: themeProvider.isDarkMode ? DarkAppColors.surface : AppColors.surface,
            elevation: 0,
            iconTheme: IconThemeData(
              color: themeProvider.isDarkMode ? DarkAppColors.onSurface : AppColors.onSurface,
            ),
            titleTextStyle: TextStyle(
              color: themeProvider.isDarkMode ? DarkAppColors.onSurface : AppColors.onSurface,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
            actions: [
              IconButton(
                icon: Icon(
                  Icons.logout,
                  color: themeProvider.isDarkMode ? DarkAppColors.onSurface : AppColors.onSurface,
                ),
                onPressed: () => _showLogoutDialog(context),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profile Header
                Center(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundImage: user?.photoUrl != null
                            ? NetworkImage(user!.photoUrl!)
                            : null,
                        child: user?.photoUrl == null
                            ? Icon(
                                Icons.person,
                                size: 50,
                                color: themeProvider.isDarkMode
                                    ? DarkAppColors.onSurface.withValues(alpha:0.5)
                                    : AppColors.onSurface.withValues(alpha:0.5),
                              )
                            : null,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        user?.displayName ?? 'User',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: themeProvider.isDarkMode ? DarkAppColors.onBackground : AppColors.onBackground,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user?.email ?? '',
                        style: TextStyle(
                          fontSize: 16,
                          color: themeProvider.isDarkMode
                              ? DarkAppColors.onSurface.withValues(alpha:0.7)
                              : AppColors.onSurface.withValues(alpha:0.7),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: authProvider.isShopOwnerOrAdmin
                              ? (themeProvider.isDarkMode
                                  ? Colors.orange.shade900.withValues(alpha:0.3)
                                  : Colors.orange.shade100)
                              : (themeProvider.isDarkMode
                                  ? AppColors.primary.withValues(alpha:0.2)
                                  : AppColors.primary.withValues(alpha:0.1)),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          authProvider.userRole == UserRole.customer
                              ? 'Customer'
                              : authProvider.userRole == UserRole.shopOwner
                                  ? 'Shop Owner'
                                  : 'Admin',
                          style: TextStyle(
                            color: authProvider.isShopOwnerOrAdmin
                                ? (themeProvider.isDarkMode
                                    ? Colors.orange.shade300
                                    : Colors.orange.shade700)
                                : (themeProvider.isDarkMode
                                    ? AppColors.primary
                                    : AppColors.primary),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // Profile Options
                Text(
                  'Account Settings',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: themeProvider.isDarkMode ? DarkAppColors.onBackground : AppColors.onBackground,
                  ),
                ),
                const SizedBox(height: 16),

                _ProfileOption(
                  icon: Icons.person,
                  title: 'Personal Information',
                  subtitle: 'Update your profile details',
                  onTap: () {
                    // Navigate to edit profile
                  },
                ),

                _ProfileOption(
                  icon: Icons.lock,
                  title: 'Change Password',
                  subtitle: 'Update your password',
                  onTap: () {
                    // Navigate to change password
                  },
                ),

                _ProfileOption(
                  icon: Icons.straighten,
                  title: 'Measurements',
                  subtitle: 'Manage your body measurements',
                  onTap: () {
                    // Navigate to measurements
                  },
                ),

                _ProfileOption(
                  icon: Icons.location_on,
                  title: 'Address Book',
                  subtitle: 'Manage delivery addresses',
                  onTap: () {
                    // Navigate to address book
                  },
                ),

                const SizedBox(height: 32),

                Text(
                  'App Preferences',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: themeProvider.isDarkMode ? DarkAppColors.onBackground : AppColors.onBackground,
                  ),
                ),
                const SizedBox(height: 16),

                // Theme Selection
                _buildThemeSelection(context),

                const SizedBox(height: 32),

                Text(
                  'Support',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: themeProvider.isDarkMode ? DarkAppColors.onBackground : AppColors.onBackground,
                  ),
                ),
                const SizedBox(height: 16),

                _ProfileOption(
                  icon: Icons.help,
                  title: 'Help & Support',
                  subtitle: 'Get help and contact support',
                  onTap: () {
                    // Navigate to help
                  },
                ),

                _ProfileOption(
                  icon: Icons.info,
                  title: 'About',
                  subtitle: 'App version and information',
                  onTap: () {
                    _showAboutDialog(context);
                  },
                ),

                const SizedBox(height: 32),

                // Logout Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () => _showLogoutDialog(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade600,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Logout',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final authProvider = Provider.of<AuthProvider>(context, listen: false);
              await authProvider.signOut();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeSelection(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return Column(
          children: [
            _ThemeOption(
              icon: Icons.light_mode,
              title: 'Light Mode',
              subtitle: 'Clean and bright interface',
              color: AppColors.primary,
              isSelected: themeProvider.isLightMode,
              onTap: () => themeProvider.switchToLightMode(),
            ),
            _ThemeOption(
              icon: Icons.dark_mode,
              title: 'Dark Mode',
              subtitle: 'Easy on the eyes in low light',
              color: DarkAppColors.primary,
              isSelected: themeProvider.isDarkMode,
              onTap: () => themeProvider.switchToDarkMode(),
            ),
          ],
        );
      },
    );
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Tailoring Shop Management',
      applicationVersion: '1.0.0',
      applicationLegalese: '© 2024 Tailoring App',
      children: [
        const SizedBox(height: 16),
        const Text(
          'AI-Enabled Web-Based Tailoring Shop Management System with Customer Support Chatbot.',
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _ProfileOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ProfileOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: themeProvider.isDarkMode
                ? AppColors.primary.withValues(alpha:0.1)
                : AppColors.primary.withValues(alpha:0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: themeProvider.isDarkMode ? AppColors.primary : AppColors.primary,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: themeProvider.isDarkMode ? DarkAppColors.onSurface : AppColors.onSurface,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: themeProvider.isDarkMode
                ? DarkAppColors.onSurface.withValues(alpha:0.7)
                : AppColors.onSurface.withValues(alpha:0.7),
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: themeProvider.isDarkMode
              ? DarkAppColors.onSurface.withValues(alpha:0.5)
              : AppColors.onSurface.withValues(alpha:0.5),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(
            color: themeProvider.isDarkMode
                ? DarkAppColors.onSurface.withValues(alpha:0.2)
                : AppColors.onSurface.withValues(alpha:0.2),
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _ThemeOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isSelected ? color.withValues(alpha:0.1) : Colors.grey.shade50,
            borderRadius: BorderRadius.circular(8),
            border: isSelected ? Border.all(color: color.withValues(alpha:0.3)) : null,
          ),
          child: Icon(
            icon,
            color: isSelected ? color : Colors.grey.shade600,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? color : null,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: isSelected
            ? Icon(Icons.check_circle, color: color)
            : Icon(Icons.radio_button_unchecked, color: Colors.grey.shade400),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(
            color: isSelected ? color.withValues(alpha:0.3) : Colors.grey.shade200,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
