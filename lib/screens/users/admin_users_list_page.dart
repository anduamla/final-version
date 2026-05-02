import 'package:flutter/material.dart';
import 'package:mobile_app/utils/error_mapper.dart';
import 'package:provider/provider.dart';
import 'package:mobile_app/providers/user_provider.dart';
import 'package:mobile_app/models/user_model.dart';
import 'package:mobile_app/theme/app_colors.dart';
import 'package:mobile_app/l10n/app_localizations.dart';

class AdminUsersListPage extends StatefulWidget {
  const AdminUsersListPage({super.key});

  @override
  State<AdminUsersListPage> createState() => _AdminUsersListPageState();
}

class _AdminUsersListPageState extends State<AdminUsersListPage> {
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<UserProvider>(context, listen: false).fetchAllUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final userProvider = Provider.of<UserProvider>(context);
    
    final filteredUsers = userProvider.allUsers.where((user) {
      final nameMatches = user.fullName.toLowerCase().contains(_searchQuery.toLowerCase());
      final phoneMatches = user.phoneNumber.contains(_searchQuery);
      return nameMatches || phoneMatches;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.allUsers),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: l10n.searchUsers,
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
        ),
      ),
      body: userProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : filteredUsers.isEmpty
              ? const Center(child: Text('No users found.'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredUsers.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final user = filteredUsers[index];
                    return _buildUserCard(context, user, l10n);
                  },
                ),
    );
  }

  Widget _buildUserCard(BuildContext context, User user, AppLocalizations l10n) {
    final isBlocked = user.status == 'blocked';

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
        title: Row(
          children: [
            Expanded(child: Text(user.fullName, style: const TextStyle(fontWeight: FontWeight.bold))),
            if (isBlocked)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red[100],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  l10n.blockedStatus,
                  style: TextStyle(color: Colors.red[700], fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('${user.role.name.toUpperCase()} • ${user.phoneNumber}'),
            if (isBlocked && user.rejectionReason != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '${l10n.blockReason}: ${user.rejectionReason}',
                  style: const TextStyle(color: Colors.red, fontSize: 12, fontStyle: FontStyle.italic),
                ),
              ),
          ],
        ),
        trailing: user.role == UserRole.admin 
          ? null 
          : ElevatedButton(
              onPressed: () {
                if (isBlocked) {
                  _unblockUser(context, user, l10n);
                } else {
                  _showBlockDialog(context, user, l10n);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: isBlocked ? AppColors.primaryGreen : Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              child: Text(isBlocked ? l10n.approve : l10n.blockUser),
            ),
      ),
    );
  }

  void _showBlockDialog(BuildContext context, User user, AppLocalizations l10n) {
    final reasonController = TextEditingController();
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.blockUser),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.reasonForBlocking),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              decoration: InputDecoration(
                hintText: l10n.enterReason,
                border: const OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () async {
              final reason = reasonController.text.trim();
              if (reason.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.pleaseFillFields)),
                );
                return;
              }

              final res = await userProvider.updateStatus(user.id, 'blocked', rejectionReason: reason);
              if (ctx.mounted) Navigator.pop(ctx);
              
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(res['message'] != null ? ErrorMapper.map(context, res['message']) : l10n.userBlocked)),
                );
                userProvider.fetchAllUsers(); // Refresh list
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: Text(l10n.ok),
          ),
        ],
      ),
    );
  }

  void _unblockUser(BuildContext context, User user, AppLocalizations l10n) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final res = await userProvider.updateStatus(user.id, 'approved');
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res['message'] != null ? ErrorMapper.map(context, res['message']) : l10n.userUnblocked)),
      );
      userProvider.fetchAllUsers(); // Refresh list
    }
  }
}





