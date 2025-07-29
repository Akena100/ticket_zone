import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ticket_zone/services/auth_service.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

class NewRegistrationScreen extends StatefulWidget {
  const NewRegistrationScreen({super.key});

  @override
  State<NewRegistrationScreen> createState() => _NewRegistrationScreenState();
}

class _NewRegistrationScreenState extends State<NewRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();
  bool _isLoading = false;
  bool _isOrganizer = false;
  XFile? _profileImage;
  XFile? _companyLogo;

  // Common fields
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  // Organizer fields
  final _companyNameController = TextEditingController();
  final _companyDescriptionController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _branchNameController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _accountOwnerNameController = TextEditingController();
  final _websiteController = TextEditingController();
  List<String> _selectedCategories = [];
  List<String> _selectedInterests = [];

  final List<String> _categories = [
    'Music',
    'Sports',
    'Theatre',
    'Festival',
    'Conference',
    'Exhibition',
    'Workshop',
    'Other',
  ];

  final List<String> _interests = [
    'Music',
    'Sports',
    'Theatre',
    'Art',
    'Technology',
    'Business',
    'Food',
    'Fashion',
    'Education',
    'Gaming',
    'Travel',
    'Lifestyle',
  ];

  Future<String?> _uploadImage(XFile image, String path) async {
    try {
      final ref = FirebaseStorage.instance
          .ref()
          .child(path)
          .child('${DateTime.now().millisecondsSinceEpoch}_${image.name}');

      if (Platform.isAndroid || Platform.isIOS) {
        await ref.putFile(File(image.path));
      } else {
        await ref.putData(await image.readAsBytes());
      }

      return await ref.getDownloadURL();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to upload image: $e')));
      return null;
    }
  }

  Future<void> _handleRegistration() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // Upload profile image if selected
      String? profileImageUrl;
      if (_profileImage != null) {
        profileImageUrl = await _uploadImage(_profileImage!, 'profile_images');
        if (profileImageUrl == null) return;
      }

      // Upload company logo if organizer and selected
      String? companyLogoUrl;
      if (_isOrganizer && _companyLogo != null) {
        companyLogoUrl = await _uploadImage(_companyLogo!, 'company_logos');
        if (companyLogoUrl == null) return;
      }

      // Create user account
      final userCredential = await _authService.registerWithEmailAndPassword(
        _emailController.text,
        _passwordController.text,
      );

      // Prepare user data
      final userData = {
        'id': userCredential.user!.uid,
        'fullName': _nameController.text,
        'email': _emailController.text,
        'phoneNumber': _phoneController.text,
        'profileImageUrl': profileImageUrl,
        'createdAt': FieldValue.serverTimestamp(),
        'isOrganizer': _isOrganizer,
        'interests': _selectedInterests,
      };

      // Add organizer profile if applicable
      if (_isOrganizer) {
        userData['organizerProfile'] = {
          'companyName': _companyNameController.text,
          'companyLogoUrl': companyLogoUrl,
          'companyDescription': _companyDescriptionController.text,
          'bankName': _bankNameController.text,
          'branchName': _branchNameController.text,
          'accountNumber': _accountNumberController.text,
          'accountOwnerName': _accountOwnerNameController.text,
          'website': _websiteController.text,
          'organizerCategories': _selectedCategories,
          'isVerified': false,
        };
      }

      // Save user data to Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userCredential.user!.uid)
          .set(userData);

      if (!mounted) return;
      Navigator.pop(context); // Return to login screen
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _pickImage(bool isCompanyLogo) async {
    try {
      final image = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (image != null) {
        setState(() {
          if (isCompanyLogo) {
            _companyLogo = image;
          } else {
            _profileImage = image;
          }
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to pick image: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Account'),
        backgroundColor: Colors.deepPurple,
      ),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Account type selector
                      const Text(
                        'I want to register as:',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTypeCard(
                              icon: Icons.person,
                              title: 'Event Goer',
                              isSelected: !_isOrganizer,
                              onTap: () => setState(() => _isOrganizer = false),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildTypeCard(
                              icon: Icons.business,
                              title: 'Event Organizer',
                              isSelected: _isOrganizer,
                              onTap: () => setState(() => _isOrganizer = true),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Profile Image
                      Center(
                        child: Column(
                          children: [
                            GestureDetector(
                              onTap: () => _pickImage(false),
                              child: Stack(
                                children: [
                                  CircleAvatar(
                                    radius: 50,
                                    backgroundColor: Colors.grey[200],
                                    backgroundImage:
                                        _profileImage != null
                                            ? FileImage(
                                              File(_profileImage!.path),
                                            )
                                            : null,
                                    child:
                                        _profileImage == null
                                            ? const Icon(Icons.person, size: 50)
                                            : null,
                                  ),
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: Colors.deepPurple,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 2,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.camera_alt,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Profile Picture${_isOrganizer ? ' *' : ''}',
                              style: TextStyle(
                                color: _isOrganizer ? Colors.red : Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Common Fields
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Full Name',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _emailController,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your email';
                          }
                          if (!value.contains('@')) {
                            return 'Please enter a valid email';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _phoneController,
                        decoration: const InputDecoration(
                          labelText: 'Phone Number',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your phone number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _passwordController,
                        decoration: const InputDecoration(
                          labelText: 'Password',
                          prefixIcon: Icon(Icons.lock_outline),
                        ),
                        obscureText: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter a password';
                          }
                          if (value.length < 6) {
                            return 'Password must be at least 6 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _confirmPasswordController,
                        decoration: const InputDecoration(
                          labelText: 'Confirm Password',
                          prefixIcon: Icon(Icons.lock_outline),
                        ),
                        obscureText: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please confirm your password';
                          }
                          if (value != _passwordController.text) {
                            return 'Passwords do not match';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),

                      // Interests selection for normal users
                      if (!_isOrganizer) ...[
                        const Text(
                          'Select your interests:',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children:
                              _interests.map((interest) {
                                final isSelected = _selectedInterests.contains(
                                  interest,
                                );
                                return FilterChip(
                                  label: Text(interest),
                                  selected: isSelected,
                                  onSelected: (selected) {
                                    setState(() {
                                      if (selected) {
                                        _selectedInterests.add(interest);
                                      } else {
                                        _selectedInterests.remove(interest);
                                      }
                                    });
                                  },
                                );
                              }).toList(),
                        ),
                        const SizedBox(height: 24),
                      ],

                      // Organizer Fields
                      if (_isOrganizer) ...[
                        const Divider(height: 32),
                        const Text(
                          'Organization Details',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Company Logo
                        Center(
                          child: Column(
                            children: [
                              GestureDetector(
                                onTap: () => _pickImage(true),
                                child: Container(
                                  width: 120,
                                  height: 120,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[200],
                                    borderRadius: BorderRadius.circular(12),
                                    image:
                                        _companyLogo != null
                                            ? DecorationImage(
                                              image: FileImage(
                                                File(_companyLogo!.path),
                                              ),
                                              fit: BoxFit.cover,
                                            )
                                            : null,
                                  ),
                                  child:
                                      _companyLogo == null
                                          ? const Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                Icons.add_photo_alternate,
                                                size: 40,
                                              ),
                                              Text('Company Logo'),
                                            ],
                                          )
                                          : null,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        TextFormField(
                          controller: _companyNameController,
                          decoration: const InputDecoration(
                            labelText: 'Company Name',
                            prefixIcon: Icon(Icons.business),
                          ),
                          validator:
                              _isOrganizer
                                  ? (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter company name';
                                    }
                                    return null;
                                  }
                                  : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _companyDescriptionController,
                          decoration: const InputDecoration(
                            labelText: 'Company Description',
                            prefixIcon: Icon(Icons.description),
                          ),
                          maxLines: 3,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _websiteController,
                          decoration: const InputDecoration(
                            labelText: 'Website',
                            prefixIcon: Icon(Icons.web),
                          ),
                          keyboardType: TextInputType.url,
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'Event Categories:',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children:
                              _categories.map((category) {
                                final isSelected = _selectedCategories.contains(
                                  category,
                                );
                                return FilterChip(
                                  label: Text(category),
                                  selected: isSelected,
                                  onSelected: (selected) {
                                    setState(() {
                                      if (selected) {
                                        _selectedCategories.add(category);
                                      } else {
                                        _selectedCategories.remove(category);
                                      }
                                    });
                                  },
                                );
                              }).toList(),
                        ),
                        const SizedBox(height: 24),
                        const Divider(height: 32),
                        const Text(
                          'Bank Details',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _bankNameController,
                          decoration: const InputDecoration(
                            labelText: 'Bank Name',
                            prefixIcon: Icon(Icons.account_balance),
                          ),
                          validator:
                              _isOrganizer
                                  ? (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter bank name';
                                    }
                                    return null;
                                  }
                                  : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _branchNameController,
                          decoration: const InputDecoration(
                            labelText: 'Branch Name',
                            prefixIcon: Icon(Icons.account_balance),
                          ),
                          validator:
                              _isOrganizer
                                  ? (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter branch name';
                                    }
                                    return null;
                                  }
                                  : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _accountNumberController,
                          decoration: const InputDecoration(
                            labelText: 'Account Number',
                            prefixIcon: Icon(Icons.account_balance_wallet),
                          ),
                          keyboardType: TextInputType.number,
                          validator:
                              _isOrganizer
                                  ? (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter account number';
                                    }
                                    return null;
                                  }
                                  : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _accountOwnerNameController,
                          decoration: const InputDecoration(
                            labelText: 'Account Owner Name',
                            prefixIcon: Icon(Icons.person),
                          ),
                          validator:
                              _isOrganizer
                                  ? (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter account owner name';
                                    }
                                    return null;
                                  }
                                  : null,
                        ),
                      ],

                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _handleRegistration,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Text(
                            'Create Account',
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
    );
  }

  Widget _buildTypeCard({
    required IconData icon,
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: isSelected ? 4 : 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isSelected ? Colors.deepPurple : Colors.transparent,
            width: 2,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(
                icon,
                size: 40,
                color: isSelected ? Colors.deepPurple : Colors.grey,
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.deepPurple : Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _companyNameController.dispose();
    _companyDescriptionController.dispose();
    _bankNameController.dispose();
    _branchNameController.dispose();
    _accountNumberController.dispose();
    _accountOwnerNameController.dispose();
    _websiteController.dispose();
    super.dispose();
  }
}
