// User Role and Permission System for Scalable Tailoring Services



/// Main user roles in the tailoring business
enum UserRole {
  // Management Roles
  businessOwner,        // Full access to everything
  generalManager,       // High-level business operations
  operationsManager,    // Day-to-day operations management

  // Sales & Customer Service
  salesManager,         // Sales operations and customer relations
  salesRepresentative,  // Individual sales and customer service
  customerServiceRepresentative, // Customer support and service

  // Production & Quality
  productionSupervisor, // Production floor management
  qualityInspector,     // Quality control and inspection
  tailor,              // Production staff (seamstresses, tailors)

  // Administrative & Support
  officeManager,       // Administrative operations
  accountant,          // Financial management
  inventoryManager,    // Inventory and supply management

  // External Users
  customer,            // External customers
}

/// Granular permissions for role-based access control
enum Permission {
  // User management
  createUser,
  readUser,
  updateUser,
  deleteUser,

  // Employee management
  createEmployee,
  readEmployee,
  updateEmployee,
  deleteEmployee,

  // Customer management
  createCustomer,
  readCustomer,
  updateCustomer,
  deleteCustomer,

  // Order management
  createOrder,
  readOrder,
  updateOrder,
  deleteOrder,
  assignOrder,
  reassignOrder,

  // Product management
  createProduct,
  readProduct,
  updateProduct,
  deleteProduct,

  // Inventory management
  createInventory,
  readInventory,
  updateInventory,
  deleteInventory,

  // Financial management
  createTransaction,
  readTransaction,
  updateTransaction,
  deleteTransaction,
  viewFinancialReports,
  managePricing,

  // Work assignment
  createWorkAssignment,
  readWorkAssignment,
  updateWorkAssignment,
  deleteWorkAssignment,

  // Analytics and reports
  viewAnalytics,
  viewReports,
  exportData,

  // System administration
  systemSettings,
  businessConfig,
  securitySettings,
  manageRoles,
}

