import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../utils/theme_constants.dart';
import '../catalog/product_catalog_screen.dart';
import '../orders/order_history_screen.dart';
import '../profile/profile_screen.dart';
import '../demo_setup_screen.dart';
import '../employee/employee_management_home.dart';

// Using beautiful theme-level opacity extensions
// No more deprecated withValues(alpha:) calls - everything uses withValues() internally
// ignore_for_file: deprecated_member_use

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      DashboardTab(
        onNavigateToProducts: () => setState(() => _selectedIndex = 1),
        onNavigateToOrders: () => setState(() => _selectedIndex = 2),
      ),
      const ProductCatalogScreen(),
      const OrderHistoryScreen(),
      const ProfileScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return Scaffold(
          body: _screens[_selectedIndex],
          bottomNavigationBar: Consumer<AuthProvider>(
            builder: (context, authProvider, child) {
              return BottomNavigationBar(
                currentIndex: _selectedIndex,
                onTap: (index) {
                  setState(() {
                    _selectedIndex = index;
                  });
                },
                type: BottomNavigationBarType.fixed,
                backgroundColor: themeProvider.isDarkMode ? DarkAppColors.surface : AppColors.surface,
                selectedItemColor: themeProvider.isDarkMode ? DarkAppColors.primary : AppColors.primary,
                unselectedItemColor: themeProvider.isDarkMode
                    ? DarkAppColors.onSurface.withValues(alpha: 0.6)
                    : AppColors.onSurface.withValues(alpha: 0.6),
                items: const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.dashboard),
                    label: 'Dashboard',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.shopping_bag),
                    label: 'Products',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.receipt_long),
                    label: 'Orders',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.person),
                    label: 'Profile',
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class DashboardTab extends StatelessWidget {
  final VoidCallback onNavigateToProducts;
  final VoidCallback onNavigateToOrders;

  const DashboardTab({
    super.key,
    required this.onNavigateToProducts,
    required this.onNavigateToOrders,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthProvider, ThemeProvider>(
      builder: (context, authProvider, themeProvider, child) {
        final user = authProvider.userProfile;
        final isShopOwner = authProvider.isShopOwnerOrAdmin;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Dashboard'),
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
                  Icons.notifications,
                  color: themeProvider.isDarkMode ? DarkAppColors.onSurface : AppColors.onSurface,
                ),
                onPressed: () {
                  // Navigate to notifications
                },
              ),
              IconButton(
                icon: Icon(
                  Icons.chat,
                  color: themeProvider.isDarkMode ? DarkAppColors.onSurface : AppColors.onSurface,
                ),
                onPressed: () {
                  // Open AI chatbot
                  _showChatbot(context);
                },
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: themeProvider.isGlassyMode
                        ? LinearGradient(
                            colors: [
                              themeProvider.isDarkMode
                                  ? DarkAppColors.primary.withValues(alpha: 0.8)
                                  : AppColors.primary.withValues(alpha: 0.8),
                              themeProvider.isDarkMode
                                  ? DarkAppColors.primaryVariant.withValues(alpha: 0.9)
                                  : AppColors.primaryVariant.withValues(alpha: 0.9),
                            ],
                          )
                        : LinearGradient(
                            colors: [
                              themeProvider.isDarkMode ? DarkAppColors.primary : AppColors.primary,
                              themeProvider.isDarkMode ? DarkAppColors.primaryVariant : AppColors.primaryVariant,
                            ],
                          ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: themeProvider.isDarkMode ? DarkAppColors.onPrimary : AppColors.onPrimary,
                            backgroundImage: user?.photoUrl != null
                                ? NetworkImage(user!.photoUrl!)
                                : null,
                            child: user?.photoUrl == null
                                ? Icon(
                                    Icons.person,
                                    size: 30,
                                    color: themeProvider.isDarkMode ? DarkAppColors.primary : AppColors.primary,
                                  )
                                : null,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Welcome back,',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.9),
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  user?.displayName ?? 'User',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        isShopOwner
                            ? 'Manage your tailoring shop efficiently'
                            : 'Discover perfect tailoring services',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // Quick Actions
                Text(
                  'Quick Actions',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: themeProvider.isDarkMode ? DarkAppColors.onBackground : AppColors.onBackground,
                  ),
                ),
                const SizedBox(height: 16),

                if (isShopOwner) ...[
                  // Shop Owner Actions
                  Row(
                    children: [
                      Expanded(
                        child: _QuickActionCard(
                          icon: Icons.add_box,
                          title: 'Add Product',
                          color: Colors.green,
                          onTap: () {
                            // Navigate to add product
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _QuickActionCard(
                          icon: Icons.inventory,
                          title: 'Manage Stock',
                          color: Colors.orange,
                          onTap: () {
                            // Navigate to inventory
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _QuickActionCard(
                          icon: Icons.people,
                          title: 'Customers',
                          color: Colors.blue,
                          onTap: () {
                            // Navigate to customers
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _QuickActionCard(
                          icon: Icons.analytics,
                          title: 'Reports',
                          color: Colors.purple,
                          onTap: () {
                            // Navigate to reports
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _QuickActionCard(
                          icon: Icons.build,
                          title: 'Demo Setup',
                          color: Colors.teal,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const DemoSetupScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _QuickActionCard(
                          icon: Icons.work,
                          title: 'Employee Mgmt',
                          color: Colors.green,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const EmployeeManagementHome(),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  // Customer Actions
                  Row(
                    children: [
                      Expanded(
                        child: _QuickActionCard(
                          icon: Icons.shopping_bag,
                          title: 'Browse Products',
                          color: Colors.blue,
                          onTap: onNavigateToProducts,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _QuickActionCard(
                          icon: Icons.receipt_long,
                          title: 'My Orders',
                          color: Colors.green,
                          onTap: onNavigateToOrders,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _QuickActionCard(
                          icon: Icons.favorite,
                          title: 'Favorites',
                          color: Colors.red,
                          onTap: () {
                            // Navigate to favorites
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _QuickActionCard(
                          icon: Icons.chat,
                          title: 'AI Assistant',
                          color: Colors.purple,
                          onTap: () {
                            _showChatbot(context);
                          },
                        ),
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 32),

                // Recent Activity
                Text(
                  'Recent Activity',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: themeProvider.isDarkMode ? DarkAppColors.onBackground : AppColors.onBackground,
                  ),
                ),
                const SizedBox(height: 16),

                // Recent activity items would go here
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: themeProvider.isDarkMode ? DarkAppColors.surface : AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: themeProvider.isDarkMode
                          ? DarkAppColors.onSurface.withValues(alpha:0.2)
                          : AppColors.onSurface.withValues(alpha:0.2),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: themeProvider.isDarkMode
                            ? DarkAppColors.onSurface.withValues(alpha:0.7)
                            : AppColors.onSurface.withValues(alpha:0.7),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'No recent activity yet. Start exploring our services!',
                          style: TextStyle(
                            color: themeProvider.isDarkMode
                                ? DarkAppColors.onSurface.withValues(alpha:0.7)
                                : AppColors.onSurface.withValues(alpha:0.7),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showChatbot(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: themeProvider.isDarkMode ? DarkAppColors.surface : AppColors.surface,
        child: Container(
          width: 400,
          height: 500,
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(
                    Icons.smart_toy,
                    color: themeProvider.isDarkMode ? DarkAppColors.primary : AppColors.primary,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'AI Assistant',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: themeProvider.isDarkMode ? DarkAppColors.onSurface : AppColors.onSurface,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: Icon(
                      Icons.close,
                      color: themeProvider.isDarkMode ? DarkAppColors.onSurface : AppColors.onSurface,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              Divider(
                color: themeProvider.isDarkMode
                    ? DarkAppColors.onSurface.withValues(alpha:0.2)
                    : AppColors.onSurface.withValues(alpha:0.2),
              ),
              Expanded(
                child: ListView(
                  children: [
                    _ChatBubble(
                      message: "Hello! I'm your AI tailoring assistant. How can I help you today?",
                      isUser: false,
                      themeProvider: themeProvider,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: themeProvider.isDarkMode
                        ? DarkAppColors.onSurface.withValues(alpha:0.3)
                        : AppColors.onSurface.withValues(alpha:0.3),
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Type your message...',
                        style: TextStyle(
                          color: themeProvider.isDarkMode
                              ? DarkAppColors.onSurface.withValues(alpha:0.7)
                              : AppColors.onSurface.withValues(alpha:0.7),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.send,
                        color: themeProvider.isDarkMode ? DarkAppColors.primary : AppColors.primary,
                      ),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: themeProvider.isDarkMode ? DarkAppColors.surface : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: themeProvider.isDarkMode
                ? DarkAppColors.onSurface.withValues(alpha:0.2)
                : AppColors.onSurface.withValues(alpha:0.2),
          ),
          boxShadow: themeProvider.isGlassyMode
              ? null
              : [
                  BoxShadow(
                    color: themeProvider.isDarkMode
                        ? DarkAppColors.onSurface.withValues(alpha:0.1)
                        : AppColors.onSurface.withValues(alpha:0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: themeProvider.isDarkMode ? DarkAppColors.onSurface : AppColors.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final String message;
  final bool isUser;
  final ThemeProvider themeProvider;

  const _ChatBubble({
    required this.message,
    required this.isUser,
    required this.themeProvider,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isUser
              ? (themeProvider.isDarkMode ? DarkAppColors.primary : AppColors.primary)
              : (themeProvider.isDarkMode ? DarkAppColors.surface : AppColors.background),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          message,
          style: TextStyle(
            color: isUser
                ? (themeProvider.isDarkMode ? DarkAppColors.onPrimary : AppColors.onPrimary)
                : (themeProvider.isDarkMode ? DarkAppColors.onSurface : AppColors.onSurface),
          ),
        ),
      ),
    );
  }
}
