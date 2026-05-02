import 'package:flutter/foundation.dart';
import 'package:mobile_app/utils/error_mapper.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_app/l10n/app_localizations.dart';
import 'package:mobile_app/theme/app_colors.dart';
import 'package:mobile_app/theme/app_typography.dart';
import 'package:mobile_app/widgets/custom_text_field.dart';
import 'package:mobile_app/widgets/custom_dropdown_field.dart';
import 'package:mobile_app/widgets/custom_document_picker.dart';
import 'package:mobile_app/network/api_service.dart';
import 'package:mobile_app/constants/location_data.dart';
import 'package:mobile_app/screens/users/pending_approval_page.dart';
import 'login_page.dart';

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
  final _confirmPasswordController = TextEditingController();
  
  String? _selectedRegion;
  String? _selectedZone;
  String? _selectedWereda;
  String? _lastLocale;

  // Specific Controllers
  final _carPlateController = TextEditingController();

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
    _confirmPasswordController.dispose();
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
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.pleaseUploadDigitalId)));
        return;
      }

      if ((widget.role == 'farmer' || widget.role == 'trader') && _licenseBytes == null) {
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
        region: _selectedRegion ?? '',
        zone: _selectedZone ?? '',
        wereda: _selectedWereda ?? '',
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
            content: Text(result['message'] != null ? ErrorMapper.map(context, result['message']) : 'Registration failed'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final size = MediaQuery.of(context).size;
    final isWide = size.width > 600;

    String localizedRole;
    switch (widget.role) {
      case 'farmer': localizedRole = l10n.farmerRole; break;
      case 'trader': localizedRole = l10n.traderRole; break;
      case 'transporter': localizedRole = l10n.transporterRole; break;
      case 'consumer':
      default: localizedRole = l10n.consumerRole;
    }

    // Reset dropdowns if locale changes to prevent crashes
    if (_lastLocale != null && _lastLocale != l10n.localeName) {
      _selectedRegion = null;
      _selectedZone = null;
      _selectedWereda = null;
    }
    _lastLocale = l10n.localeName;

    return Scaffold(
      backgroundColor: AppColors.surfaceColor,
      appBar: AppBar(
        surfaceTintColor: Colors.transparent,
        backgroundColor: AppColors.appBarBlue,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
        title: Text(
          l10n.appName,
          style: AppTypography.appBarTitle,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.registrationTitle(localizedRole),
                      style: AppTypography.heading2,
                    ),
                    const SizedBox(height: 8),
                    Text(l10n.registrationSubtitle, style: AppTypography.bodyMedium),
                    const SizedBox(height: 48),

                    if (isWide) ...[
                      // Desktop Layout
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: CustomTextField(label: l10n.fullName, controller: _nameController, validator: (v) => v!.isEmpty ? l10n.fieldRequired : null)),
                          const SizedBox(width: 24),
                          Expanded(child: CustomTextField(label: l10n.phoneNumber, controller: _phoneController, keyboardType: TextInputType.phone, validator: (v) => !RegExp(r'^09\d{8}$').hasMatch(v ?? '') ? l10n.invalidPhoneNumber : null)),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: CustomTextField(label: l10n.emailOptional, controller: _emailController, keyboardType: TextInputType.emailAddress, isRequired: false, validator: (v) => (v != null && v.isNotEmpty && !RegExp(r'^[\w-\.]+@gmail\.com$').hasMatch(v)) ? l10n.invalidGmail : null)),
                          const SizedBox(width: 24),
                          Expanded(child: CustomDropdownField(label: l10n.region, items: getEthLocationMap(l10n.localeName).keys.toList(), value: _selectedRegion, onChanged: (v) => setState(() { _selectedRegion = v; _selectedZone = null; _selectedWereda = null; }), validator: (v) => v == null ? l10n.fieldRequired : null)),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: CustomDropdownField(label: l10n.zone, items: _selectedRegion != null ? getEthLocationMap(l10n.localeName)[_selectedRegion]!.keys.toList() : [], value: _selectedZone, onChanged: (v) => setState(() { _selectedZone = v; _selectedWereda = null; }), validator: (v) => v == null ? l10n.fieldRequired : null)),
                          const SizedBox(width: 24),
                          Expanded(child: CustomDropdownField(label: l10n.wereda, items: (_selectedRegion != null && _selectedZone != null) ? getEthLocationMap(l10n.localeName)[_selectedRegion]![_selectedZone]! : [], value: _selectedWereda, onChanged: (v) => setState(() { _selectedWereda = v; }), validator: (v) => v == null ? l10n.fieldRequired : null)),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (widget.role == 'farmer' || widget.role == 'trader')
                            Expanded(child: CustomDocumentPicker(title: widget.role == 'farmer' ? l10n.landLicense : l10n.tradeLicense, imageBytes: _licenseBytes, onTap: () => _pickImage(true), uploadActionText: l10n.uploadAction))
                          else if (widget.role == 'transporter')
                            Expanded(child: CustomTextField(label: l10n.carPlateNumber, controller: _carPlateController, validator: (v) => v!.isEmpty ? l10n.fieldRequired : null))
                          else
                            const Expanded(child: SizedBox()),
                          const SizedBox(width: 24),
                          Expanded(child: CustomDocumentPicker(title: l10n.digitalId, imageBytes: _digitalIdBytes, onTap: () => _pickImage(false), uploadActionText: l10n.uploadAction)),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: CustomTextField(label: l10n.password, controller: _passwordController, isPassword: true, validator: (v) => v == null || v.length < 6 ? l10n.passwordTooShort : null)),
                          const SizedBox(width: 24),
                          Expanded(child: CustomTextField(label: l10n.confirmPassword, controller: _confirmPasswordController, isPassword: true, validator: (v) => v != _passwordController.text ? l10n.passwordsDoNotMatch : null)),
                        ],
                      ),
                    ] else ...[
                      // Mobile Layout
                      CustomTextField(label: l10n.fullName, controller: _nameController, validator: (v) => v!.isEmpty ? l10n.fieldRequired : null),
                      const SizedBox(height: 24),
                      CustomTextField(label: l10n.phoneNumber, controller: _phoneController, keyboardType: TextInputType.phone, validator: (v) => !RegExp(r'^09\d{8}$').hasMatch(v ?? '') ? l10n.invalidPhoneNumber : null),
                      const SizedBox(height: 24),
                      CustomTextField(label: l10n.emailOptional, controller: _emailController, keyboardType: TextInputType.emailAddress, isRequired: false, validator: (v) => (v != null && v.isNotEmpty && !RegExp(r'^[\w-\.]+@gmail\.com$').hasMatch(v)) ? l10n.invalidGmail : null),
                      const SizedBox(height: 24),
                      CustomDropdownField(label: l10n.region, items: getEthLocationMap(l10n.localeName).keys.toList(), value: _selectedRegion, onChanged: (v) => setState(() { _selectedRegion = v; _selectedZone = null; _selectedWereda = null; }), validator: (v) => v == null ? l10n.fieldRequired : null),
                      const SizedBox(height: 24),
                      CustomDropdownField(label: l10n.zone, items: _selectedRegion != null ? getEthLocationMap(l10n.localeName)[_selectedRegion]!.keys.toList() : [], value: _selectedZone, onChanged: (v) => setState(() { _selectedZone = v; _selectedWereda = null; }), validator: (v) => v == null ? l10n.fieldRequired : null),
                      const SizedBox(height: 24),
                      CustomDropdownField(label: l10n.wereda, items: (_selectedRegion != null && _selectedZone != null) ? getEthLocationMap(l10n.localeName)[_selectedRegion]![_selectedZone]! : [], value: _selectedWereda, onChanged: (v) => setState(() { _selectedWereda = v; }), validator: (v) => v == null ? l10n.fieldRequired : null),
                      const SizedBox(height: 24),
                      if (widget.role == 'farmer' || widget.role == 'trader') ...[
                        CustomDocumentPicker(title: widget.role == 'farmer' ? l10n.landLicense : l10n.tradeLicense, imageBytes: _licenseBytes, onTap: () => _pickImage(true), uploadActionText: l10n.uploadAction),
                        const SizedBox(height: 24),
                      ] else if (widget.role == 'transporter') ...[
                        CustomTextField(label: l10n.carPlateNumber, controller: _carPlateController, validator: (v) => v!.isEmpty ? l10n.fieldRequired : null),
                        const SizedBox(height: 24),
                      ],
                      CustomDocumentPicker(title: l10n.digitalId, imageBytes: _digitalIdBytes, onTap: () => _pickImage(false), uploadActionText: l10n.uploadAction),
                      const SizedBox(height: 24),
                      CustomTextField(label: l10n.password, controller: _passwordController, isPassword: true, validator: (v) => v == null || v.length < 6 ? l10n.passwordTooShort : null),
                      const SizedBox(height: 24),
                      CustomTextField(label: l10n.confirmPassword, controller: _confirmPasswordController, isPassword: true, validator: (v) => v != _passwordController.text ? l10n.passwordsDoNotMatch : null),
                    ],

                    const SizedBox(height: 48),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _handleRegister,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.actionGreen,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 54),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : Text(l10n.registerAction, style: AppTypography.buttonText),
                    ),
                    const SizedBox(height: 24),
                    Center(
                      child: GestureDetector(
                        onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginPage())),
                        child: RichText(
                          text: TextSpan(
                            text: l10n.alreadyHaveAccount,
                            style: AppTypography.bodyMedium,
                            children: [
                              TextSpan(text: " ${l10n.login}", style: const TextStyle(color: AppColors.actionGreen, fontWeight: FontWeight.bold, decoration: TextDecoration.underline)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}





