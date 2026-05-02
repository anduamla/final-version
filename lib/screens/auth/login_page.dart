import 'package:flutter/material.dart';
import 'package:mobile_app/utils/error_mapper.dart';
import 'package:provider/provider.dart';
import 'package:mobile_app/l10n/app_localizations.dart';
import 'package:mobile_app/theme/app_colors.dart';
import 'package:mobile_app/theme/app_typography.dart';
import 'package:mobile_app/widgets/custom_text_field.dart';
import 'package:mobile_app/providers/user_provider.dart';
import 'package:mobile_app/models/user_model.dart';
import 'package:mobile_app/network/api_service.dart';
import 'package:mobile_app/screens/users/admin_dashboard_page.dart';
import 'package:mobile_app/screens/dashboard/dashboard_page.dart';
import 'package:mobile_app/screens/users/pending_approval_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      if (!mounted) return;

      final l10n = AppLocalizations.of(context)!;
      final response = await Provider.of<UserProvider>(
        context,
        listen: false,
      ).login(_phoneController.text, _passwordController.text);

      setState(() => _isLoading = false);
      if (!mounted) return;

      if (response['success'] == true) {
        final user = Provider.of<UserProvider>(
          context,
          listen: false,
        ).currentUser;

        if (user != null &&
            user.status != 'approved' &&
            user.role != UserRole.admin) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const PendingApprovalPage(),
            ),
          );
          return;
        }

        if (user?.role == UserRole.admin) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const AdminDashboardPage()),
            (route) => false,
          );
        } else {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const DashboardPage()),
            (route) => false,
          );
        }
      } else {
        final status = response['status'];
        final rejectionReason = response['rejection_reason'];
        
        if (status == 'pending' || status == 'rejected') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => PendingApprovalPage(
                rejectionReason: status == 'rejected' ? (rejectionReason ?? response['message']) : null,
              ),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response['message'] != null ? ErrorMapper.map(context, response['message']) : l10n.loginFailed),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.surfaceColor,
      appBar: AppBar(
        surfaceTintColor: Colors.transparent,
        backgroundColor: AppColors.appBarBlue, // Soft blue from image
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Banner Image
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 0, 0, 30),
                child: ClipRRect(
                  //borderRadius: BorderRadius.circular(24),
                  child: Image.asset(
                    'assets/first.jpg',
                    height: 100,
                    width: 1000,
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.login,
                        style: AppTypography.heading1,
                      ),
                      const SizedBox(height: 32),

                      // Phone Number Field
                      CustomTextField(
                        label: l10n.phoneNumber,
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return l10n.fieldRequired;
                          }
                          if (!RegExp(r'^09\d{8}$').hasMatch(value)) {
                            return l10n.invalidPhoneNumber;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),

                      // Password Field
                      CustomTextField(
                        label: l10n.password,
                        controller: _passwordController,
                        isPassword: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return l10n.pleaseEnterPassword;
                          }
                          if (value.length < 6) {
                            return l10n.passwordTooShort;
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 8),

                      // Forgot Password Link
                      Align(
                        alignment: Alignment.centerRight,
                        child: InkWell(
                          onTap: () {
                            // Implement forgot password action
                          },
                          child: Text(
                            l10n.forgotPassword,
                            style: const TextStyle(
                              color: Color(0xFF8E9591),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              decoration: TextDecoration.underline,
                              decorationColor: Color(0xFF8E9591),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Login Button
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleLogin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.actionGreen,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  height: 24,
                                  width: 24,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : Text(
                                  l10n.login,
                                  style: AppTypography.buttonText,
                                ),
                        ),
                      ),

                      const SizedBox(height: 16),
                      Center(
                        child: TextButton.icon(
                          onPressed: () async {
                            setState(() => _isLoading = true);
                            final report = await ApiService.diagnoseConnection();
                            setState(() => _isLoading = false);
                            if (!mounted) return;
                            showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text("Network Diagnosis"),
                                content: SingleChildScrollView(child: Text(report)),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx),
                                    child: const Text("Close"),
                                  ),
                                ],
                              ),
                            );
                          },
                          icon: const Icon(Icons.network_check, size: 18),
                          label: const Text("Diagnose Connection Issues"),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.grey[600],
                            textStyle: const TextStyle(fontSize: 13),
                          ),
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Register Link
                      Center(
                        child: GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: RichText(
                            text: TextSpan(
                              text: l10n.dontHaveAccount,
                              style: AppTypography.bodyMedium,
                              children: [
                                TextSpan(
                                  text: " ${l10n.register}",
                                  style: const TextStyle(
                                    color: AppColors.actionGreen,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 48),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}





