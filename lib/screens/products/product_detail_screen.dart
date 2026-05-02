import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_app/models/product_model.dart';
import 'package:mobile_app/providers/user_provider.dart';
import 'package:mobile_app/providers/product_provider.dart';
import 'package:mobile_app/screens/chat/chat_screen.dart';
import 'package:mobile_app/theme/app_colors.dart';
import 'package:mobile_app/network/api_service.dart';
import 'package:mobile_app/l10n/app_localizations.dart';
import 'package:mobile_app/models/user_model.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';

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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.pleaseLogin)));
      return;
    }

    final qty = double.tryParse(_quantityController.text) ?? 0;
    if (qty <= 0 || qty > widget.product.quantity) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.invalidQuantity)));
      return;
    }

    if (qty < 10) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.minOrderRequired)));
      return;
    }

    await _showPaymentVerificationDialog();
  }

  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label copied to clipboard')),
    );
  }

  Future<void> _showPaymentVerificationDialog() async {
    final l10n = AppLocalizations.of(context)!;
    final seller = widget.product.owner;
    
    Uint8List? screenshotBytes;
    final ImagePicker picker = ImagePicker();

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Payment Verification'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Please make the payment to the seller and upload the screenshot below.',
                  style: TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 16),
                _bankInfoTile('Bank Name', seller?.bankName ?? 'N/A', Icons.account_balance),
                _bankInfoTile(
                  'Account Number', 
                  seller?.accountNumber ?? 'N/A', 
                  Icons.numbers,
                  onCopy: seller?.accountNumber != null ? () => _copyToClipboard(seller!.accountNumber!, 'Account Number') : null,
                ),
                _bankInfoTile(
                  'Phone Number', 
                  seller?.phoneNumber ?? 'N/A', 
                  Icons.phone,
                  onCopy: seller?.phoneNumber != null ? () => _copyToClipboard(seller!.phoneNumber, 'Phone Number') : null,
                ),
                const Divider(height: 32),
                const Text('Payment Screenshot:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () async {
                    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
                    if (image != null) {
                      final bytes = await image.readAsBytes();
                      setDialogState(() => screenshotBytes = bytes);
                    }
                  },
                  child: Container(
                    height: 150,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.grey[50],
                    ),
                    child: screenshotBytes == null
                        ? const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_a_photo_outlined, size: 40, color: Colors.grey),
                              Text('Click to upload screenshot', style: TextStyle(color: Colors.grey)),
                            ],
                          )
                        : Image.memory(screenshotBytes!, fit: BoxFit.cover),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: screenshotBytes == null ? null : () async {
                Navigator.pop(ctx);
                await _performOrderPlacement(screenshotBytes);
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGreen, foregroundColor: Colors.white),
              child: const Text('Confirm & Place Order'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bankInfoTile(String label, String value, IconData icon, {VoidCallback? onCopy}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              ],
            ),
          ),
          if (onCopy != null)
            IconButton(
              icon: const Icon(Icons.copy, size: 18, color: AppColors.primaryGreen),
              onPressed: onCopy,
              tooltip: 'Copy',
            ),
        ],
      ),
    );
  }

  Future<void> _performOrderPlacement(Uint8List? screenshot) async {
    final l10n = AppLocalizations.of(context)!;
    final user = Provider.of<UserProvider>(context, listen: false).currentUser;
    final qty = double.tryParse(_quantityController.text) ?? 0;

    setState(() => _isProcessing = true);
    try {
      final response = await Provider.of<ProductProvider>(
        context,
        listen: false,
      ).confirmOrder(
        buyerId: user!.id,
        sellerId: widget.product.userId,
        productId: widget.product.id,
        quantity: qty,
        totalPrice: _totalPrice,
        screenshotBytes: screenshot,
      );

      if (mounted) {
        if (response['success'] == true) {
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: Text(l10n.orderConfirmedStock),
              content: Text('Your order for ${widget.product.name} has been placed successfully.'),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    if (!widget.isInline) {
                      Navigator.pop(context);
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
            SnackBar(content: Text('${l10n.error}: ${response['message']}')),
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
                if (Provider.of<UserProvider>(context, listen: false).currentUser?.id != widget.product.userId &&
                    Provider.of<UserProvider>(context, listen: false).currentUser?.role != UserRole.farmer) ...[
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





