import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_app/l10n/app_localizations.dart';
import '../../providers/user_provider.dart';
import '../../services/api_service.dart';
import '../../utils/app_colors.dart';
import '../../models/user.dart';

class TransactionHistoryTab extends StatefulWidget {
  final bool isInline;
  final VoidCallback? onBack;

  const TransactionHistoryTab({super.key, this.isInline = false, this.onBack});

  @override
  State<TransactionHistoryTab> createState() => _TransactionHistoryTabState();
}

class _TransactionHistoryTabState extends State<TransactionHistoryTab> {
  List<dynamic> _transactions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchTransactions();
  }

  Future<void> _fetchTransactions() async {
    final user = Provider.of<UserProvider>(context, listen: false).currentUser;
    if (user == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    try {
      final buyerResponse = await ApiService.getOrders(user.id, 'buyer');
      List<dynamic> combined = [];

      if (buyerResponse['success'] == true && buyerResponse['orders'] != null) {
        combined.addAll(buyerResponse['orders']);
      }

      // Consumers ONLY buy. Do not fetch seller records for consumer role.
      if (user.role != UserRole.consumer) {
        final sellerResponse = await ApiService.getOrders(user.id, 'seller');
        if (sellerResponse['success'] == true &&
            sellerResponse['orders'] != null) {
          combined.addAll(sellerResponse['orders']);
        }
      }

      combined.sort((a, b) {
        final dateA = a['transaction_date'] ?? a['created_at'] ?? '';
        final dateB = b['transaction_date'] ?? b['created_at'] ?? '';
        return dateB.compareTo(dateA);
      });

      setState(() {
        _transactions = combined;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Error fetching transaction history: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final user = Provider.of<UserProvider>(context).currentUser;

    if (user == null) {
      return Center(child: Text(l10n.pleaseLogin));
    }

    double totalBought = 0;
    double totalSold = 0;

    for (var tx in _transactions) {
      final isBought = tx['buyer_id'] == user.id;
      final price = double.tryParse(tx['total_price'].toString()) ?? 0;
      if (isBought) {
        totalBought += price;
      } else {
        totalSold += price;
      }
    }

    final isConsumer = user.role == UserRole.consumer;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.transactionHistory),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        leading: widget.isInline
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: widget.onBack,
              )
            : null,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildSummaryCards(totalBought, totalSold, l10n, isConsumer),
                Expanded(
                  child: _transactions.isEmpty
                      ? Center(child: Text(l10n.noTransactionsFound))
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _transactions.length,
                          itemBuilder: (context, index) {
                            final tx = _transactions[index];
                            final isBought = tx['buyer_id'] == user.id;

                            // Format date string safely
                            String dateStr = '';
                            final dateVal =
                                tx['transaction_date'] ?? tx['created_at'];
                            if (dateVal != null) {
                              try {
                                dateStr = dateVal.split(' ')[0];
                              } catch (_) {
                                dateStr = dateVal;
                              }
                            }

                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 2,
                              child: ListTile(
                                leading: Icon(
                                  isBought
                                      ? Icons.arrow_downward
                                      : Icons.arrow_upward,
                                  color: isBought ? Colors.red : Colors.green,
                                ),
                                title: Text(
                                  tx['product_name'] ?? 'Unknown Product',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(
                                  '${tx['quantity']} ${tx['unit'] ?? ''} • $dateStr',
                                ),
                                trailing: Text(
                                  '${double.tryParse(tx['total_price'].toString())?.toStringAsFixed(0) ?? 0} ${l10n.birr}',
                                  style: TextStyle(
                                    color: isBought ? Colors.red : Colors.green,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildSummaryCards(
    double totalBought,
    double totalSold,
    AppLocalizations l10n,
    bool isConsumer,
  ) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Expanded(
            child: _buildCard(
              title: l10n.totalBought,
              amount: totalBought,
              color: Colors.red.shade100,
              textColor: Colors.red.shade900,
              l10n: l10n,
            ),
          ),
          if (!isConsumer) ...[
            const SizedBox(width: 16),
            Expanded(
              child: _buildCard(
                title: l10n.totalSold,
                amount: totalSold,
                color: Colors.green.shade100,
                textColor: Colors.green.shade900,
                l10n: l10n,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCard({
    required String title,
    required double amount,
    required Color color,
    required Color textColor,
    required AppLocalizations l10n,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${amount.toStringAsFixed(0)} ${l10n.birr}',
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
        ],
      ),
    );
  }
}
