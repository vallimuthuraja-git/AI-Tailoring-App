import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/auth_service.dart' as auth;
import '../../widgets/role_based_guard.dart';
import 'employee_list_simple.dart';
import 'employee_performance_dashboard.dart';

class EmployeeManagementHome extends StatefulWidget {
  const EmployeeManagementHome({super.key});

  @override
  State<EmployeeManagementHome> createState() => _EmployeeManagementHomeState();
}

class _EmployeeManagementHomeState extends State<EmployeeManagementHome> {
  int _selectedTab = 0;

  final List<Widget> _tabs = [
    const EmployeeListSimple(),
    const EmployeePerformanceDashboard(),
  ];

  final List<String> _tabTitles = [
    'Employee List',
    'Performance Dashboard',
  ];

  final List<IconData> _tabIcons = [
    Icons.people,
    Icons.analytics,
  ];

  @override
  Widget build(BuildContext context) {
    return RoleBasedRouteGuard(
      requiredRole: auth.UserRole.shopOwner,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Employee Management'),
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
        ),
        body: _tabs[_selectedTab],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedTab,
          onTap: (index) {
            setState(() {
              _selectedTab = index;
            });
          },
          items: List.generate(
            _tabs.length,
            (index) => BottomNavigationBarItem(
              icon: Icon(_tabIcons[index]),
              label: _tabTitles[index],
            ),
          ),
        ),
        floatingActionButton: _selectedTab == 0
            ? Consumer<AuthProvider>(
                builder: (context, authProvider, child) {
                  if (authProvider.isShopOwnerOrAdmin) {
                    return FloatingActionButton.extended(
                      onPressed: () {
                        // Navigate to add employee screen
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => Container(), // Placeholder for now
                          ),
                        );
                      },
                      icon: const Icon(Icons.person_add),
                      label: const Text('Add Employee'),
                    );
                  }
                  return const SizedBox.shrink();
                },
              )
            : null,
      ),
    );
  }
}