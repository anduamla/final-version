import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_app/l10n/app_localizations.dart';
import '../services/api_service.dart';

import '../utils/app_colors.dart';
import 'pending_approval_page.dart';

class RegisterPage extends StatefulWidget {
  final String role; // 'farmer', 'trader', 'consumer', 'transporter'

  const RegisterPage({super.key, required this.role});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  // Common Controllers
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _regionController = TextEditingController();
  final _zoneController = TextEditingController();

  // Specific Controllers
  final _carPlateController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;

  Uint8List? _digitalIdBytes;
  Uint8List? _licenseBytes;

  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _regionController.dispose();
    _zoneController.dispose();
    _carPlateController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(bool isLicense) async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() {
        if (isLicense) {
          _licenseBytes = bytes;
        } else {
          _digitalIdBytes = bytes;
        }
      });
    }
  }

  Future<void> _handleRegister() async {
    if (_formKey.currentState!.validate()) {
      final l10n = AppLocalizations.of(context)!;

      if (_digitalIdBytes == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.pleaseUploadDigitalId)));
        return;
      }

      if ((widget.role == 'farmer' || widget.role == 'trader') &&
          _licenseBytes == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.pleaseUploadLicense(
                widget.role == 'farmer' ? "Land" : "Trade",
              ),
            ),
          ),
        );
        return;
      }

      setState(() => _isLoading = true);

      final result = await ApiService.registerUser(
        fullName: _nameController.text,
        phoneNumber: _phoneController.text,
        password: _passwordController.text,
        role: widget.role,
        region: _regionController.text,
        zone: _zoneController.text,
        email: _emailController.text,
        carPlateNumber: _carPlateController.text,
        digitalIdBytes: _digitalIdBytes!,
        licenseBytes: _licenseBytes,
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (result['success'] == true) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const PendingApprovalPage()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Registration failed'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    String roleTitle =
        widget.role.substring(0, 1).toUpperCase() + widget.role.substring(1);

    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.registerAs(roleTitle)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.personalInfo,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryGreen,
                ),
              ),
              const SizedBox(height: 16),

              _buildTextField(
                _nameController,
                l10n.fullName,
                Icons.person,
                TextInputType.name,
                l10n,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                _phoneController,
                l10n.phoneNumber,
                Icons.phone,
                TextInputType.phone,
                l10n,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                _emailController,
                l10n.emailOptional,
                Icons.email,
                TextInputType.emailAddress,
                l10n,
                isRequired: false,
              ),
              const SizedBox(height: 16),

              // Password input
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText: l10n.password,
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) =>
                    value!.isEmpty ? l10n.pleaseEnterPassword : null,
              ),
              const SizedBox(height: 32),

              Text(
                l10n.locationDetails,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryGreen,
                ),
              ),
              const SizedBox(height: 16),
              _buildTextField(
                _regionController,
                l10n.region,
                Icons.map,
                TextInputType.text,
                l10n,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                _zoneController,
                l10n.zone,
                Icons.location_on,
                TextInputType.text,
                l10n,
              ),
              const SizedBox(height: 32),

              // Role Specific Fields
              if (widget.role == 'transporter') ...[
                Text(
                  l10n.vehicleDetails,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryGreen,
                  ),
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  _carPlateController,
                  l10n.carPlateNumber,
                  Icons.numbers,
                  TextInputType.text,
                  l10n,
                ),
                const SizedBox(height: 32),
              ],

              Text(
                l10n.verificationDocs,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryGreen,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.docsRequiredText,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),

              _buildImagePicker(
                title: l10n.digitalId,
                imageBytes: _digitalIdBytes,
                onTap: () => _pickImage(false),
                l10n: l10n,
              ),

              if (widget.role == 'farmer') ...[
                const SizedBox(height: 16),
                _buildImagePicker(
                  title: l10n.landLicense,
                  imageBytes: _licenseBytes,
                  onTap: () => _pickImage(true),
                  l10n: l10n,
                ),
              ],

              if (widget.role == 'trader') ...[
                const SizedBox(height: 16),
                _buildImagePicker(
                  title: l10n.tradeLicense,
                  imageBytes: _licenseBytes,
                  onTap: () => _pickImage(true),
                  l10n: l10n,
                ),
              ],

              const SizedBox(height: 48),

              SizedBox(
                height: 54,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleRegister,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : Text(
                          l10n.submitRegistration,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon,
    TextInputType type,
    AppLocalizations l10n, {
    bool isRequired = true,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: type,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      validator: (value) {
        if (isRequired && (value == null || value.isEmpty)) {
          return l10n.fieldRequired;
        }
        return null;
      },
    );
  }

  Widget _buildImagePicker({
    required String title,
    required Uint8List? imageBytes,
    required VoidCallback onTap,
    required AppLocalizations l10n,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            height: 120,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: imageBytes != null
                    ? AppColors.primaryGreen
                    : AppColors.borderLight,
                width: 2,
              ),
            ),
            child: imageBytes != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.memory(imageBytes, fit: BoxFit.cover),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.camera_alt,
                        color: AppColors.textSecondary,
                        size: 32,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.tapToUpload,
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}
