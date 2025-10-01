import 'package:flutter/material.dart';
import '../../../../services/firebase_service.dart';
import '../../../../widgets/custom_form_field.dart';

class AddStudentsPage extends StatefulWidget {
  @override
  _AddStudentsPageState createState() => _AddStudentsPageState();
}

class _AddStudentsPageState extends State<AddStudentsPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController rollController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController departmentController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  String selectedYear = '1st Year';
  bool isLoading = false;
  bool obscurePassword = true;
  bool obscureConfirmPassword = true;

  final List<String> yearOptions = [
    '1st Year',
    '2nd Year',
    '3rd Year',
    '4th Year',
    '5th Year',
  ];

  @override
  void dispose() {
    nameController.dispose();
    rollController.dispose();
    emailController.dispose();
    phoneController.dispose();
    departmentController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> addStudent() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isLoading = true;
    });

    try {
      await FirebaseService.addStudent(
        name: nameController.text.trim(),
        rollNumber: rollController.text.trim(),
        email: emailController.text.trim(),
        phone: phoneController.text.trim(),
        department: departmentController.text.trim(),
        year: selectedYear,
        password: passwordController.text.trim(),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Student Added Successfully!"),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        
        // Clear form
        nameController.clear();
        rollController.clear();
        emailController.clear();
        phoneController.clear();
        departmentController.clear();
        passwordController.clear();
        confirmPasswordController.clear();
        setState(() {
          selectedYear = '1st Year';
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error: ${e.toString()}"),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDarkMode ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          "Add Student",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: isDarkMode ? Colors.grey[800] : Colors.indigo,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          decoration: BoxDecoration(
            color: isDarkMode ? Colors.grey[800] : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Student Information',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.grey[800],
                  ),
                ),
                const SizedBox(height: 24),
                
                // Name Field
                CustomFormField(
                  label: 'Full Name',
                  hint: 'Enter student full name',
                  controller: nameController,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter student name';
                    }
                    if (value.trim().length < 2) {
                      return 'Name must be at least 2 characters';
                    }
                    return null;
                  },
                  prefixIcon: Icon(
                    Icons.person,
                    color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                  ),
                  isRequired: true,
                ),
                const SizedBox(height: 20),
                
                // Roll Number Field
                CustomFormField(
                  label: 'Roll Number',
                  hint: 'Enter student roll number',
                  controller: rollController,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter roll number';
                    }
                    return null;
                  },
                  prefixIcon: Icon(
                    Icons.badge,
                    color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                  ),
                  isRequired: true,
                ),
                const SizedBox(height: 20),
                
                // Email Field
                CustomFormField(
                  label: 'Email Address',
                  hint: 'Enter student email address',
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter email address';
                    }
                    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value.trim())) {
                      return 'Please enter a valid email address';
                    }
                    return null;
                  },
                  prefixIcon: Icon(
                    Icons.email,
                    color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                  ),
                  isRequired: true,
                ),
                const SizedBox(height: 20),
                
                // Phone Field
                CustomFormField(
                  label: 'Phone Number',
                  hint: 'Enter student phone number',
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter phone number';
                    }
                    if (value.trim().length < 10) {
                      return 'Phone number must be at least 10 digits';
                    }
                    return null;
                  },
                  prefixIcon: Icon(
                    Icons.phone,
                    color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                  ),
                  isRequired: true,
                ),
                const SizedBox(height: 20),
                
                // Department Field
                CustomFormField(
                  label: 'Department',
                  hint: 'Enter student department',
                  controller: departmentController,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter department';
                    }
                    return null;
                  },
                  prefixIcon: Icon(
                    Icons.school,
                    color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                  ),
                  isRequired: true,
                ),
                const SizedBox(height: 20),
                
                // Year Dropdown
                CustomDropdownField(
                  label: 'Academic Year',
                  value: selectedYear,
                  items: yearOptions.map((year) {
                    return DropdownMenuItem(
                      value: year,
                      child: Text(year),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedYear = value!;
                    });
                  },
                  isRequired: true,
                ),
                const SizedBox(height: 20),
                
                // Password Field
                CustomFormField(
                  label: 'Password',
                  hint: 'Enter student password',
                  controller: passwordController,
                  obscureText: obscurePassword,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter password';
                    }
                    if (value.trim().length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                  prefixIcon: Icon(
                    Icons.lock,
                    color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscurePassword ? Icons.visibility : Icons.visibility_off,
                      color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                    ),
                    onPressed: () {
                      setState(() {
                        obscurePassword = !obscurePassword;
                      });
                    },
                  ),
                  isRequired: true,
                ),
                const SizedBox(height: 20),
                
                // Confirm Password Field
                CustomFormField(
                  label: 'Confirm Password',
                  hint: 'Confirm student password',
                  controller: confirmPasswordController,
                  obscureText: obscureConfirmPassword,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please confirm password';
                    }
                    if (value.trim() != passwordController.text.trim()) {
                      return 'Passwords do not match';
                    }
                    return null;
                  },
                  prefixIcon: Icon(
                    Icons.lock_outline,
                    color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscureConfirmPassword ? Icons.visibility : Icons.visibility_off,
                      color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                    ),
                    onPressed: () {
                      setState(() {
                        obscureConfirmPassword = !obscureConfirmPassword;
                      });
                    },
                  ),
                  isRequired: true,
                ),
                const SizedBox(height: 32),
                
                // Submit Button
                Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        text: 'Add Student',
                        icon: Icons.person_add,
                        onPressed: addStudent,
                        isLoading: isLoading,
                        backgroundColor: Colors.indigo,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: CustomButton(
                        text: 'Clear Form',
                        icon: Icons.clear,
                        onPressed: isLoading ? null : () {
                          nameController.clear();
                          rollController.clear();
                          emailController.clear();
                          phoneController.clear();
                          departmentController.clear();
                          passwordController.clear();
                          confirmPasswordController.clear();
                          setState(() {
                            selectedYear = '1st Year';
                          });
                        },
                        backgroundColor: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