/// Role-based permission mapping
class RolePermissions {
  static final Map<UserRole, Set<Permission>> permissions = {
    UserRole.businessOwner: {
      // All permissions for business owner
      Permission.createUser,
      Permission.readUser,
      Permission.updateUser,
      Permission.deleteUser,
      Permission.createEmployee,
      Permission.readEmployee,
      Permission.updateEmployee,
      Permission.deleteEmployee,
      Permission.createCustomer,
      Permission.readCustomer,
      Permission.updateCustomer,
      Permission.deleteCustomer,
      Permission.createOrder,
      Permission.readOrder,
      Permission.updateOrder,
      Permission.deleteOrder,
      Permission.assignOrder,
      Permission.reassignOrder,
      Permission.createProduct,
      Permission.readProduct,
      Permission.updateProduct,
      Permission.deleteProduct,
      Permission.createInventory,
      Permission.readInventory,
      Permission.updateInventory,
      Permission.deleteInventory,
      Permission.createTransaction,
      Permission.readTransaction,
      Permission.updateTransaction,
      Permission.deleteTransaction,
      Permission.viewFinancialReports,
      Permission.managePricing,
      Permission.createWorkAssignment,
      Permission.readWorkAssignment,
      Permission.updateWorkAssignment,
      Permission.deleteWorkAssignment,
      Permission.viewAnalytics,
      Permission.viewReports,
      Permission.exportData,
      Permission.systemSettings,
      Permission.businessConfig,
      Permission.securitySettings,
      Permission.manageRoles,
    },

    UserRole.generalManager: {
      // Most permissions except system-level configuration
      Permission.readUser,
      Permission.updateUser,
      Permission.createEmployee,
      Permission.readEmployee,
      Permission.updateEmployee,
      Permission.deleteEmployee,
      Permission.createCustomer,
      Permission.readCustomer,
      Permission.updateCustomer,
      Permission.deleteCustomer,
      Permission.createOrder,
      Permission.readOrder,
      Permission.updateOrder,
      Permission.assignOrder,
      Permission.reassignOrder,
      Permission.readProduct,
      Permission.updateProduct,
      Permission.readInventory,
      Permission.updateInventory,
      Permission.readTransaction,
      Permission.viewFinancialReports,
      Permission.createWorkAssignment,
      Permission.readWorkAssignment,
      Permission.updateWorkAssignment,
      Permission.viewAnalytics,
      Permission.viewReports,
      Permission.exportData,
    },

    UserRole.operationsManager: {
      // Operations-focused permissions
      Permission.readUser,
      Permission.readEmployee,
      Permission.updateEmployee,
      Permission.createCustomer,
      Permission.readCustomer,
      Permission.updateCustomer,
      Permission.createOrder,
      Permission.readOrder,
      Permission.updateOrder,
      Permission.assignOrder,
      Permission.reassignOrder,
      Permission.readProduct,
      Permission.readInventory,
      Permission.updateInventory,
      Permission.createWorkAssignment,
      Permission.readWorkAssignment,
      Permission.updateWorkAssignment,
      Permission.viewAnalytics,
      Permission.viewReports,
    },

    UserRole.salesManager: {
      // Sales and customer management focused
      Permission.createCustomer,
      Permission.readCustomer,
      Permission.updateCustomer,
      Permission.deleteCustomer,
      Permission.createOrder,
      Permission.readOrder,
      Permission.updateOrder,
      Permission.assignOrder,
      Permission.readProduct,
      Permission.readTransaction,
      Permission.viewFinancialReports,
      Permission.viewAnalytics,
      Permission.viewReports,
      Permission.managePricing,
    },

    UserRole.salesRepresentative: {
      // Limited to own customers and orders
      Permission.createCustomer,
      Permission.readCustomer,
      Permission.updateCustomer,
      Permission.createOrder,
      Permission.readOrder,
      Permission.updateOrder,
      Permission.readProduct,
      Permission.readTransaction,
    },

    UserRole.customerServiceRepresentative: {
      // Customer service focused
      Permission.readCustomer,
      Permission.updateCustomer,
      Permission.readOrder,
      Permission.updateOrder,
      Permission.readProduct,
      Permission.viewReports,
    },

    UserRole.productionSupervisor: {
      // Production management
      Permission.readEmployee,
      Permission.readOrder,
      Permission.updateOrder,
      Permission.assignOrder,
      Permission.reassignOrder,
      Permission.readProduct,
      Permission.readInventory,
      Permission.createWorkAssignment,
      Permission.readWorkAssignment,
      Permission.updateWorkAssignment,
      Permission.viewAnalytics,
      Permission.viewReports,
    },

    UserRole.qualityInspector: {
      // Quality control focused
      Permission.readOrder,
      Permission.updateOrder,
      Permission.readProduct,
      Permission.readWorkAssignment,
      Permission.updateWorkAssignment,
      Permission.viewReports,
    },

    UserRole.tailor: {
      // Production staff - minimal permissions
      Permission.readOrder,
      Permission.updateOrder,
      Permission.readWorkAssignment,
      Permission.updateWorkAssignment,
      Permission.readProduct,
    },

    UserRole.officeManager: {
      // Administrative permissions
      Permission.readUser,
      Permission.readCustomer,
      Permission.readOrder,
      Permission.updateOrder,
      Permission.readProduct,
      Permission.readInventory,
      Permission.readTransaction,
      Permission.viewReports,
    },

    UserRole.accountant: {
      // Financial management
      Permission.readTransaction,
      Permission.updateTransaction,
      Permission.viewFinancialReports,
      Permission.viewReports,
      Permission.exportData,
    },

    UserRole.inventoryManager: {
      // Inventory management
      Permission.readInventory,
      Permission.updateInventory,
      Permission.deleteInventory,
      Permission.readProduct,
      Permission.updateProduct,
      Permission.viewReports,
      Permission.exportData,
    },

    UserRole.customer: {
      // External customer - very limited
      Permission.createOrder,
      Permission.readOrder,
      Permission.updateOrder,
      Permission.readProduct,
    },
  };

