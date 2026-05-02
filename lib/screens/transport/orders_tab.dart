import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:mobile_app/l10n/app_localizations.dart';
import 'package:mobile_app/providers/transaction_provider.dart';
import 'package:mobile_app/providers/user_provider.dart';
import 'package:mobile_app/providers/chat_provider.dart';
import 'package:mobile_app/theme/app_colors.dart';
import 'package:mobile_app/network/api_service.dart';
import 'package:mobile_app/utils/error_mapper.dart';
import 'package:mobile_app/models/user_model.dart';
import 'transport_matching_page.dart';

class OrdersTab extends StatefulWidget {
  const OrdersTab({super.key});

  @override
  State<OrdersTab> createState() => _OrdersTabState();
}

class _OrdersTabState extends State<OrdersTab> {
  int _selectedTab = 0; // 0: Orders (Sold), 1: My Orders (Bought)

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  void _fetchOrders() {
    Future.microtask(() {
      final user = Provider.of<UserProvider>(
        context,
        listen: false,
      ).currentUser;
      if (user != null) {
        final role = user.role == UserRole.consumer ? 'buyer' : 'both';
        final transProvider = Provider.of<TransactionProvider>(
          context,
          listen: false,
        );
        // Only show loading if we don't have orders yet
        transProvider.fetchOrders(user.id, role, silent: transProvider.orders.isNotEmpty);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final transactionProvider = Provider.of<TransactionProvider>(context);
    final user = Provider.of<UserProvider>(context).currentUser;
    final l10n = AppLocalizations.of(context)!;

    if (user == null) return Center(child: Text(l10n.pleaseLogin));

    final isSeller = user.role != UserRole.consumer;

    // Filter based on selected tab
    final displayOrders = transactionProvider.orders.where((o) {
      if (_selectedTab == 0) {
        // "Orders" Tab -> Show items sold by the user
        final isSellerOfOrder = o.sellerId == user.id;
        if (isSellerOfOrder) {
          // Only show active sales (pending or processing)
          // Once picked up (shipped), it is removed from this list.
          return o.deliveryStatus == 'pending' || 
                 o.deliveryStatus == 'processing';
        }
        return false;
      } else {
        // "My Orders" Tab -> Show items bought by the user
        return o.buyerId == user.id;
      }
    }).toList();

    return Column(
      children: [
        _buildTabSelector(l10n),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async => _fetchOrders(),
            child: transactionProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : displayOrders.isEmpty
                ? _buildEmptyState(_selectedTab == 0, l10n)
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: displayOrders.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final order = displayOrders[index];
                      return _buildOrderCard(order, isSeller, l10n, user);
                    },
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildTabSelector(AppLocalizations l10n) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _buildTabItem(0, l10n.orders),
          _buildTabItem(1, l10n.myOrders),
        ],
      ),
    );
  }

  Widget _buildTabItem(int index, String label) {
    final isSelected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    )
                  ]
                : [],
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? AppColors.primaryGreen : Colors.grey[600],
              ),
            ),
          ),
        ),
      ),
    );

  }

  Widget _buildEmptyState(bool isSoldView, AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.assignment_outlined, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            isSoldView ? l10n.noOrdersReceived : l10n.noOrdersPlaced,
            style: const TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }


  Widget _buildOrderCard(
    Transaction order,
    bool isSeller,
    AppLocalizations l10n,
    User? user,
  ) {
    final dateStr = DateFormat('MMM dd, yyyy HH:mm').format(order.date);
    // If current user is the seller of this specific order, show seller UI.
    final bool isSellerOfThisOrder = order.sellerId == user?.id;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey[200]!),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    order.productName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                if (isSellerOfThisOrder)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(order.status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      order.status.toUpperCase(),
                      style: TextStyle(
                        color: _getStatusColor(order.status),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: (order.deliveryStatus == 'shipped' ? Colors.blue : Colors.orange).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      order.deliveryStatus == 'shipped' 
                          ? l10n.pickedUpStatus.toUpperCase() 
                          : l10n.pendingStatus.toUpperCase(),
                      style: TextStyle(
                        color: order.deliveryStatus == 'shipped' ? Colors.blue : Colors.orange,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              isSellerOfThisOrder
                  ? l10n.buyerLabel(order.partnerName ?? 'User')
                  : l10n.sellerLabel(order.partnerName ?? 'Seller'),
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
            ),
            if (isSellerOfThisOrder || user?.role == UserRole.transporter) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.person_outline, size: 14, color: Colors.blue),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                "Buyer: ${order.buyerName ?? 'N/A'}",
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.phone_outlined, size: 14, color: Colors.blue),
                            const SizedBox(width: 4),
                            Text(
                              "Phone: ${order.buyerPhone ?? 'N/A'}",
                              style: const TextStyle(fontSize: 13),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _showAddressDialog(context, order),
                    icon: const Icon(Icons.location_on, size: 16),
                    label: const Text("View Address", style: TextStyle(fontSize: 12)),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                      minimumSize: const Size(0, 32),
                    ),
                  ),
                ],
              ),
            ],
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.quantityLabel(order.quantity, order.unit),
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.totalPriceLabel(order.totalPrice),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryGreen,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
                Text(
                  dateStr,
                  style: TextStyle(color: Colors.grey[400], fontSize: 12),
                ),
              ],
            ),
            if (isSellerOfThisOrder && order.paymentScreenshot != null) ...[
              const SizedBox(height: 12),
              InkWell(
                onTap: () => _showPaymentImage(context, order.paymentScreenshot!),
                child: Container(
                  height: 100,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    image: DecorationImage(
                      image: NetworkImage("${ApiService.imageBaseUrl}/${order.paymentScreenshot}"),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [Colors.black.withOpacity(0.6), Colors.transparent],
                      ),
                    ),
                    alignment: Alignment.bottomLeft,
                    padding: const EdgeInsets.all(8),
                    child: const Row(
                      children: [
                        Icon(Icons.image, color: Colors.white, size: 16),
                        SizedBox(width: 4),
                        Text(
                          'Payment Proof (View Full)',
                          style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            if (isSellerOfThisOrder) ...[
              if (order.deliveryStatus == 'pending') ...[
                const Divider(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _openTransportMatching(context, order, user, l10n),
                    icon: const Icon(Icons.local_shipping, size: 20),
                    label: Text(l10n.pickUp),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ] else if (order.deliveryStatus == 'processing') ...[
                const Divider(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _openTransportMatching(context, order, user, l10n),
                        icon: const Icon(Icons.swap_horiz, size: 18),
                        label: Text(l10n.assignOtherTransporter),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.grey[700],
                          side: BorderSide(color: Colors.grey[300]!),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _confirmPickedUp(context, order, l10n),
                        icon: const Icon(Icons.check_circle_outline, size: 18),
                        label: Text(l10n.confirmPickedUp),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[600],
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ] else if (order.deliveryStatus == 'shipped') ...[
                // No buttons shown as per user request to remove all buttons after picked up
              ],
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _openTransportMatching(
    BuildContext context,
    Transaction order,
    User? currentUser,
    AppLocalizations l10n,
  ) async {
    if (currentUser == null) {
      debugPrint("Error: currentUser is null in _openTransportMatching");
      return;
    }
    
    try {
      final String startLocation = "${currentUser.wereda ?? ''}, ${currentUser.zone ?? ''}, ${currentUser.region ?? ''}";
      final String destination = "${order.buyerWereda ?? ''}, ${order.buyerZone ?? ''}, ${order.buyerRegion ?? ''}";

      final result = await showModalBottomSheet<Map<String, dynamic>>(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (context) => TransportMatchingPage(
          productId: order.productId,
          productName: order.productName,
          transactionId: order.id,
          requesterId: currentUser.id,
          initialQuantity: order.quantity,
          startLocation: startLocation.trim().replaceAll(RegExp(r'^, |, $'), ''),
          destination: destination.trim().replaceAll(RegExp(r'^, |, $'), ''),
        ),
      );

      if (result != null && mounted) {
        debugPrint("Transporter selected: ${result['name']}");
        _showTransporterDetailsPopup(order, result, l10n);
      } else {
        debugPrint("TransportMatchingPage returned null result");
      }
    } catch (e) {
      debugPrint("Error opening TransportMatchingPage: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ErrorMapper.map(context, e.toString()))),
        );
      }
    }
  }
  void _showAddressDialog(BuildContext context, Transaction order) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Buyer Address Information'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _detailRow('Region', order.buyerRegion ?? 'Not specified'),
            _detailRow('Zone', order.buyerZone ?? 'Not specified'),
            _detailRow('Wereda', order.buyerWereda ?? 'Not specified'),
            const SizedBox(height: 16),
            const Text(
              'This information helps the transporter deliver the order accurately.',
              style: TextStyle(fontSize: 12, color: Colors.grey, fontStyle: FontStyle.italic),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGreen, foregroundColor: Colors.white),
            child: const Text('CLOSE'),
          ),
        ],
      ),
    );
  }

  void _showTransporterDetailsPopup(

    Transaction order,
    Map<String, dynamic> transporter,
    AppLocalizations l10n,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.transporterDetails),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _detailRow(l10n.nameLabel, transporter['name'] ?? 'N/A'),
            _detailRow(l10n.phoneLabel, transporter['phone'] ?? 'N/A'),
            _detailRow(l10n.plateLabel, transporter['plate'] ?? 'N/A'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _handleTransporterSelected(order, transporter, l10n);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGreen),
            child: Text(l10n.ok),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("$label: ", style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Future<void> _confirmPickedUp(BuildContext context, Transaction order, AppLocalizations l10n) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.confirmPickedUpTitle),
        content: Text(l10n.confirmPickedUpMessage),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGreen),
            child: Text(l10n.ok),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final res = await Provider.of<TransactionProvider>(context, listen: false)
          .updateDeliveryStatus(order.id, 'shipped');
      
      if (res['success'] == true && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.orderMarkedAsPickedUp)),
        );
      }
    }
  }

  Future<void> _handleTransporterSelected(
    Transaction order,
    Map<String, dynamic> transporter,
    AppLocalizations l10n,
  ) async {
    final userId = Provider.of<UserProvider>(context, listen: false).currentUser?.id;
    if (userId == null) return;

    final buyerId = order.buyerId == userId ? order.sellerId : order.buyerId;
    final transporterId = transporter['id'];
    final name = transporter['name'];
    final phone = transporter['phone'];
    final plate = transporter['plate'];
    final amount = transporter['amount'] ?? 'Negotiable';

    // Send chat message to Buyer
    String msgText = "[SYS_MSG:TRANSPORT_ASSIGNED:${order.productName}:$name:$phone:$plate]";
    if (transporterId != null) {
      msgText += "\n[TRACK_TRANSPORTER:$transporterId:$name]";
    }

    await Provider.of<ChatProvider>(context, listen: false).sendMessage(
      senderId: userId,
      receiverId: buyerId,
      text: msgText,
    );

    // Send assignment info to Transporter as well
    if (transporterId != null) {
      String transporterMsg = "ORDER ASSIGNED: ${order.productName}\n"
          "Quantity: ${order.quantity} ${order.unit}\n"
          "Buyer: ${order.partnerName}\n"
          "Offered Price: $amount ETB\n"
          "Please check your transport requests for details.";
      
      // Let the transporter track (chat with) the buyer
      transporterMsg += "\n[TRACK_TRANSPORTER:$buyerId:${order.partnerName ?? 'Buyer'}]";
      
      await Provider.of<ChatProvider>(context, listen: false).sendMessage(
        senderId: userId,
        receiverId: transporterId,
        text: transporterMsg,
      );
    }

    // Refresh orders and update local state if possible
    await Provider.of<TransactionProvider>(context, listen: false).updateDeliveryStatus(order.id, 'processing', transporterId: transporterId);
    _fetchOrders();
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.transporterAssigned(name))),
      );
    }
  }

  void _showPaymentImage(BuildContext context, String path) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            InteractiveViewer(
              child: Image.network(
                "${ApiService.imageBaseUrl}/$path",
                fit: BoxFit.contain,
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: CircleAvatar(
                backgroundColor: Colors.black54,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }
}





