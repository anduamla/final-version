import 'package:flutter/material.dart';
import 'package:mobile_app/utils/error_mapper.dart';
import 'package:flutter/foundation.dart'; // Required for kIsWeb
import 'package:provider/provider.dart';
import 'package:mobile_app/l10n/app_localizations.dart';
import 'package:ethiopian_datetime/ethiopian_datetime.dart';
import 'package:mobile_app/providers/user_provider.dart';
import 'package:mobile_app/providers/language_provider.dart';
import 'package:mobile_app/network/api_service.dart';
import 'package:mobile_app/theme/app_colors.dart';
import 'package:mobile_app/models/user_model.dart';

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
    if (!mounted) return;
    final user = Provider.of<UserProvider>(context, listen: false).currentUser;
    if (user == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    try {
      final buyerResponse = await ApiService.getOrders(user.id, 'buyer');
      List<dynamic> combined = [];

      if (buyerResponse['success'] == true && buyerResponse['data'] != null) {
        combined.addAll(buyerResponse['data']);
      }

      if (user.role != UserRole.consumer) {
        final sellerResponse = await ApiService.getOrders(user.id, 'seller');
        if (sellerResponse['success'] == true &&
            sellerResponse['data'] != null) {
          combined.addAll(sellerResponse['data']);
        }
      }

      combined.sort((a, b) {
        final dateA = a['transaction_date'] ?? a['created_at'] ?? '';
        final dateB = b['transaction_date'] ?? b['created_at'] ?? '';
        return dateB.compareTo(dateA);
      });

      if (!mounted) return;
      setState(() {
        _transactions = combined;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Error fetching transaction history: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleDeleteTransactions(String dateKey, bool isBought) async {
    final user = Provider.of<UserProvider>(context, listen: false).currentUser;
    if (user == null) return;

    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteHistory),
        content: Text(l10n.confirmDeleteHistory(dateKey)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.back),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              l10n.deleteHistory.split(' ').first,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final role = isBought ? 'buyer' : 'seller';
      final result = await ApiService.deleteTransactions(
        userId: user.id,
        role: role,
        date: dateKey,
      );

      if (result['success'] == true) {
        await _fetchTransactions();
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(result['message'] != null ? ErrorMapper.map(context, result['message']) : l10n.deleteFailed)),
          );
        }
      }
    } catch (e) {
      debugPrint("Error deleting transactions: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _formatDateStr(String dateVal) {
    String dateStr = 'Unknown';
    try {
      dateStr = dateVal.split(' ')[0];
    } catch (_) {
      dateStr = dateVal;
    }
    return dateStr;
  }

  String _getAmharicMonth(int month) {
    const months = ["መስከረም", "ጥቅምት", "ኅዳር", "ታኅሣሥ", "ጥር", "የካቲት", "መጋቢት", "ሚያዝያ", "ግንቦት", "ሰኔ", "ሐምሌ", "ነሐሴ", "ጳጉሜ"];
    return months[month - 1];
  }

  String _getEnglishMonth(int month) {
    const months = ["September", "October", "November", "December", "January", "February", "March", "April", "May", "June", "July", "August", "Pagume"];
    return months[month - 1];
  }

  String _buildEthiopianDate(String dateKey, bool isAmharic) {
    if (dateKey == 'Unknown' || dateKey.isEmpty) {
      return isAmharic ? "ያልታወቀ ቀን" : "UNKNOWN DATE";
    }
    try {
      final date = DateTime.parse(dateKey);
      final ethiopianDate = date.convertToEthiopian();
      return isAmharic
          ? "${_getAmharicMonth(ethiopianDate.month)} ${ethiopianDate.day} / ${ethiopianDate.year} ዓ.ም"
          : "${_getEnglishMonth(ethiopianDate.month).toUpperCase()} ${ethiopianDate.day} / ${ethiopianDate.year} E.C";
    } catch (e) {
      return dateKey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final user = Provider.of<UserProvider>(context).currentUser;
    final langProvider = Provider.of<LanguageProvider>(context);
    final isAmharic = langProvider.currentLocale.languageCode == 'am';

    if (user != null && _transactions.isEmpty && !_isLoading) {
      Future.delayed(Duration.zero, () {
        if (mounted) _fetchTransactions();
      });
    }

    final body = _transactions.isEmpty
        ? Center(child: Text(l10n.noTransactionsFound))
        : CustomScrollView(
            slivers: [
              SliverPadding(
                padding: EdgeInsets.all(kIsWeb ? 24.0 : 16.0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    children: _buildTransactionCards(user!, isAmharic, l10n),
                  ),
                ),
              ),
            ],
          );

    if (widget.isInline) {
      return Container(
        color: Colors.white,
        child: body,
      );
    }

    if (user == null) {
      return Scaffold(
        appBar: _buildAppBar(l10n),
        body: Center(child: Text(l10n.pleaseLogin)),
      );
    }

    if (_isLoading) {
      return Scaffold(
        appBar: _buildAppBar(l10n),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: _buildAppBar(l10n),
      backgroundColor: Colors.white,
      body: body,
    );
  }

  List<Widget> _buildTransactionCards(User user, bool isAmharic, AppLocalizations l10n) {
    Map<String, List<dynamic>> boughtByDate = {};
    Map<String, List<dynamic>> soldByDate = {};

    for (var tx in _transactions) {
      final isBought = tx['buyer_id'] == user.id;
      final dateVal = tx['transaction_date'] ?? tx['created_at'];
      String dateStr = _formatDateStr(dateVal ?? '');

      if (isBought) {
        boughtByDate.putIfAbsent(dateStr, () => []).add(tx);
      } else {
        soldByDate.putIfAbsent(dateStr, () => []).add(tx);
      }
    }

    Set<String> allDates = {...boughtByDate.keys, ...soldByDate.keys};
    List<String> sortedDates = allDates.toList()..sort((a, b) => b.compareTo(a));

    List<Widget> cards = [];
    for (String dateKey in sortedDates) {
      if (boughtByDate.containsKey(dateKey) && boughtByDate[dateKey]!.isNotEmpty) {
        cards.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 24.0),
            child: _buildTransactionCard(
              dateKey: dateKey,
              isAmharic: isAmharic,
              isBought: true,
              transactions: boughtByDate[dateKey]!,
              l10n: l10n,
            ),
          ),
        );
      }
      if (soldByDate.containsKey(dateKey) && soldByDate[dateKey]!.isNotEmpty) {
        cards.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 24.0),
            child: _buildTransactionCard(
              dateKey: dateKey,
              isAmharic: isAmharic,
              isBought: false,
              transactions: soldByDate[dateKey]!,
              l10n: l10n,
            ),
          ),
        );
      }
    }
    return cards;
  }

  PreferredSizeWidget _buildAppBar(AppLocalizations l10n) {
    return AppBar(
      title: Text(l10n.transactionHistory),
      backgroundColor: AppColors.primaryGreen,
      foregroundColor: Colors.white,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () {
          if (widget.onBack != null) {
            widget.onBack!();
          } else {
            Navigator.pop(context);
          }
        },
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: _fetchTransactions,
        ),
      ],
    );
  }

  Widget _buildTransactionCard({
    required String dateKey,
    required bool isAmharic,
    required bool isBought,
    required List<dynamic> transactions,
    required AppLocalizations l10n,
  }) {
    String formattedDate = _buildEthiopianDate(dateKey, isAmharic);
    String headerText = isBought
        ? (isAmharic ? "አጠቃላይ የተገዛ" : "Total Bought")
        : (isAmharic ? "አጠቃላይ የተሸጠ" : "Total Sold");

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFCBE6D0),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F3F4),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    formattedDate,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
                  ),
                ),
                GestureDetector(
                  onTap: () => _handleDeleteTransactions(dateKey, isBought),
                  child: const Padding(
                    padding: EdgeInsets.all(4.0),
                    child: Icon(Icons.delete_outline, color: Colors.redAccent, size: 22),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          IntrinsicWidth(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              margin: const EdgeInsets.only(bottom: 20),
              color: const Color(0xFF9EA9B1),
              child: Center(
                child: Text(
                  headerText,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
              ),
            ),
          ),
          ...transactions.map((tx) {
            String name = tx['product_name'] ?? 'Unknown';
            String quantity = '${tx['quantity']} ${tx['unit'] ?? ''}';
            double priceDouble = double.tryParse(tx['total_price'].toString()) ?? 0;
            String price = '${priceDouble.toStringAsFixed(0)} ${isAmharic ? "ብር" : "Birr"}';

            return LayoutBuilder(
              builder: (context, constraints) {
                bool isVeryNarrow = constraints.maxWidth < 250;
                if (isVeryNarrow) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(quantity, style: const TextStyle(fontSize: 13, color: Colors.black54)),
                            Text(price, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF16A34A))),
                          ],
                        ),
                      ],
                    ),
                  );
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(
                          name,
                          style: const TextStyle(fontSize: 15, color: Colors.black87),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Expanded(
                        flex: 4,
                        child: Text(
                          quantity,
                          style: const TextStyle(fontSize: 15, color: Colors.black87),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          price,
                          textAlign: TextAlign.right,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF16A34A)),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          }),
        ],
      ),
    );
  }
}





