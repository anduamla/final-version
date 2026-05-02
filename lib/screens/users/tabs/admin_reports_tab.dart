import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_app/providers/user_provider.dart';
import 'package:mobile_app/theme/app_colors.dart';
import 'package:intl/intl.dart';

class AdminReportsTab extends StatefulWidget {
  const AdminReportsTab({super.key});

  @override
  State<AdminReportsTab> createState() => _AdminReportsTabState();
}

class _AdminReportsTabState extends State<AdminReportsTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<UserProvider>(context, listen: false).fetchReports();
    });
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    // final l10n = AppLocalizations.of(context)!; // Unused
    final reports = userProvider.reports;

    if (userProvider.isLoading && reports.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (reports.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.report_off_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              "No reports found",
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    // Group reports by user to handle "Mark as Read" per user as per Provider implementation
    final Map<int, List<dynamic>> userReports = {};
    for (var report in reports) {
      final userId = report['user_id'];
      userReports.putIfAbsent(userId, () => []).add(report);
    }

    final sortedUserIds = userReports.keys.toList();

    return RefreshIndicator(
      onRefresh: () => userProvider.fetchReports(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: sortedUserIds.length,
        itemBuilder: (context, index) {
          final userId = sortedUserIds[index];
          final reportsForUser = userReports[userId]!;
          final firstReport = reportsForUser.first;
          final unreadCount = reportsForUser.where((r) => r['is_read'] == 0 || r['is_read'] == "0").length;

          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 2,
            child: ExpansionTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.primaryGreen.withOpacity(0.1),
                child: Text(
                  firstReport['user_name'][0].toUpperCase(),
                  style: const TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.bold),
                ),
              ),
              title: Text(
                firstReport['user_name'],
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text("${firstReport['user_role']} • ${reportsForUser.length} reports"),
              trailing: unreadCount > 0
                  ? Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                      child: Text(
                        unreadCount.toString(),
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    )
                  : const Icon(Icons.check_circle, color: AppColors.primaryGreen),
              children: [
                const Divider(),
                ...reportsForUser.map((report) => ListTile(
                      title: Text(report['message']),
                      subtitle: Text(
                        report['created_at'] != null
                            ? DateFormat('MMM dd, yyyy HH:mm').format(DateTime.parse(report['created_at']))
                            : "N/A",
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: (report['is_read'] == 1 || report['is_read'] == "1")
                          ? null
                          : const Icon(Icons.mark_email_unread_outlined, size: 18, color: Colors.orange),
                    )),
                if (unreadCount > 0)
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: TextButton.icon(
                      onPressed: () => userProvider.markReportsRead(userId),
                      icon: const Icon(Icons.done_all),
                      label: const Text("Mark all as Read"),
                      style: TextButton.styleFrom(foregroundColor: AppColors.primaryGreen),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
