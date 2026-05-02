import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_app/providers/user_provider.dart';
import 'package:mobile_app/models/user_model.dart';
import 'package:mobile_app/theme/app_colors.dart';
import 'package:mobile_app/l10n/app_localizations.dart';

class AdminTradersListPage extends StatefulWidget {
  const AdminTradersListPage({super.key});

  @override
  State<AdminTradersListPage> createState() => _AdminTradersListPageState();
}

class _AdminTradersListPageState extends State<AdminTradersListPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<UserProvider>(context, listen: false).fetchAllUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final traders = userProvider.allUsers.where((u) => u.role == UserRole.trader && u.status == 'approved').toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Active Traders'),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: userProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : traders.isEmpty
              ? const Center(child: Text('No active traders found.'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: traders.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final trader = traders[index];
                    return _buildTraderCard(context, trader);
                  },
                ),
    );
  }

  Widget _buildTraderCard(BuildContext context, User user) {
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
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(user.phoneNumber),
            Text('${user.region ?? "No Region"} • ${user.zone ?? "No Zone"}', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
          ],
        ),
        trailing: const Icon(Icons.verified, color: AppColors.primaryGreen, size: 20),
      ),
    );
  }
}
