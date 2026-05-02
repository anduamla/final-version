import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mobile_app/providers/transaction_provider.dart';
import 'package:mobile_app/providers/user_provider.dart';
import 'package:mobile_app/l10n/app_localizations.dart';
import 'package:mobile_app/theme/app_colors.dart';

class TransporterDutyTab extends StatefulWidget {
  const TransporterDutyTab({super.key});

  @override
  State<TransporterDutyTab> createState() => _TransporterDutyTabState();
}

class _TransporterDutyTabState extends State<TransporterDutyTab> {
  @override
  void initState() {
    super.initState();
    _fetchAssignedJobs();
  }

  void _fetchAssignedJobs() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = Provider.of<UserProvider>(context, listen: false).currentUser;
      if (user != null) {
        Provider.of<TransactionProvider>(context, listen: false)
            .fetchAssignedOrders(user.id);
      }
    });
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final transactionProvider = Provider.of<TransactionProvider>(context);
    final l10n = AppLocalizations.of(context)!;

    return RefreshIndicator(
      onRefresh: () async {
        final user = Provider.of<UserProvider>(context, listen: false).currentUser;
        if (user != null) {
          await transactionProvider.fetchAssignedOrders(user.id);
        }
      },
      child: transactionProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : transactionProvider.orders.isEmpty
              ? _buildEmptyState(l10n)
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: transactionProvider.orders.length,
                  itemBuilder: (context, index) {
                    final order = transactionProvider.orders[index];
                    return _buildJobCard(context, order, l10n);
                  },
                ),
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return ListView(
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.3),
        const Icon(Icons.assignment_outlined, size: 80, color: Colors.grey),
        const SizedBox(height: 16),
        Center(
          child: Text(
            l10n.noOrdersFound, // Or add a specific "No assigned jobs" key
            style: const TextStyle(fontSize: 18, color: Colors.grey),
          ),
        ),
      ],
    );
  }

  Widget _buildJobCard(BuildContext context, Transaction order, AppLocalizations l10n) {
    final dateFormatter = DateFormat('MMM dd, yyyy');

    Color statusColor = Colors.blue;
    if (order.deliveryStatus == 'shipped') statusColor = Colors.green;
    if (order.deliveryStatus == 'delivered') statusColor = AppColors.primaryGreen;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Job #${order.id}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    order.deliveryStatus.toUpperCase(),
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Text(
              order.productName,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _iconDetail(Icons.inventory_2_outlined, '${order.quantity} ${order.unit}'),
            _iconDetail(Icons.location_on_outlined, '${order.productRegion ?? ""}, ${order.productZone ?? ""}'),
            const Divider(height: 24),
            Text(
              isAmharic(context) ? "የሻጭ መረጃ" : "SELLER CONTACT",
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.primaryGreen.withValues(alpha: 0.1),
                  child: const Icon(Icons.person, color: AppColors.primaryGreen),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(order.partnerName ?? 'Seller', style: const TextStyle(fontWeight: FontWeight.bold)),
                      if (order.partnerPhone != null)
                        Text(order.partnerPhone!, style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
                if (order.partnerPhone != null)
                  IconButton(
                    onPressed: () => _makePhoneCall(order.partnerPhone!),
                    icon: const Icon(Icons.call, color: AppColors.primaryGreen),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '${l10n.dateLabel}: ${dateFormatter.format(order.date)}',
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _iconDetail(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }

  bool isAmharic(BuildContext context) {
    return Localizations.localeOf(context).languageCode == 'am';
  }
}





