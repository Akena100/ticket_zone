import 'package:flutter/material.dart';
import 'package:ticket_zone/services/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

class OrganizerProfileScreen extends StatefulWidget {
  const OrganizerProfileScreen({super.key});

  @override
  State<OrganizerProfileScreen> createState() => _OrganizerProfileScreenState();
}

class _OrganizerProfileScreenState extends State<OrganizerProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  XFile? _profileImage;
  XFile? _companyLogo;
  final _authService = AuthService();

  // Controllers
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _companyNameController = TextEditingController();
  final _companyDescriptionController = TextEditingController();
  final _websiteController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _branchNameController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _accountOwnerNameController = TextEditingController();
  List<String> _selectedCategories = [];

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

  @override
  void initState() {
    super.initState();
    _loadOrganizerData();
  }

  Widget _buildVerificationStatusBanner({
    required bool isVerified,
    required bool isPending,
  }) {
    final color =
        isVerified
            ? Colors.green
            : isPending
            ? Colors.orange
            : Colors.grey;
    final text =
        isVerified
            ? 'Verified Organizer'
            : isPending
            ? 'Verification Pending'
            : 'Not Verified';
    final icon =
        isVerified
            ? Icons.verified
            : isPending
            ? Icons.pending
            : Icons.info_outline;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
          if (!isVerified && !isPending) ...[
            const Spacer(),
            TextButton(
              onPressed: _requestVerification,
              child: const Text('Request Verification'),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _requestVerification() async {
    try {
      final user = _authService.currentUser;
      if (user == null) throw Exception('Not signed in');

      // Create a verification request document
      await FirebaseFirestore.instance.collection('verificationRequests').add({
        'organizerId': user.uid,
        'status': 'pending',
        'submittedAt': FieldValue.serverTimestamp(),
        'companyName': _companyNameController.text,
        'bankName': _bankNameController.text,
        'accountOwnerName': _accountOwnerNameController.text,
      });

      // Update user's document to mark verification as pending
      await FirebaseFirestore.instance.collection('users').doc(user.uid).update(
        {'organizerProfile.verificationStatus': 'pending'},
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Verification request submitted successfully! ' +
                'We will review your request within 2-3 business days.',
          ),
        ),
      );

      // Reload the profile data
      await _loadOrganizerData();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error submitting verification request: $e')),
      );
    }
  }

  Future<void> _loadOrganizerData() async {
    setState(() => _isLoading = true);
    try {
      final user = await _authService.getCurrentUser();
      if (user == null) throw Exception('User not found');

      final doc =
          await FirebaseFirestore.instance
              .collection('users')
              .doc(user.id)
              .get();

      if (!doc.exists) throw Exception('User data not found');

      final data = doc.data()!;
      final organizerProfile =
          data['organizerProfile'] as Map<String, dynamic>?;

      if (organizerProfile != null) {
        _nameController.text = data['fullName'] ?? '';
        _phoneController.text = data['phoneNumber'] ?? '';
        _companyNameController.text = organizerProfile['companyName'] ?? '';
        _companyDescriptionController.text =
            organizerProfile['companyDescription'] ?? '';
        _websiteController.text = organizerProfile['website'] ?? '';
        _bankNameController.text = organizerProfile['bankName'] ?? '';
        _branchNameController.text = organizerProfile['branchName'] ?? '';
        _accountNumberController.text = organizerProfile['accountNumber'] ?? '';
        _accountOwnerNameController.text =
            organizerProfile['accountOwnerName'] ?? '';
        _selectedCategories = List<String>.from(
          organizerProfile['organizerCategories'] ?? [],
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error loading profile: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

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

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final user = await _authService.getCurrentUser();
      if (user == null) throw Exception('User not found');

      // Upload images if selected
      String? profileImageUrl;
      if (_profileImage != null) {
        profileImageUrl = await _uploadImage(_profileImage!, 'profile_images');
      }

      String? companyLogoUrl;
      if (_companyLogo != null) {
        companyLogoUrl = await _uploadImage(_companyLogo!, 'company_logos');
      }

      // Prepare update data
      final updateData = {
        'fullName': _nameController.text,
        'phoneNumber': _phoneController.text,
        if (profileImageUrl != null) 'profileImageUrl': profileImageUrl,
        'organizerProfile': {
          'companyName': _companyNameController.text,
          if (companyLogoUrl != null) 'companyLogoUrl': companyLogoUrl,
          'companyDescription': _companyDescriptionController.text,
          'website': _websiteController.text,
          'bankName': _bankNameController.text,
          'branchName': _branchNameController.text,
          'accountNumber': _accountNumberController.text,
          'accountOwnerName': _accountOwnerNameController.text,
          'organizerCategories': _selectedCategories,
        },
      };

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.id)
          .update(updateData);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error updating profile: $e')));
    } finally {
      setState(() => _isLoading = false);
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
        title: const Text('Organizer Profile'),
        backgroundColor: Colors.deepPurple,
      ),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Add verification status banner
                    StreamBuilder<DocumentSnapshot>(
                      stream:
                          FirebaseFirestore.instance
                              .collection('users')
                              .doc(_authService.currentUser?.uid)
                              .snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const SizedBox();
                        }

                        final data =
                            snapshot.data!.data() as Map<String, dynamic>?;
                        final organizerProfile =
                            data?['organizerProfile'] as Map<String, dynamic>?;
                        final verificationStatus =
                            organizerProfile?['verificationStatus'] as String?;

                        return _buildVerificationStatusBanner(
                          isVerified: verificationStatus == 'verified',
                          isPending: verificationStatus == 'pending',
                        );
                      },
                    ),
                    const SizedBox(height: 16),

                    Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Profile Images Section
                          Row(
                            children: [
                              Expanded(
                                child: _buildImagePicker(
                                  title: 'Profile Picture',
                                  image: _profileImage,
                                  isCompanyLogo: false,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildImagePicker(
                                  title: 'Company Logo',
                                  image: _companyLogo,
                                  isCompanyLogo: true,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // Personal Information
                          const Text(
                            'Personal Information',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                              labelText: 'Full Name',
                              prefixIcon: Icon(Icons.person),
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
                            controller: _phoneController,
                            decoration: const InputDecoration(
                              labelText: 'Phone Number',
                              prefixIcon: Icon(Icons.phone),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your phone number';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 24),
                          const Divider(),
                          const SizedBox(height: 24),

                          // Company Information
                          const Text(
                            'Company Information',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _companyNameController,
                            decoration: const InputDecoration(
                              labelText: 'Company Name',
                              prefixIcon: Icon(Icons.business),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter company name';
                              }
                              return null;
                            },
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
                            'Event Categories',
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
                                  final isSelected = _selectedCategories
                                      .contains(category);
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
                          const Divider(),
                          const SizedBox(height: 24),

                          // Bank Information
                          const Text(
                            'Bank Information',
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
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter bank name';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _branchNameController,
                            decoration: const InputDecoration(
                              labelText: 'Branch Name',
                              prefixIcon: Icon(Icons.account_balance),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter branch name';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _accountNumberController,
                            decoration: const InputDecoration(
                              labelText: 'Account Number',
                              prefixIcon: Icon(Icons.account_balance_wallet),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter account number';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _accountOwnerNameController,
                            decoration: const InputDecoration(
                              labelText: 'Account Owner Name',
                              prefixIcon: Icon(Icons.person),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter account owner name';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 32),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _updateProfile,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.deepPurple,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                              ),
                              child: const Text(
                                'Update Profile',
                                style: TextStyle(fontSize: 16),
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
  }

  Widget _buildImagePicker({
    required String title,
    required XFile? image,
    required bool isCompanyLogo,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Stack(
          alignment: Alignment.center,
          children: [
            GestureDetector(
              onTap: () => _pickImage(isCompanyLogo),
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[400]!, width: 1),
                  image:
                      image != null
                          ? DecorationImage(
                            image: FileImage(File(image.path)),
                            fit: BoxFit.cover,
                          )
                          : null,
                ),
                child:
                    image == null
                        ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              isCompanyLogo ? Icons.business : Icons.person,
                              size: 36,
                              color: Colors.grey[600],
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Add Image',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        )
                        : null,
              ),
            ),
            if (image != null)
              Positioned(
                right: 0,
                top: 0,
                child: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    setState(() {
                      if (isCompanyLogo) {
                        _companyLogo = null;
                      } else {
                        _profileImage = null;
                      }
                    });
                  },
                ),
              ),
          ],
        ),
      ],
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _companyNameController.dispose();
    _companyDescriptionController.dispose();
    _websiteController.dispose();
    _bankNameController.dispose();
    _branchNameController.dispose();
    _accountNumberController.dispose();
    _accountOwnerNameController.dispose();
    super.dispose();
  }
}
