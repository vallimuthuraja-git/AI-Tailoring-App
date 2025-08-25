import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/role_based_guard.dart';
import '../../services/auth_service.dart' as auth;

class EmployeeListSimple extends StatefulWidget {
  const EmployeeListSimple({super.key});

  @override
  State<EmployeeListSimple> createState() => _EmployeeListSimpleState();
}

class _EmployeeListSimpleState extends State<EmployeeListSimple> {
  // Mock employee data for testing
  final List<Map<String, dynamic>> mockEmployees = [
    {
      'id': '1',
      'name': 'John Doe',
      'email': 'john@example.com',
      'skills': ['Stitching', 'Cutting'],
      'experience': 5,
      'status': 'Active',
      'rating': 4.5,
      'ordersCompleted': 25,
    },
    {
      'id': '2',
      'name': 'Jane Smith',
      'email': 'jane@example.com',
      'skills': ['Finishing', 'Alterations'],
      'experience': 3,
      'status': 'Active',
      'rating': 4.2,
      'ordersCompleted': 15,
    },
    {
      'id': '3',
      'name': 'Mike Johnson',
      'email': 'mike@example.com',
      'skills': ['Pattern Making', 'Cutting'],
      'experience': 7,
      'status': 'Active',
      'rating': 4.8,
      'ordersCompleted': 45,
    },
  ];

  String _searchQuery = '';
  String _selectedFilter = 'All';

  List<Map<String, dynamic>> get filteredEmployees {
    var employees = mockEmployees;

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      employees = employees.where((employee) {
        final name = employee['name'].toString().toLowerCase();
        final email = employee['email'].toString().toLowerCase();
        final query = _searchQuery.toLowerCase();
        return name.contains(query) || email.contains(query);
      }).toList();
    }

    // Apply status filter
    if (_selectedFilter != 'All') {
      employees = employees.where((employee) {
        return employee['status'] == _selectedFilter;
      }).toList();
    }

    return employees;
  }

  @override
  Widget build(BuildContext context) {
    return RoleBasedRouteGuard(
      requiredRole: auth.UserRole.shopOwner,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Employee Management'),
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.analytics),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Performance Dashboard - Coming Soon!')),
                );
              },
              tooltip: 'Performance Dashboard',
            ),
          ],
        ),
        body: Column(
          children: [
            // Search and Filter Section
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Search Bar
                  TextField(
                    decoration: InputDecoration(
                      hintText: 'Search employees...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Theme.of(context).colorScheme.surface,
                    ),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                  ),

                  const SizedBox(height: 12),

                  // Filter Chips
                  Wrap(
                    spacing: 8,
                    children: [
                      FilterChip(
                        label: const Text('All'),
                        selected: _selectedFilter == 'All',
                        onSelected: (selected) {
                          setState(() {
                            _selectedFilter = selected ? 'All' : 'All';
                          });
                        },
                      ),
                      FilterChip(
                        label: const Text('Active'),
                        selected: _selectedFilter == 'Active',
                        onSelected: (selected) {
                          setState(() {
                            _selectedFilter = selected ? 'Active' : 'All';
                          });
                        },
                      ),
                      FilterChip(
                        label: const Text('Inactive'),
                        selected: _selectedFilter == 'Inactive',
                        onSelected: (selected) {
                          setState(() {
                            _selectedFilter = selected ? 'Inactive' : 'All';
                          });
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Employee List
            Expanded(
              child: filteredEmployees.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.people, size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text(
                            'No employees found',
                            style: TextStyle(fontSize: 18, color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: filteredEmployees.length,
                      itemBuilder: (context, index) {
                        final employee = filteredEmployees[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              // Navigate to employee details
                              _showEmployeeDetails(context, employee);
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 24,
                                        backgroundColor: Theme.of(context).primaryColor,
                                        child: Text(
                                          employee['name'].toString()[0].toUpperCase(),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              employee['name'],
                                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              employee['email'],
                                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                color: Colors.grey[600],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: employee['status'] == 'Active'
                                              ? Colors.green[100]
                                              : Colors.red[100],
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          employee['status'],
                                          style: TextStyle(
                                            color: employee['status'] == 'Active'
                                                ? Colors.green[800]
                                                : Colors.red[800],
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 12),

                                  // Skills and Stats Row
                                  Row(
                                    children: [
                                      // Skills
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Skills',
                                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                color: Colors.grey[600],
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Wrap(
                                              spacing: 4,
                                              children: (employee['skills'] as List).take(2).map((skill) {
                                                return Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                                                    borderRadius: BorderRadius.circular(8),
                                                  ),
                                                  child: Text(
                                                    skill.toString(),
                                                    style: TextStyle(
                                                      fontSize: 10,
                                                      color: Theme.of(context).colorScheme.primary,
                                                    ),
                                                  ),
                                                );
                                              }).toList(),
                                            ),
                                          ],
                                        ),
                                      ),

                                      // Stats
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: [
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.end,
                                              children: [
                                                const Icon(Icons.star, size: 16, color: Colors.amber),
                                                const SizedBox(width: 4),
                                                Text(
                                                  employee['rating'].toString(),
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 14,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${employee['ordersCompleted']} orders',
                                              style: TextStyle(
                                                fontSize: 10,
                                                color: Colors.grey[600],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
        floatingActionButton: Consumer<AuthProvider>(
          builder: (context, authProvider, child) {
            if (authProvider.isShopOwnerOrAdmin) {
              return FloatingActionButton.extended(
                onPressed: () {
                  _showAddEmployeeDialog(context);
                },
                icon: const Icon(Icons.person_add),
                label: const Text('Add Employee'),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  void _showEmployeeDetails(BuildContext context, Map<String, dynamic> employee) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(employee['name']),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Email: ${employee['email']}'),
            Text('Experience: ${employee['experience']} years'),
            Text('Status: ${employee['status']}'),
            Text('Rating: ${employee['rating']}/5.0'),
            Text('Orders Completed: ${employee['ordersCompleted']}'),
            const SizedBox(height: 12),
            const Text('Skills:', style: TextStyle(fontWeight: FontWeight.bold)),
            Wrap(
              spacing: 4,
              children: (employee['skills'] as List).map((skill) {
                return Chip(
                  label: Text(skill.toString()),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                );
              }).toList(),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showEditEmployeeDialog(context, employee);
            },
            child: const Text('Edit'),
          ),
        ],
      ),
    );
  }

  void _showAddEmployeeDialog(BuildContext context) {
    final nameController = TextEditingController();
    final emailController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Employee'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Full Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty && emailController.text.isNotEmpty) {
                setState(() {
                  mockEmployees.add({
                    'id': DateTime.now().millisecondsSinceEpoch.toString(),
                    'name': nameController.text,
                    'email': emailController.text,
                    'skills': ['Stitching'],
                    'experience': 0,
                    'status': 'Active',
                    'rating': 0.0,
                    'ordersCompleted': 0,
                  });
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Added ${nameController.text} successfully!')),
                );
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showEditEmployeeDialog(BuildContext context, Map<String, dynamic> employee) {
    final nameController = TextEditingController(text: employee['name']);
    final emailController = TextEditingController(text: employee['email']);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Employee'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Full Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty && emailController.text.isNotEmpty) {
                setState(() {
                  final index = mockEmployees.indexWhere((e) => e['id'] == employee['id']);
                  if (index != -1) {
                    mockEmployees[index]['name'] = nameController.text;
                    mockEmployees[index]['email'] = emailController.text;
                  }
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Updated ${nameController.text} successfully!')),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}