  /// Check if a role has a specific permission
  static bool hasPermission(UserRole role, Permission permission) {
    final rolePermissions = permissions[role];
    return rolePermissions?.contains(permission) ?? false;
  }

  /// Check if a role has any of the specified permissions
  static bool hasAnyPermission(UserRole role, List<Permission> permissions) {
    final rolePermissions = RolePermissions.permissions[role];
    return rolePermissions?.any((p) => permissions.contains(p)) ?? false;
  }

  /// Get all permissions for a role
  static Set<Permission> getPermissionsForRole(UserRole role) {
    return permissions[role] ?? {};
  }

  /// Check role hierarchy (higher number = more permissions)
  static int getRoleHierarchy(UserRole role) {
    switch (role) {
      case UserRole.businessOwner:
        return 10;
      case UserRole.generalManager:
        return 9;
      case UserRole.operationsManager:
        return 8;
      case UserRole.salesManager:
        return 7;
      case UserRole.productionSupervisor:
        return 6;
      case UserRole.accountant:
      case UserRole.inventoryManager:
      case UserRole.officeManager:
        return 5;
      case UserRole.salesRepresentative:
      case UserRole.customerServiceRepresentative:
        return 4;
      case UserRole.qualityInspector:
        return 3;
      case UserRole.tailor:
        return 2;
      case UserRole.customer:
        return 1;
      default:
        return 0;
    }
  }

  /// Check if one role can access resources of another role
  static bool canAccessRole(UserRole accessorRole, UserRole targetRole) {
    return getRoleHierarchy(accessorRole) >= getRoleHierarchy(targetRole);
  }
}

/// User role extension methods
extension UserRoleExtension on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.businessOwner:
        return 'Business Owner';
      case UserRole.generalManager:
        return 'General Manager';
      case UserRole.operationsManager:
        return 'Operations Manager';
      case UserRole.salesManager:
        return 'Sales Manager';
      case UserRole.salesRepresentative:
        return 'Sales Representative';
      case UserRole.customerServiceRepresentative:
        return 'Customer Service Representative';
      case UserRole.productionSupervisor:
        return 'Production Supervisor';
      case UserRole.qualityInspector:
        return 'Quality Inspector';
      case UserRole.tailor:
        return 'Tailor/Seamstress';
      case UserRole.officeManager:
        return 'Office Manager';
      case UserRole.accountant:
        return 'Accountant';
      case UserRole.inventoryManager:
        return 'Inventory Manager';
      case UserRole.customer:
        return 'Customer';
    }
  }

  String get description {
    switch (this) {
      case UserRole.businessOwner:
        return 'Complete business oversight and strategic decision-making';
      case UserRole.generalManager:
        return 'High-level business operations and team management';
      case UserRole.operationsManager:
        return 'Day-to-day operations and production management';
      case UserRole.salesManager:
        return 'Sales team leadership and customer relations';
      case UserRole.salesRepresentative:
        return 'Individual sales and customer service';
      case UserRole.customerServiceRepresentative:
        return 'Customer support and service management';
      case UserRole.productionSupervisor:
        return 'Production floor management and quality control';
      case UserRole.qualityInspector:
        return 'Quality control and inspection';
      case UserRole.tailor:
        return 'Garment construction and production work';
      case UserRole.officeManager:
        return 'Administrative operations and coordination';
      case UserRole.accountant:
        return 'Financial management and reporting';
      case UserRole.inventoryManager:
        return 'Inventory and supply chain management';
      case UserRole.customer:
        return 'External customer with order management access';
    }
  }

  bool hasPermission(Permission permission) {
    return RolePermissions.hasPermission(this, permission);
  }

  bool hasAnyPermission(List<Permission> permissions) {
    return RolePermissions.hasAnyPermission(this, permissions);
  }

  Set<Permission> get allPermissions {
    return RolePermissions.getPermissionsForRole(this);
  }

  int get hierarchyLevel {
    return RolePermissions.getRoleHierarchy(this);
  }

  bool canAccessRole(UserRole targetRole) {
    return RolePermissions.canAccessRole(this, targetRole);
  }
}