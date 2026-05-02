import 'package:flutter/material.dart';
import 'package:mobile_app/utils/error_mapper.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:mobile_app/providers/transaction_provider.dart';
import 'package:mobile_app/providers/user_provider.dart';
import 'package:mobile_app/providers/chat_provider.dart';
import 'package:mobile_app/l10n/app_localizations.dart';
import 'package:mobile_app/theme/app_colors.dart';

class UnassignedOrdersList extends StatefulWidget {
  const UnassignedOrdersList({super.key});

  @override
  State<UnassignedOrdersList> createState() => _UnassignedOrdersListState();
}

class _UnassignedOrdersListState extends State<UnassignedOrdersList> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TransactionProvider>(context, listen: false)
          .fetchUnassignedOrders();
    });
  }

  Future<void> _requestToPick(BuildContext context, Transaction order, AppLocalizations l10n) async {
    final user = Provider.of<UserProvider>(context, listen: false).currentUser;
    if (user == null) return;

    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    
    // Construct system message specific for requesting pick up
    final messageText = '[SYS_MSG:PICK_REQUEST]\n'
        'ORDER_ID:${order.id}\n'
        'TRANSPORTER_ID:${user.id}\n'
        'TRANSPORTER_NAME:${user.fullName}\n'
        'TRANSPORTER_PHONE:${user.phoneNumber}\n'
        'TRANSPORTER_PLATE:${user.carPlateNumber ?? "N/A"}\n'
        'PRODUCT:${order.productName}\n'
        'QTY:${order.quantity} ${order.unit}\n'
        'BUYER_ID:${order.buyerId}\n'
        'BUYER_NAME:${order.buyerName ?? "N/A"}\n'
        'BUYER_PHONE:${order.buyerPhone ?? "N/A"}\n'
        'BUYER_ZONE:${order.buyerZone ?? "N/A"}';

    try {
      final res = await chatProvider.sendMessage(
        senderId: user.id,
        receiverId: order.sellerId, // order.sellerId because we want to tell the seller
        text: messageText,
      );

      if (res['success'] == true && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.requestToPickSuccess),
            backgroundColor: AppColors.primaryGreen,
          ),
        );
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(res['message'] ?? 'Failed to send request'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(ErrorMapper.map(context, e.toString())),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final transactionProvider = Provider.of<TransactionProvider>(context);
    final l10n = AppLocalizations.of(context)!;

    return RefreshIndicator(
      onRefresh: () async {
        await transactionProvider.fetchUnassignedOrders();
      },
      child: transactionProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : transactionProvider.unassignedOrders.isEmpty
              ? _buildEmptyState(l10n)
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: transactionProvider.unassignedOrders.length,
                  itemBuilder: (context, index) {
                    final order = transactionProvider.unassignedOrders[index];
                    return _buildOrderCard(context, order, l10n);
                  },
                ),
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return ListView(
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.3),
        const Icon(Icons.inbox, size: 80, color: Colors.grey),
        const SizedBox(height: 16),
        Center(
          child: Text(
            l10n.unassignedOrders,
            style: const TextStyle(fontSize: 18, color: Colors.grey),
          ),
        ),
      ],
    );
  }

  Widget _buildOrderCard(BuildContext context, Transaction order, AppLocalizations l10n) {
    final dateFormatter = DateFormat('MMM dd, yyyy - hh:mm a');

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
                Expanded(
                  child: Row(
                    children: [
                      _locationBadge(l10n.startLocation, order.sellerZone ?? l10n.unknown),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4),
                        child: Icon(Icons.arrow_forward, size: 14, color: Colors.grey),
                      ),
                      _locationBadge(l10n.destination, order.buyerZone ?? l10n.unknown),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    l10n.pendingStatus.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.orange,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              order.productName,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(l10n.quantityLabel(order.quantity.toString(), order.unit)),
            const SizedBox(height: 4),
            Text(
              l10n.totalPriceLabel(order.totalPrice.toString()),
              style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryGreen),
            ),
            const SizedBox(height: 12),
            if (order.productRegion != null || order.productZone != null) 
              Row(
                children: [
                   const Icon(Icons.location_on, size: 16, color: Colors.grey),
                   const SizedBox(width: 4),
                   Expanded(
                     child: Text(
                       '${order.productRegion ?? ""}${order.productRegion != null && order.productZone != null ? ", " : ""}${order.productZone ?? ""}',
                       style: const TextStyle(color: Colors.grey, fontSize: 13),
                     ),
                   ),
                ],
              ),
            const SizedBox(height: 4),
            if (order.partnerName != null) 
              Row(
                children: [
                   const Icon(Icons.person, size: 16, color: Colors.grey),
                   const SizedBox(width: 4),
                   Text(
                     l10n.sellerLabel(order.partnerName!),
                     style: const TextStyle(color: Colors.grey, fontSize: 13),
                   ),
                ],
              ),
            const SizedBox(height: 8),
            Text(
              dateFormatter.format(order.date),
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const Divider(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _requestToPick(context, order, l10n),
                icon: const Icon(Icons.local_shipping, size: 18),
                label: Text(l10n.requestToPick),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _locationBadge(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(fontSize: 9, color: Colors.grey, fontWeight: FontWeight.bold),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}





