import 'package:flutter_test/flutter_test.dart';
import 'package:tailoring_app/models/employee.dart';
import 'package:tailoring_app/providers/employee_provider.dart';

void main() {
  group('EmployeeProvider Tests', () {
    late EmployeeProvider employeeProvider;

    setUp(() {
      employeeProvider = EmployeeProvider();
    });

    test('Initial state is correct', () {
      expect(employeeProvider.isLoading, false);
      expect(employeeProvider.employees, isEmpty);
      expect(employeeProvider.errorMessage, null);
    });

    test('Search functionality works', () {
      final employee = Employee(
        id: '1',
        userId: 'user1',
        displayName: 'John Doe',
        email: 'john@example.com',
        skills: [EmployeeSkill.stitching],
        specializations: ['Alterations'],
        experienceYears: 5,
        certifications: [],
        availability: EmployeeAvailability.fullTime,
        preferredWorkDays: ['Monday', 'Tuesday'],
        canWorkRemotely: false,
        totalOrdersCompleted: 10,
        ordersInProgress: 2,
        averageRating: 4.5,
        completionRate: 0.9,
        strengths: [],
        areasForImprovement: [],
        baseRatePerHour: 15.0,
        performanceBonusRate: 2.0,
         consecutiveDaysWorked: 0,
        paymentTerms: 'Monthly',
        totalEarnings: 1500.0,
        recentAssignments: [],
        isActive: true,
        joinedDate: DateTime.now(),
        additionalInfo: {},
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      employeeProvider.setTestEmployees([employee]);

      employeeProvider.searchEmployees('John');
      expect(employeeProvider.employees.length, 1);

      employeeProvider.searchEmployees('nonexistent');
      expect(employeeProvider.employees, isEmpty);
    });

    test('Skill filtering works', () {
      final employee1 = Employee(
        id: '1',
        userId: 'user1',
        displayName: 'John Doe',
        email: 'john@example.com',
        skills: [EmployeeSkill.stitching],
        specializations: [],
        experienceYears: 5,
        certifications: [],
        availability: EmployeeAvailability.fullTime,
        preferredWorkDays: ['Monday'],
        canWorkRemotely: false,
        totalOrdersCompleted: 10,
        ordersInProgress: 2,
        averageRating: 4.5,
        completionRate: 0.9,
        strengths: [],
        areasForImprovement: [],
        baseRatePerHour: 15.0,
        performanceBonusRate: 2.0,
        paymentTerms: 'Monthly',
        totalEarnings: 1500.0,
        recentAssignments: [],
        isActive: true,
        joinedDate: DateTime.now(),
        additionalInfo: {},
        createdAt: DateTime.now(),
         consecutiveDaysWorked: 0,
        updatedAt: DateTime.now(),
      );

      final employee2 = Employee(
        id: '2',
        userId: 'user2',
        displayName: 'Jane Smith',
        email: 'jane@example.com',
        skills: [EmployeeSkill.cutting],
        specializations: [],
        experienceYears: 3,
        certifications: [],
        availability: EmployeeAvailability.partTime,
        preferredWorkDays: ['Tuesday'],
        canWorkRemotely: false,
        totalOrdersCompleted: 5,
        ordersInProgress: 1,
        averageRating: 4.2,
        completionRate: 0.8,
        strengths: [],
        areasForImprovement: [],
        baseRatePerHour: 12.0,
        performanceBonusRate: 1.5,
        paymentTerms: 'Monthly',
        totalEarnings: 800.0,
        recentAssignments: [],
        isActive: true,
        joinedDate: DateTime.now(),
        additionalInfo: {},
         consecutiveDaysWorked: 0,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      employeeProvider.setTestEmployees([employee1, employee2]);

      employeeProvider.filterBySkill(EmployeeSkill.stitching);
      expect(employeeProvider.employees.length, 1);
      expect(employeeProvider.employees.first.displayName, 'John Doe');

      employeeProvider.filterBySkill(null); // Clear filter
      expect(employeeProvider.employees.length, 2);
    });

    test('Active status filtering works', () {
      final activeEmployee = Employee(
        id: '1',
        userId: 'user1',
        displayName: 'Active Employee',
        email: 'active@example.com',
        skills: [EmployeeSkill.stitching],
        specializations: [],
        experienceYears: 5,
        certifications: [],
        availability: EmployeeAvailability.fullTime,
        preferredWorkDays: ['Monday'],
        canWorkRemotely: false,
        totalOrdersCompleted: 10,
        ordersInProgress: 2,
        averageRating: 4.5,
        completionRate: 0.9,
        strengths: [],
        areasForImprovement: [],
        baseRatePerHour: 15.0,
        performanceBonusRate: 2.0,
        paymentTerms: 'Monthly',
        totalEarnings: 1500.0,
        recentAssignments: [],
        isActive: true,
        joinedDate: DateTime.now(),
         consecutiveDaysWorked: 0,
        additionalInfo: {},
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final inactiveEmployee = Employee(
        id: '2',
        userId: 'user2',
        displayName: 'Inactive Employee',
        email: 'inactive@example.com',
        skills: [EmployeeSkill.cutting],
        specializations: [],
        experienceYears: 3,
        certifications: [],
        availability: EmployeeAvailability.partTime,
        preferredWorkDays: ['Tuesday'],
        canWorkRemotely: false,
        totalOrdersCompleted: 5,
        ordersInProgress: 1,
        averageRating: 4.2,
        completionRate: 0.8,
        strengths: [],
        areasForImprovement: [],
        baseRatePerHour: 12.0,
        performanceBonusRate: 1.5,
        paymentTerms: 'Monthly',
        totalEarnings: 800.0,
        recentAssignments: [],
        isActive: false,
         consecutiveDaysWorked: 0,
        joinedDate: DateTime.now(),
        additionalInfo: {},
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      employeeProvider.setTestEmployees([activeEmployee, inactiveEmployee]);

      employeeProvider.filterByActiveStatus(true);
      expect(employeeProvider.employees.length, 1);
      expect(employeeProvider.employees.first.displayName, 'Active Employee');

      employeeProvider.filterByActiveStatus(false);
      expect(employeeProvider.employees.length, 1);
      expect(employeeProvider.employees.first.displayName, 'Inactive Employee');

      employeeProvider.filterByActiveStatus(null); // Clear filter
      expect(employeeProvider.employees.length, 2);
    });

    test('Statistics calculations are correct', () {
      final employees = [
        Employee(
          id: '1',
          userId: 'user1',
          displayName: 'Employee 1',
          email: 'emp1@example.com',
          skills: [EmployeeSkill.stitching],
          specializations: [],
          experienceYears: 5,
          certifications: [],
          availability: EmployeeAvailability.fullTime,
          preferredWorkDays: ['Monday'],
          canWorkRemotely: false,
          totalOrdersCompleted: 10,
          ordersInProgress: 2,
          averageRating: 4.0,
          completionRate: 0.9,
          strengths: [],
          areasForImprovement: [],
          baseRatePerHour: 15.0,
          performanceBonusRate: 2.0,
          paymentTerms: 'Monthly',
          totalEarnings: 1500.0,
         consecutiveDaysWorked: 0,
          recentAssignments: [],
          isActive: true,
          joinedDate: DateTime.now(),
          additionalInfo: {},
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
        Employee(
          id: '2',
          userId: 'user2',
          displayName: 'Employee 2',
          email: 'emp2@example.com',
          skills: [EmployeeSkill.cutting],
          specializations: [],
          experienceYears: 3,
          certifications: [],
          availability: EmployeeAvailability.partTime,
          preferredWorkDays: ['Tuesday'],
          canWorkRemotely: false,
          totalOrdersCompleted: 5,
          ordersInProgress: 1,
          averageRating: 4.5,
          completionRate: 0.8,
          strengths: [],
          areasForImprovement: [],
          baseRatePerHour: 12.0,
          performanceBonusRate: 1.5,
          paymentTerms: 'Monthly',
          totalEarnings: 800.0,
         consecutiveDaysWorked: 0,
          recentAssignments: [],
          isActive: true,
          joinedDate: DateTime.now(),
          additionalInfo: {},
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      ];

      employeeProvider.setTestEmployees(employees);

      expect(employeeProvider.totalEmployees, 2);
      expect(employeeProvider.activeEmployeesCount, 2);
      expect(employeeProvider.averageRating, 4.25); // (4.0 + 4.5) / 2
      expect(employeeProvider.totalEarnings, 2300.0); // 1500 + 800
    });

    test('Workload balancing suggestions work', () {
      final overworkedEmployee = Employee(
        id: '1',
        userId: 'user1',
        displayName: 'Overworked Employee',
        email: 'overworked@example.com',
        skills: [EmployeeSkill.stitching],
        specializations: [],
        experienceYears: 5,
        certifications: [],
        availability: EmployeeAvailability.fullTime,
        preferredWorkDays: ['Monday'],
        canWorkRemotely: false,
        totalOrdersCompleted: 10,
        ordersInProgress: 5, // Overworked (more than 3)
        averageRating: 4.0,
        completionRate: 0.9,
        strengths: [],
        areasForImprovement: [],
        baseRatePerHour: 15.0,
        performanceBonusRate: 2.0,
        paymentTerms: 'Monthly',
        totalEarnings: 1500.0,
         consecutiveDaysWorked: 0,
        recentAssignments: [],
        isActive: true,
        joinedDate: DateTime.now(),
        additionalInfo: {},
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final idleEmployee = Employee(
        id: '2',
        userId: 'user2',
        displayName: 'Idle Employee',
        email: 'idle@example.com',
        skills: [EmployeeSkill.cutting],
        specializations: [],
        experienceYears: 3,
        certifications: [],
        availability: EmployeeAvailability.partTime,
        preferredWorkDays: ['Tuesday'],
        canWorkRemotely: false,
        totalOrdersCompleted: 5,
        ordersInProgress: 0, // Underutilized
        averageRating: 4.5,
        completionRate: 0.8,
        strengths: [],
        areasForImprovement: [],
        baseRatePerHour: 12.0,
        performanceBonusRate: 1.5,
         consecutiveDaysWorked: 0,
        paymentTerms: 'Monthly',
        totalEarnings: 800.0,
        recentAssignments: [],
        isActive: true,
        joinedDate: DateTime.now(),
        additionalInfo: {},
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      employeeProvider.setTestEmployees([overworkedEmployee, idleEmployee]);

      final suggestions = employeeProvider.getWorkloadBalancingSuggestions();

      expect(suggestions.length, 2);
      expect(suggestions[0]['type'], 'overload');
      expect(suggestions[1]['type'], 'underutilized');
    });
  });
}