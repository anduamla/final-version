import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_app/l10n/app_localizations.dart';
import '../../providers/user_provider.dart';
import '../../models/user.dart';
import '../../utils/app_colors.dart';

class AdminUserVerificationTab extends StatefulWidget {
  const AdminUserVerificationTab({super.key});

  @override
  State<AdminUserVerificationTab> createState() =>
      _AdminUserVerificationTabState();
}

class _AdminUserVerificationTabState extends State<AdminUserVerificationTab> {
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
              _buildStatCard('TOTAL USERS', stats['total_users'].toString()),
              const SizedBox(width: 16),
              _buildStatCard(
                'PENDING APPROVAL',
                stats['pending_approval'].toString(),
              ),
              const SizedBox(width: 16),
              _buildStatCard(
                'ACTIVE TRADES',
                stats['active_trades'].toString(),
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
                  flex: 2,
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
                  flex: 3,
                  child: Text(
                    'DOCUMENT TYPE',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'ACTION',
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

  Widget _buildStatCard(String label, String value) {
    return Expanded(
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
    );
  }

  Widget _buildUserTableRow(BuildContext context, User user) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            flex: 2,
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
            flex: 3,
            child: Text(
              user.role == UserRole.transporter
                  ? 'Transport_Permit.jpg'
                  : 'Land_License.pdf',
              style: const TextStyle(
                color: Color(0xFF8E44AD),
                decoration: TextDecoration.underline,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Row(
              children: [
                _buildActionButton('Verify', const Color(0xFF27AE60), () async {
                  await userProvider.updateStatus(user.id, 'approved');
                  userProvider.fetchAdminStats();
                }),
                const SizedBox(width: 8),
                _buildActionButton(
                  'View Details',
                  Colors.grey[200]!,
                  () => _showUserDetails(context, user),
                  textColor: Colors.black87,
                ),
                const SizedBox(width: 8),
                _buildActionButton(
                  'Block User',
                  Colors.grey[200]!,
                  () {},
                  textColor: Colors.black87,
                ),
              ],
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

  void _showUserDetails(BuildContext context, User user) {
    showDialog(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context)!;
        final userProvider = Provider.of<UserProvider>(context, listen: false);
        return AlertDialog(
          title: Text(l10n.approvalPending),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _detailItem('Phone', user.phoneNumber),
                _detailItem('Email', user.email ?? 'N/A'),
                _detailItem('Role', user.role.name),
                _detailItem('Region', user.region ?? 'N/A'),
                _detailItem('Zone', user.zone ?? 'N/A'),
                if (user.carPlateNumber != null)
                  _detailItem('Car Plate', user.carPlateNumber!),
                const SizedBox(height: 16),
                const Text(
                  'Documents:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                if (user.digitalIdPath != null)
                  TextButton.icon(
                    onPressed: () {}, // Future: Open image viewer
                    icon: const Icon(Icons.badge),
                    label: Text(l10n.viewDigitalId),
                  ),
                if (user.licensePath != null)
                  TextButton.icon(
                    onPressed: () {}, // Future: Open image viewer
                    icon: const Icon(Icons.receipt_long),
                    label: Text(l10n.viewLicense),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                final res = await userProvider.updateStatus(
                  user.id,
                  'rejected',
                );
                if (context.mounted) Navigator.pop(context);
                if (context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(res['message'])));
                }
              },
              child: Text(
                l10n.reject,
                style: const TextStyle(color: Colors.red),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                final res = await userProvider.updateStatus(
                  user.id,
                  'approved',
                );
                if (context.mounted) Navigator.pop(context);
                if (context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(res['message'])));
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                foregroundColor: Colors.white,
              ),
              child: Text(l10n.approve),
            ),
          ],
        );
      },
    );
  }

  Widget _detailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.black, fontSize: 14),
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}
