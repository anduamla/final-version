import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/user_provider.dart';
import '../providers/product_provider.dart';
import 'chat_screen.dart';
import '../utils/app_colors.dart';
import '../services/api_service.dart';
import 'package:mobile_app/l10n/app_localizations.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  final bool isInline;
  final VoidCallback? onBack;
  final void Function(int, String, [Product?])? onChatOpen;

  const ProductDetailScreen({
    super.key,
    required this.product,
    this.isInline = false,
    this.onBack,
    this.onChatOpen,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final _quantityController = TextEditingController();
  final _negotiatedPriceController = TextEditingController();
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _quantityController.text = "1";
    _negotiatedPriceController.text = widget.product.price.toStringAsFixed(0);
  }

  double get _totalPrice {
    final qty = double.tryParse(_quantityController.text) ?? 0;
    final price = double.tryParse(_negotiatedPriceController.text) ?? 0;
    return qty * price;
  }

  Future<void> _handleConfirmOrder() async {
    final l10n = AppLocalizations.of(context)!;
    final user = Provider.of<UserProvider>(context, listen: false).currentUser;
    if (user == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.pleaseLogin)));
      return;
    }

    final qty = double.tryParse(_quantityController.text) ?? 0;
    if (qty <= 0 || qty > widget.product.quantity) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.invalidQuantity)));
      return;
    }

    setState(() => _isProcessing = true);
    try {
      final response =
          await Provider.of<ProductProvider>(
            context,
            listen: false,
          ).confirmOrder(
            buyerId: user.id,
            sellerId: widget.product.userId,
            productId: widget.product.id,
            quantity: qty,
            totalPrice: _totalPrice,
          );

      if (mounted) {
        if (response['success'] == true) {
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: Text(l10n.orderConfirmedStock),
              content: Text(
                'Your order for ${widget.product.name} has been placed successfully.',
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context); // Close dialog
                    if (!widget.isInline) {
                      Navigator.pop(context); // Go back if not inline
                    } else if (widget.onBack != null) {
                      widget.onBack!();
                    }
                  },
                  child: Text(l10n.ok),
                ),
              ],
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${l10n.errorPrefix}: ${response['message']}'),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.transactionFailed}: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final content = SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.isInline)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: AppColors.primaryGreen,
              child: Row(
                children: [
                  if (widget.onBack != null)
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: widget.onBack,
                    ),
                  const SizedBox(width: 8),
                  Text(
                    widget.product.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          LayoutBuilder(
            builder: (context, constraints) {
              double imageHeight = 300;
              if (MediaQuery.of(context).size.height < 600) imageHeight = 200;
              return Container(
                height: imageHeight,
                width: double.infinity,
                decoration: BoxDecoration(color: Colors.grey[100]),
                padding: const EdgeInsets.all(16),
                child: widget.product.imagePath != null
                    ? Center(
                        child: Image.network(
                          "${ApiService.imageBaseUrl}/${widget.product.imagePath}",
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(
                                Icons.inventory,
                                size: 80,
                                color: Colors.grey,
                              ),
                        ),
                      )
                    : const Icon(Icons.inventory, size: 80, color: Colors.grey),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      widget.product.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      l10n.pricePerUnit(
                        widget.product.price,
                        widget.product.unit,
                      ),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  widget.product.category,
                  style: const TextStyle(
                    color: AppColors.primaryGreen,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Divider(height: 32),
                Text(
                  l10n.description,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.product.description ?? 'No description provided.',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 24),
                _infoRow(
                  Icons.location_on_outlined,
                  l10n.region,
                  '${widget.product.region ?? "Unknown"}, ${widget.product.zone ?? "Unknown"}',
                ),
                _infoRow(
                  Icons.inventory_2_outlined,
                  l10n.availableProducts,
                  '${widget.product.quantity} ${widget.product.unit}',
                ),
                _infoRow(
                  Icons.person_outline,
                  l10n.fullName,
                  widget.product.owner?.fullName ?? 'Agri User',
                ),
                _infoRow(
                  Icons.phone_outlined,
                  'ስልክ (Phone)',
                  widget.product.owner?.phoneNumber ?? 'N/A',
                ),
                const Divider(height: 48),
                if (Provider.of<UserProvider>(
                      context,
                      listen: false,
                    ).currentUser?.id !=
                    widget.product.userId) ...[
                  Text(
                    l10n.negotiateAndBuy,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _quantityController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: l10n.amountToBuy,
                            border: const OutlineInputBorder(),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextField(
                          controller: _negotiatedPriceController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: l10n.agreedPrice,
                            border: const OutlineInputBorder(),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primaryGreen.withAlpha(25),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${l10n.totalLabel}:',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${_totalPrice.toStringAsFixed(0)} ብር',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            if (widget.onChatOpen != null) {
                              widget.onChatOpen!(
                                widget.product.userId,
                                widget.product.owner?.fullName ?? 'Seller',
                                widget.product,
                              );
                            } else {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ChatScreen(
                                    otherUserId: widget.product.userId,
                                    otherUserName:
                                        widget.product.owner?.fullName ??
                                        'Seller',
                                    product: widget.product,
                                  ),
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.chat_bubble_outline),
                          label: Text(l10n.negotiateChat),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            foregroundColor: AppColors.primaryGreen,
                            side: const BorderSide(
                              color: AppColors.primaryGreen,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _isProcessing ? null : _handleConfirmOrder,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryGreen,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.all(16),
                          ),
                          child: _isProcessing
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : Text(
                                  l10n.confirmOrder,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );

    if (widget.isInline) return content;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product.name),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: content,
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 8),
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value),
        ],
      ),
    );
  }
}
