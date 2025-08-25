import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/employee.dart';
import '../../services/auth_service.dart' as auth;
import '../../providers/employee_provider.dart';
import '../../widgets/role_based_guard.dart';

class EmployeeEditScreen extends StatefulWidget {
  final Employee employee;

  const EmployeeEditScreen({required this.employee, super.key});

  @override
  State<EmployeeEditScreen> createState() => _EmployeeEditScreenState();
}

class _EmployeeEditScreenState extends State<EmployeeEditScreen> {
  late final TextEditingController _displayNameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _experienceController;
  late final TextEditingController _baseRateController;
  late final TextEditingController _bonusRateController;
  late final TextEditingController _locationController;

  late List<EmployeeSkill> _selectedSkills;
  late List<String> _specializations;
  late List<String> _certifications;
  late List<String> _workDays;
  late EmployeeAvailability _availability;
  late bool _canWorkRemotely;
  late bool _isActive;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    _displayNameController = TextEditingController(text: widget.employee.displayName);
    _emailController = TextEditingController(text: widget.employee.email);
    _phoneController = TextEditingController(text: widget.employee.phoneNumber ?? '');
    _experienceController = TextEditingController(text: widget.employee.experienceYears.toString());
    _baseRateController = TextEditingController(text: widget.employee.baseRatePerHour.toString());
    _bonusRateController = TextEditingController(text: widget.employee.performanceBonusRate.toString());
    _locationController = TextEditingController(text: widget.employee.location ?? '');

    _selectedSkills = List.from(widget.employee.skills);
    _specializations = List.from(widget.employee.specializations);
    _certifications = List.from(widget.employee.certifications);
    _workDays = List.from(widget.employee.preferredWorkDays);
    _availability = widget.employee.availability;
    _canWorkRemotely = widget.employee.canWorkRemotely;
    _isActive = widget.employee.isActive;
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _experienceController.dispose();
    _baseRateController.dispose();
    _bonusRateController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RoleBasedRouteGuard(
      requiredRole: auth.UserRole.shopOwner,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Edit Employee'),
          actions: [
            TextButton(
              onPressed: _isLoading ? null : _saveEmployee,
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Basic Information
              _buildSectionTitle('Basic Information'),
              _buildBasicInfoSection(),

              const SizedBox(height: 24),

              // Skills & Expertise
              _buildSectionTitle('Skills & Expertise'),
              _buildSkillsSection(),

              const SizedBox(height: 24),

              // Work Schedule
              _buildSectionTitle('Work Schedule'),
              _buildScheduleSection(),

              const SizedBox(height: 24),

              // Compensation
              _buildSectionTitle('Compensation'),
              _buildCompensationSection(),

              const SizedBox(height: 24),

              // Status
              _buildSectionTitle('Status'),
              _buildStatusSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildBasicInfoSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextFormField(
              controller: _displayNameController,
              decoration: const InputDecoration(
                labelText: 'Full Name *',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email *',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(
                labelText: 'Location',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _experienceController,
              decoration: const InputDecoration(
                labelText: 'Years of Experience *',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkillsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Skills Selection
            Text(
              'Skills *',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: EmployeeSkill.values.map((skill) {
                final isSelected = _selectedSkills.contains(skill);
                return FilterChip(
                  label: Text(skill.name),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedSkills.add(skill);
                      } else {
                        _selectedSkills.remove(skill);
                      }
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 20),

            // Specializations
            Text(
              'Specializations',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ..._specializations.map((spec) => Chip(
                  label: Text(spec),
                  onDeleted: () {
                    setState(() {
                      _specializations.remove(spec);
                    });
                  },
                )),
                ActionChip(
                  label: const Text('+ Add Specialization'),
                  onPressed: _addSpecialization,
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Certifications
            Text(
              'Certifications',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ..._certifications.map((cert) => Chip(
                  label: Text(cert),
                  onDeleted: () {
                    setState(() {
                      _certifications.remove(cert);
                    });
                  },
                )),
                ActionChip(
                  label: const Text('+ Add Certification'),
                  onPressed: _addCertification,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Availability
            Text(
              'Availability *',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<EmployeeAvailability>(
              initialValue: _availability,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
              items: EmployeeAvailability.values.map((availability) {
                return DropdownMenuItem(
                  value: availability,
                  child: Text(availability.name),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _availability = value;
                  });
                }
              },
            ),

            const SizedBox(height: 20),

            // Work Days
            Text(
              'Preferred Work Days *',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday']
                  .map((day) {
                final isSelected = _workDays.contains(day);
                return FilterChip(
                  label: Text(day.substring(0, 3)),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _workDays.add(day);
                      } else {
                        _workDays.remove(day);
                      }
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 16),

            // Remote Work
            SwitchListTile(
              title: const Text('Can Work Remotely'),
              value: _canWorkRemotely,
              onChanged: (value) {
                setState(() {
                  _canWorkRemotely = value;
                });
              },
              tileColor: Colors.grey[50],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompensationSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextFormField(
              controller: _baseRateController,
              decoration: const InputDecoration(
                labelText: 'Base Rate per Hour (USD)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _bonusRateController,
              decoration: const InputDecoration(
                labelText: 'Performance Bonus Rate (USD)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SwitchListTile(
          title: const Text('Active Employee'),
          subtitle: const Text('Employee can receive work assignments'),
          value: _isActive,
          onChanged: (value) {
            setState(() {
              _isActive = value;
            });
          },
          tileColor: Colors.grey[50],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }

  void _addSpecialization() {
    showDialog(
      context: context,
      builder: (context) {
        final controller = TextEditingController();
        return AlertDialog(
          title: const Text('Add Specialization'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              hintText: 'e.g., Saree Draping, Alterations',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.isNotEmpty) {
                  setState(() {
                    _specializations.add(controller.text);
                  });
                  Navigator.pop(context);
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _addCertification() {
    showDialog(
      context: context,
      builder: (context) {
        final controller = TextEditingController();
        return AlertDialog(
          title: const Text('Add Certification'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              hintText: 'e.g., Advanced Tailoring Certificate',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.isNotEmpty) {
                  setState(() {
                    _certifications.add(controller.text);
                  });
                  Navigator.pop(context);
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _saveEmployee() async {
    if (_displayNameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _experienceController.text.isEmpty ||
        _selectedSkills.isEmpty ||
        _workDays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final employeeProvider = Provider.of<EmployeeProvider>(context, listen: false);

      final updates = {
        'displayName': _displayNameController.text,
        'email': _emailController.text,
        'phoneNumber': _phoneController.text.isNotEmpty ? _phoneController.text : null,
        'location': _locationController.text.isNotEmpty ? _locationController.text : null,
        'experienceYears': int.tryParse(_experienceController.text) ?? 0,
        'skills': _selectedSkills.map((skill) => skill.index).toList(),
        'specializations': _specializations,
        'certifications': _certifications,
        'availability': _availability.index,
        'preferredWorkDays': _workDays,
        'canWorkRemotely': _canWorkRemotely,
        'baseRatePerHour': double.tryParse(_baseRateController.text) ?? 0.0,
        'performanceBonusRate': double.tryParse(_bonusRateController.text) ?? 0.0,
        'isActive': _isActive,
      };

      final success = await employeeProvider.updateEmployee(widget.employee.id, updates);

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Employee updated successfully')),
        );
        Navigator.pop(context);
      } else {
        throw Exception('Failed to update employee');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}