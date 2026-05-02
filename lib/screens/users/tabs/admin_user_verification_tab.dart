import 'package:flutter/material.dart';
import 'package:mobile_app/utils/error_mapper.dart';
import 'package:mobile_app/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:mobile_app/providers/user_provider.dart';
import 'package:mobile_app/models/user_model.dart';
import 'package:mobile_app/theme/app_colors.dart';
import 'package:mobile_app/screens/users/admin_users_list_page.dart';
import 'package:mobile_app/network/api_service.dart';
import 'package:mobile_app/screens/users/admin_pending_users_page.dart';
import 'package:mobile_app/screens/users/admin_traders_list_page.dart';

class AdminUserVerificationTab extends StatefulWidget {
  const AdminUserVerificationTab({super.key});

  @override
  State<AdminUserVerificationTab> createState() =>
      _AdminUserVerificationTabState();
}

class _AdminUserVerificationTabState extends State<AdminUserVerificationTab> {
  User? _selectedUser;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      userProvider.fetchPendingUsers();
      userProvider.fetchAdminStats();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_selectedUser != null) {
      return _buildUserDetailsView(_selectedUser!);
    }

    final userProvider = Provider.of<UserProvider>(context);
    final stats = userProvider.adminStats;

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pending User Verifications',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 24),

          // Stats row
          Row(
            children: [
              _buildStatCard(
                'TOTAL USERS',
                stats['total_users'].toString(),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AdminUsersListPage()),
                  );
                },
              ),
              const SizedBox(width: 16),
              _buildStatCard(
                'PENDING APPROVAL',
                stats['pending_approval'].toString(),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AdminPendingUsersPage()),
                  );
                },
              ),
              const SizedBox(width: 16),
              _buildStatCard(
                'ACTIVE TRADERS',
                stats['active_trades'].toString(),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AdminTradersListPage()),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Table Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: Color(0xFF3498DB),
              borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
            ),
            child: Row(
              children: const [
                Expanded(
                  flex: 3,
                  child: Text(
                    'FULL NAME',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'ROLE',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'ACTION',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (userProvider.isLoading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (userProvider.pendingUsers.isEmpty)
            const Expanded(
              child: Center(child: Text('No pending verifications.')),
            )
          else
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.grey[200]!),
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(4),
                  ),
                ),
                child: ListView.separated(
                  itemCount: userProvider.pendingUsers.length,
                  separatorBuilder: (_, __) =>
                      Divider(height: 1, color: Colors.grey[100]),
                  itemBuilder: (context, index) {
                    final user = userProvider.pendingUsers[index];
                    return _buildUserTableRow(context, user);
                  },
                ),
              ),
            ),

          const SizedBox(height: 12),
          Text(
            'Ensure all documents are cross-checked with the national database before approval.',
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 12,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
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
                'User Details Verification',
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
                  _detailItem('Email', user.email ?? 'N/A'),
                  _detailItem('Role', user.role.name.toUpperCase()),
                  _detailItem('Region', user.region ?? 'N/A'),
                  _detailItem('Zone', user.zone ?? 'N/A'),
                  _detailItem('Wereda', user.wereda ?? 'N/A'),
                  if (user.carPlateNumber != null)
                    _detailItem('Car Plate Number', user.carPlateNumber!),
                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 24),
                  const Text(
                    'Verification Documents',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      if (user.digitalIdPath != null)
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Digital ID', style: TextStyle(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              InkWell(
                                onTap: () => _showFullImage(user.digitalIdPath!),
                                child: Container(
                                  height: 200,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.grey[300]!),
                                    image: DecorationImage(
                                      image: NetworkImage("${ApiService.imageBaseUrl}/${user.digitalIdPath}"),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  child: const Center(child: Icon(Icons.zoom_in, color: Colors.white, size: 32)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (user.digitalIdPath != null && user.licensePath != null) const SizedBox(width: 24),
                      if (user.licensePath != null)
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('License / Permit', style: TextStyle(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              InkWell(
                                onTap: () => _showFullImage(user.licensePath!),
                                child: Container(
                                  height: 200,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.grey[300]!),
                                    image: DecorationImage(
                                      image: NetworkImage("${ApiService.imageBaseUrl}/${user.licensePath}"),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  child: const Center(child: Icon(Icons.zoom_in, color: Colors.white, size: 32)),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 40),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _showRejectDialog(context, user),
                          icon: const Icon(Icons.close),
                          label: const Text('REJECT USER'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                            side: const BorderSide(color: Colors.red),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            final res = await userProvider.updateStatus(user.id, 'approved');
                            if (res['success'] == true) {
                              if (mounted) {
                                setState(() => _selectedUser = null);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(l10n.userApprovedSuccessfully)),
                                );
                                userProvider.fetchPendingUsers();
                                userProvider.fetchAdminStats();
                              }
                            }
                          },
                          icon: const Icon(Icons.check),
                          label: const Text('APPROVE USER'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryGreen,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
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

  void _showFullImage(String path) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white, size: 30),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
            Flexible(
              child: InteractiveViewer(
                child: Image.network("${ApiService.imageBaseUrl}/$path"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, {VoidCallback? onTap}) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(4),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                label,
                style: TextStyle(
                  color: Colors.grey[500],
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserTableRow(BuildContext context, User user) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(user.fullName, style: const TextStyle(fontSize: 14)),
          ),
          Expanded(
            flex: 2,
            child: Text(
              user.role.name[0].toUpperCase() + user.role.name.substring(1),
              style: const TextStyle(fontSize: 14),
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerRight,
              child: _buildActionButton(
                'View Details',
                AppColors.primaryGreen,
                () => setState(() => _selectedUser = user),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    String label,
    Color color,
    VoidCallback onPressed, {
    Color textColor = Colors.white,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: textColor,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        minimumSize: const Size(0, 32),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }

  void _showRejectDialog(BuildContext context, User user) {
    final l10n = AppLocalizations.of(context)!;
    final reasonController = TextEditingController();
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reject User Registration'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Why are you rejecting ${user.fullName}?'),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                hintText: 'e.g., Document is unclear, License expired...',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () async {
              final reason = reasonController.text.trim();
              if (reason.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.pleaseEnterReason)),
                );
                return;
              }

              final res = await userProvider.updateStatus(
                user.id,
                'rejected',
                rejectionReason: reason,
              );
              if (ctx.mounted) Navigator.pop(ctx);
              
              if (mounted) {
                setState(() => _selectedUser = null);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(res['message'] != null ? ErrorMapper.map(context, res['message']) : l10n.userRejected)),
                );
                userProvider.fetchPendingUsers();
                userProvider.fetchAdminStats();
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('CONFIRM REJECTION'),
          ),
        ],
      ),
    );
  }

  Widget _detailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.grey[500],
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Color(0xFF1E293B),
            ),
          ),
        ],
      ),
    );
  }
}



