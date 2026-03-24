// lib/screens/edit_profile_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../utils/colors.dart';
import '../services/auth_service.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _displayNameController = TextEditingController();
  final _bioController = TextEditingController();
  final _websiteController = TextEditingController();
  final _locationController = TextEditingController();

  bool _isSpotifyConnected = true;
  bool _isLoading = false;

  // ===== FOR MOBILE: File object =====
  File? _profileImageFile;

  // ===== FOR WEB: Base64 image =====
  String? _profileImageBase64;
  Uint8List? _profileImageBytes;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    final authService = Provider.of<AuthService>(context, listen: false);
    final user = authService.currentUser;

    _displayNameController.text = user?['fullName'] ?? '';
    _bioController.text = user?['bio'] ?? '';
    _websiteController.text = user?['website'] ?? '';
    _locationController.text = user?['location'] ?? '';

    // ===== LOAD SAVED IMAGE =====
    _loadSavedImage();
  }

  Future<void> _loadSavedImage() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    final user = authService.currentUser;

    // ===== FOR WEB: Load base64 image =====
    if (kIsWeb) {
      final imageBase64 = user?['profileImageBase64'];
      if (imageBase64 != null && imageBase64.isNotEmpty) {
        try {
          final bytes = base64.decode(imageBase64);
          setState(() {
            _profileImageBytes = bytes;
            _profileImageBase64 = imageBase64;
          });
        } catch (e) {
          print('Error decoding image: $e');
        }
      }
    }
    // ===== FOR MOBILE: Load file path =====
    else {
      final imagePath = user?['profileImagePath'];
      if (imagePath != null && imagePath.isNotEmpty) {
        try {
          final file = File(imagePath);
          if (await file.exists()) {
            setState(() {
              _profileImageFile = file;
            });
          }
        } catch (e) {
          print('Error loading file: $e');
        }
      }
    }
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _bioController.dispose();
    _websiteController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final authService = Provider.of<AuthService>(context, listen: false);

    // ===== FOR WEB: Save base64, NOT file path =====
    if (kIsWeb) {
      await authService.updateProfile(
        displayName: _displayNameController.text,
        bio: _bioController.text,
        website: _websiteController.text,
        location: _locationController.text,
        profileImageBase64: _profileImageBase64,
        profileImagePath: null,
      );
    }
    // ===== FOR MOBILE: Save file path =====
    else {
      await authService.updateProfile(
        displayName: _displayNameController.text,
        bio: _bioController.text,
        website: _websiteController.text,
        location: _locationController.text,
        profileImagePath: _profileImageFile?.path,
        profileImageBase64: null,
      );
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: AppColors.spotifyGreen),
              const SizedBox(width: 8),
              const Expanded(child: Text('Your bio changed successfully!')),
            ],
          ),
          backgroundColor: AppColors.card,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          duration: const Duration(seconds: 2),
        ),
      );

      Navigator.pop(context, true);
    }
  }

  // ===== PERMISSION HANDLER (for mobile) =====
  Future<bool> _requestPermission(Permission permission) async {
    if (kIsWeb) return true;
    if (await permission.isGranted) {
      return true;
    } else {
      final result = await permission.request();
      return result.isGranted;
    }
  }

  // ===== FOR ALL DEVICES: GALLERY/FILES =====
  Future<void> _pickImageFromGallery() async {
    // For mobile Android, request permission
    if (!kIsWeb && Theme.of(context).platform == TargetPlatform.android) {
      bool hasPermission = await _requestPermission(Permission.photos);
      if (!hasPermission) {
        _showSnackBar('Storage permission denied', isError: true);
        return;
      }
    }

    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 500,
        maxHeight: 500,
        imageQuality: 85,
      );

      if (image != null) {
        await _processPickedImage(image);
        _showSnackBar('Image selected successfully!');
      }
    } catch (e) {
      print('Error selecting image: $e');
      _showSnackBar('Error selecting image: $e', isError: true);
    }
  }

  // ===== PROCESS PICKED IMAGE =====
  Future<void> _processPickedImage(XFile image) async {
    final bytes = await image.readAsBytes();

    setState(() {
      if (kIsWeb) {
        _profileImageBytes = bytes;
        _profileImageBase64 = base64.encode(bytes);
        _profileImageFile = null;
      } else {
        _profileImageFile = File(image.path);
        _profileImageBytes = null;
        _profileImageBase64 = null;
      }
    });
  }

  void _removeProfilePicture() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text(
          'Remove Profile Picture',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Are you sure you want to remove your profile picture?',
          style: TextStyle(color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _profileImageFile = null;
                _profileImageBytes = null;
                _profileImageBase64 = null;
              });
              Navigator.pop(context);
              _showSnackBar('Profile picture removed');
            },
            child: Text(
              'Remove',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : AppColors.spotifyGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showImagePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[600],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Change Profile Picture',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            // ===== GALLERY/FILES OPTION ONLY =====
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.spotifyGreen.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(kIsWeb ? Icons.folder : Icons.photo_library,
                    color: AppColors.spotifyGreen),
              ),
              title: Text(
                kIsWeb ? 'Choose from Files' : 'Choose from Gallery',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                kIsWeb ? 'Browse your computer files' : 'Select from your photos',
                style: const TextStyle(color: Colors.grey),
              ),
              onTap: () async {
                Navigator.pop(context);
                await _pickImageFromGallery();
              },
            ),

            if (_profileImageBase64 != null || _profileImageFile != null)
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.delete, color: Colors.red),
                ),
                title: const Text(
                  'Remove Current Photo',
                  style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                ),
                subtitle: const Text(
                  'Delete your profile picture',
                  style: TextStyle(color: Colors.grey),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _removeProfilePicture();
                },
              ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _handleSpotifyToggle(bool value) {
    setState(() {
      _isSpotifyConnected = value;
    });

    _showSnackBar(
      value
          ? 'Connected to Spotify'
          : 'Disconnected from Spotify',
    );
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final user = authService.currentUser;
    final rawUsername = user?['username'] ?? 'user';
    final displayUsername = rawUsername.startsWith('@') ? rawUsername : '@$rawUsername';

    // Safe check para sa display
    bool hasImage = kIsWeb
        ? _profileImageBytes != null
        : _profileImageFile != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.card,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Edit Profile',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _handleSave,
            child: _isLoading
                ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.spotifyGreen,
              ),
            )
                : Text(
              'Save',
              style: TextStyle(
                color: AppColors.spotifyGreen,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Center(
                child: Stack(
                  children: [
                    GestureDetector(
                      onTap: _showImagePicker,
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.spotifyGreen,
                            width: 3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.spotifyGreen.withValues(alpha: 0.3),
                              blurRadius: 15,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: CircleAvatar(
                          radius: 60,
                          backgroundColor: Colors.pink,
                          // ===== SAFE BACKGROUND IMAGE =====
                          backgroundImage: kIsWeb
                              ? (_profileImageBytes != null
                              ? MemoryImage(_profileImageBytes!) as ImageProvider
                              : null)
                              : (_profileImageFile != null
                              ? FileImage(_profileImageFile!) as ImageProvider
                              : null),
                          child: !hasImage
                              ? Text(
                            displayUsername.isNotEmpty && displayUsername.length > 1
                                ? displayUsername[1].toUpperCase()
                                : 'U',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 40,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                              : null,
                        ),
                      ),
                    ),

                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: _showImagePicker,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.spotifyGreen,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.background,
                              width: 3,
                            ),
                          ),
                          child: const Icon(
                            Icons.camera_alt,
                            color: Colors.black,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),
              GestureDetector(
                onTap: _showImagePicker,
                child: Text(
                  'Tap to change profile picture',
                  style: TextStyle(
                    color: AppColors.spotifyGreen,
                    fontSize: 12,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),

              const SizedBox(height: 30),

              _buildTextField(
                controller: _displayNameController,
                label: 'DISPLAY NAME',
                icon: Icons.person_outline,
                hint: 'Enter your display name',
                required: true,
              ),
              const SizedBox(height: 20),

              // FIXED: Bio is now optional (required: false)
              _buildTextField(
                controller: _bioController,
                label: 'BIO',
                icon: Icons.info_outline,
                hint: 'Tell us about yourself',
                maxLines: 3,
                required: false, // <-- CHANGED FROM true TO false
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String hint,
    int maxLines = 1,
    TextInputType? keyboardType,
    bool required = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label + (required ? ' *' : ''),
          style: TextStyle(
            color: Colors.grey[400],
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          style: const TextStyle(color: Colors.white, fontSize: 16),
          maxLines: maxLines,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.grey),
            prefixIcon: Icon(icon, color: Colors.grey),
            filled: true,
            fillColor: AppColors.card,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(color: AppColors.spotifyGreen, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          ),
          validator: (value) {
            if (required) {
              if (value == null || value.isEmpty) {
                return 'Please enter your $label';
              }
            }
            return null;
          },
        ),
      ],
    );
  }
}