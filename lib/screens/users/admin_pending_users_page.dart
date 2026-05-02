import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_app/providers/user_provider.dart';
import 'package:mobile_app/models/user_model.dart';
import 'package:mobile_app/theme/app_colors.dart';
import 'package:mobile_app/network/api_service.dart';
import 'package:mobile_app/utils/error_mapper.dart';
import 'package:mobile_app/l10n/app_localizations.dart';

class AdminPendingUsersPage extends StatefulWidget {
  const AdminPendingUsersPage({super.key});

  @override
  State<AdminPendingUsersPage> createState() => _AdminPendingUsersPageState();
}

class _AdminPendingUsersPageState extends State<AdminPendingUsersPage> {
  User? _selectedUser;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<UserProvider>(context, listen: false).fetchPendingUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final userProvider = Provider.of<UserProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pending Approvals'),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: _selectedUser != null
          ? _buildUserDetailsView(_selectedUser!)
          : userProvider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : userProvider.pendingUsers.isEmpty
                  ? const Center(child: Text('No pending verifications.'))
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: userProvider.pendingUsers.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final user = userProvider.pendingUsers[index];
                        return _buildUserCard(context, user);
                      },
                    ),
    );
  }

  Widget _buildUserCard(BuildContext context, User user) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey[200]!),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: AppColors.primaryGreen.withOpacity(0.1),
          child: Text(
            user.fullName.isNotEmpty ? user.fullName[0].toUpperCase() : '?',
            style: const TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(user.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${user.role.name.toUpperCase()} • ${user.phoneNumber}'),
        trailing: ElevatedButton(
          onPressed: () => setState(() => _selectedUser = user),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryGreen,
            foregroundColor: Colors.white,
          ),
          child: const Text('View'),
        ),
      ),
    );
  }

  Widget _buildUserDetailsView(User user) {
    final l10n = AppLocalizations.of(context)!;
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => setState(() => _selectedUser = null),
              ),
              const SizedBox(width: 8),
              const Text(
                'Verification Details',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Colors.grey[200]!),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _detailItem('Full Name', user.fullName),
                  _detailItem('Phone Number', user.phoneNumber),
                  _detailItem('Role', user.role.name.toUpperCase()),
                  _detailItem('Region', user.region ?? 'N/A'),
                  _detailItem('Zone', user.zone ?? 'N/A'),
                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 24),
                  const Text(
                    'Documents',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  if (user.digitalIdPath != null)
                    _documentItem('Digital ID', user.digitalIdPath!),
                  if (user.licensePath != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: _documentItem('License', user.licensePath!),
                    ),
                  const SizedBox(height: 40),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _showRejectDialog(context, user),
                          style: OutlinedButton.styleFrom(foregroundColor: Colors.red, side: const BorderSide(color: Colors.red)),
                          child: const Text('REJECT'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            final res = await userProvider.updateStatus(user.id, 'approved');
                            if (res['success'] == true) {
                              setState(() => _selectedUser = null);
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('User approved successfully')),
                                );
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGreen, foregroundColor: Colors.white),
                          child: const Text('APPROVE'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _documentItem(String label, String path) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => _showFullImage(path),
          child: Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[300]!),
              image: DecorationImage(
                image: NetworkImage("${ApiService.imageBaseUrl}/$path"),
                fit: BoxFit.cover,
              ),
            ),
            child: const Center(child: Icon(Icons.zoom_in, color: Colors.white, size: 32)),
          ),
        ),
      ],
    );
  }

  void _showFullImage(String path) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 30),
              onPressed: () => Navigator.pop(ctx),
            ),
            Flexible(child: InteractiveViewer(child: Image.network("${ApiService.imageBaseUrl}/$path"))),
          ],
        ),
      ),
    );
  }

  void _showRejectDialog(BuildContext context, User user) {
    final reasonController = TextEditingController();
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reject User'),
        content: TextField(
          controller: reasonController,
          decoration: const InputDecoration(hintText: 'Reason for rejection'),
          maxLines: 3,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL')),
          ElevatedButton(
            onPressed: () async {
              if (reasonController.text.trim().isEmpty) return;
              await userProvider.updateStatus(user.id, 'rejected', rejectionReason: reasonController.text.trim());
              Navigator.pop(ctx);
              setState(() => _selectedUser = null);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('REJECT'),
          ),
        ],
      ),
    );
  }

  Widget _detailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey[500])),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
