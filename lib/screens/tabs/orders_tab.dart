import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:mobile_app/l10n/app_localizations.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/user_provider.dart';
import '../../utils/app_colors.dart';
import '../../models/user.dart';

class OrdersTab extends StatefulWidget {
  const OrdersTab({super.key});

  @override
  State<OrdersTab> createState() => _OrdersTabState();
}

class _OrdersTabState extends State<OrdersTab> {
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
        final role = user.role == UserRole.consumer ? 'buyer' : 'seller';
        Provider.of<TransactionProvider>(
          context,
          listen: false,
        ).fetchOrders(user.id, role);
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

    return RefreshIndicator(
      onRefresh: () async => _fetchOrders(),
      child: transactionProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : transactionProvider.orders.isEmpty
          ? _buildEmptyState(isSeller, l10n)
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: transactionProvider.orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final order = transactionProvider.orders[index];
                return _buildOrderCard(order, isSeller, l10n);
              },
            ),
    );
  }

  Widget _buildEmptyState(bool isSeller, AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.assignment_outlined, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            isSeller ? l10n.noOrdersReceived : l10n.noOrdersPlaced,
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
  ) {
    final dateStr = DateFormat('MMM dd, yyyy HH:mm').format(order.date);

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
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              isSeller
                  ? l10n.buyerLabel(order.partnerName ?? 'User')
                  : l10n.sellerLabel(order.partnerName ?? 'Seller'),
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
            ),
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
