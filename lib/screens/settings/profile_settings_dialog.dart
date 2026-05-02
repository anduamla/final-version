import 'package:flutter/material.dart';
import 'package:mobile_app/utils/error_mapper.dart';
import 'package:mobile_app/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_app/providers/user_provider.dart';
import 'package:mobile_app/models/user_model.dart';
import 'package:mobile_app/theme/app_colors.dart';
import 'package:mobile_app/network/api_service.dart';

class ProfileSettingsDialog extends StatefulWidget {
  final User user;
  
  const ProfileSettingsDialog({super.key, required this.user});

  @override
  State<ProfileSettingsDialog> createState() => _ProfileSettingsDialogState();
}

class _ProfileSettingsDialogState extends State<ProfileSettingsDialog> {
  bool _isUploading = false;

  Future<void> _pickAndUploadImage() async {
    final l10n = AppLocalizations.of(context)!;
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    
    if (image != null) {
      setState(() => _isUploading = true);
      final provider = Provider.of<UserProvider>(context, listen: false);
      final result = await provider.uploadProfileImage(image.path);
      setState(() => _isUploading = false);
      
      if (!mounted) return;
      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.profileImageUpdated)),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] != null ? ErrorMapper.map(context, result['message']) : l10n.failedToUpdateImage)),
        );
      }
    }
  }

  void _showEditProfileDialog() {
    final l10n = AppLocalizations.of(context)!;
    final provider = Provider.of<UserProvider>(context, listen: false);
    final formKey = GlobalKey<FormState>();
    String name = widget.user.fullName;
    String region = widget.user.region ?? '';
    String zone = widget.user.zone ?? '';
    String wereda = widget.user.wereda ?? '';
    String bankName = widget.user.bankName ?? '';
    String accountNumber = widget.user.accountNumber ?? '';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Profile'),
        // Constrain height so keyboard doesn't cause overflow
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            // Padding keeps the last field above the keyboard
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    initialValue: name,
                    decoration: const InputDecoration(labelText: 'Full Name'),
                    validator: (v) => v!.isEmpty ? 'Name is required' : null,
                    onSaved: (v) => name = v!,
                  ),
                  TextFormField(
                    initialValue: region,
                    decoration: const InputDecoration(labelText: 'Region'),
                    onSaved: (v) => region = v!,
                  ),
                  TextFormField(
                    initialValue: zone,
                    decoration: const InputDecoration(labelText: 'Zone'),
                    onSaved: (v) => zone = v!,
                  ),
                  TextFormField(
                    initialValue: wereda,
                    decoration: const InputDecoration(labelText: 'Wereda'),
                    onSaved: (v) => wereda = v!,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    initialValue: bankName,
                    decoration: const InputDecoration(labelText: 'Bank Name'),
                    onSaved: (v) => bankName = v!,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    initialValue: accountNumber,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Account Number'),
                    onSaved: (v) => accountNumber = v!,
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                formKey.currentState!.save();
                Navigator.pop(ctx);
                final res = await provider.updateProfile(
                  fullName: name,
                  region: region,
                  zone: zone,
                  wereda: wereda,
                  bankName: bankName,
                  accountNumber: accountNumber,
                );
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(res['message'] != null ? ErrorMapper.map(context, res['message']) : (res['success'] == true ? l10n.updated : l10n.failed))),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }


  void _showChangePasswordDialog() {
    final l10n = AppLocalizations.of(context)!;
    final provider = Provider.of<UserProvider>(context, listen: false);
    final formKey = GlobalKey<FormState>();
    String currentPass = '';
    String newPass = '';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Change Password'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: 'Current Password'),
                obscureText: true,
                validator: (v) => v!.isEmpty ? 'Required' : null,
                onSaved: (v) => currentPass = v!,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'New Password'),
                obscureText: true,
                validator: (v) => v!.length < 6 ? 'Min 6 characters' : null,
                onSaved: (v) => newPass = v!,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                formKey.currentState!.save();
                Navigator.pop(ctx);
                final res = await provider.changePassword(
                  currentPassword: currentPass,
                  newPassword: newPass,
                );
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(res['message'] != null ? ErrorMapper.map(context, res['message']) : (res['success'] == true ? l10n.updated : l10n.failed))),
                );
              }
            },
            child: const Text('Change'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Current user data from provider so it instantly responds to updates
    final currentUser = Provider.of<UserProvider>(context).currentUser ?? widget.user;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Stack(
        children: [
          Container(
            width: 400,
            padding: const EdgeInsets.all(24),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: AppColors.primaryGreen,
                        backgroundImage: currentUser.digitalIdPath != null
                            ? NetworkImage('${ApiService.imageBaseUrl}/${currentUser.digitalIdPath}')
                            : null,
                        child: currentUser.digitalIdPath == null
                            ? Text(
                                currentUser.fullName.isNotEmpty ? currentUser.fullName[0].toUpperCase() : '?',
                                style: const TextStyle(fontSize: 32, color: Colors.white, fontWeight: FontWeight.bold),
                              )
                            : null,
                      ),
                      if (_isUploading)
                        const Positioned.fill(
                          child: CircularProgressIndicator(color: AppColors.primaryGreen),
                        )
                      else
                        InkWell(
                          onTap: _pickAndUploadImage,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: AppColors.primaryGreen,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(currentUser.fullName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(12)),
                    child: Text(
                      currentUser.role.name.toUpperCase(), 
                      style: TextStyle(color: Colors.grey[800], fontWeight: FontWeight.bold, fontSize: 12)
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.edit, color: AppColors.primaryGreen),
                    title: const Text('Edit Profile'),
                    onTap: _showEditProfileDialog,
                    trailing: const Icon(Icons.chevron_right),
                  ),
                  ListTile(
                    leading: const Icon(Icons.lock_outline, color: AppColors.primaryGreen),
                    title: const Text('Change Password'),
                    onTap: _showChangePasswordDialog,
                    trailing: const Icon(Icons.chevron_right),
                  ),
                  const Divider(),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.logout),
                      label: const Text('Logout'), 
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[600],
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () {
                        Provider.of<UserProvider>(context, listen: false).logout();
                        Navigator.of(context).popUntil((route) => route.isFirst);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 8,
            left: 8,
            child: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }
}

