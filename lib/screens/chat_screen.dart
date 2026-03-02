import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import 'package:mobile_app/l10n/app_localizations.dart';
import '../providers/chat_provider.dart';
import '../providers/user_provider.dart';
import '../utils/app_colors.dart';
import '../models/product.dart';
import '../providers/product_provider.dart';

class ChatScreen extends StatefulWidget {
  final int otherUserId;
  final String otherUserName;
  final Product? product;

  const ChatScreen({
    super.key,
    required this.otherUserId,
    required this.otherUserName,
    this.product,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _fetchMessages();
    // Poll for new messages every 3 seconds
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      final currentUser = Provider.of<UserProvider>(
        context,
        listen: false,
      ).currentUser;
      if (currentUser != null) {
        Provider.of<ChatProvider>(
          context,
          listen: false,
        ).fetchMessages(currentUser.id, widget.otherUserId);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _fetchMessages() {
    Future.microtask(() {
      final currentUser = Provider.of<UserProvider>(
        context,
        listen: false,
      ).currentUser;
      if (currentUser != null) {
        Provider.of<ChatProvider>(
          context,
          listen: false,
        ).fetchMessages(currentUser.id, widget.otherUserId);
      }
    });
  }

  void _handleSend() async {
    if (_messageController.text.trim().isEmpty) return;

    final currentUser = Provider.of<UserProvider>(
      context,
      listen: false,
    ).currentUser;
    if (currentUser == null) return;

    final text = _messageController.text.trim();
    _messageController.clear();

    final res = await Provider.of<ChatProvider>(context, listen: false)
        .sendMessage(
          senderId: currentUser.id,
          receiverId: widget.otherUserId,
          text: text,
        );

    if (res['success'] == true) {
      _scrollToBottom();
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send: ${res['message']}')),
        );
      }
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final chatProvider = Provider.of<ChatProvider>(context);
    final currentUser = Provider.of<UserProvider>(context).currentUser;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.otherUserName),
            const Text(
              'Online',
              style: TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          if (widget.product != null) _buildProductHeader(l10n),
          Expanded(
            child: chatProvider.messages.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 48,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l10n.noProductsFound,
                        ), // Reusing or could add specialized message
                      ],
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: chatProvider.messages.length,
                    itemBuilder: (context, index) {
                      final msg = chatProvider.messages[index];
                      final isMe = msg.senderId == currentUser?.id;

                      return Align(
                        alignment: isMe
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isMe
                                ? AppColors.primaryGreen
                                : Colors.grey[200],
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(16),
                              topRight: const Radius.circular(16),
                              bottomLeft: isMe
                                  ? const Radius.circular(16)
                                  : Radius.zero,
                              bottomRight: isMe
                                  ? Radius.zero
                                  : const Radius.circular(16),
                            ),
                          ),
                          child: Text(
                            msg.content,
                            style: TextStyle(
                              color: isMe ? Colors.white : Colors.black87,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          _buildInput(l10n),
        ],
      ),
    );
  }

  Widget _buildProductHeader(AppLocalizations l10n) {
    final p = widget.product!;
    return Container(
      padding: const EdgeInsets.all(12),
      color: AppColors.primaryGreen.withOpacity(0.05),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: const Icon(Icons.inventory, color: AppColors.primaryGreen),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  l10n.pricePerUnit(p.price, p.unit),
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => _showCompleteDealDialog(l10n),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              l10n.completeDeal,
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  void _showCompleteDealDialog(AppLocalizations l10n) {
    final p = widget.product!;
    final user = Provider.of<UserProvider>(context, listen: false).currentUser;
    if (user == null) return;

    final qController = TextEditingController(text: "1");
    final pController = TextEditingController(text: p.price.toString());
    double total = p.price;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          void updateTotal() {
            final q = double.tryParse(qController.text) ?? 0;
            final pr = double.tryParse(pController.text) ?? 0;
            setDialogState(() => total = q * pr);
          }

          return AlertDialog(
            title: Text(l10n.confirmFinalDeal),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: qController,
                  decoration: InputDecoration(
                    labelText: "${l10n.quantity} (${p.unit})",
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (_) => updateTotal(),
                ),
                TextField(
                  controller: pController,
                  decoration: InputDecoration(labelText: l10n.finalAgreedPrice),
                  keyboardType: TextInputType.number,
                  onChanged: (_) => updateTotal(),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.totalPriceLabel(total.toStringAsFixed(2)),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.cancel),
              ),
              ElevatedButton(
                onPressed: () async {
                  final q = double.tryParse(qController.text) ?? 0;
                  if (q <= 0 || q > p.quantity) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.invalidQuantity)),
                    );
                    return;
                  }

                  final res =
                      await Provider.of<ProductProvider>(
                        context,
                        listen: false,
                      ).confirmOrder(
                        buyerId: (user.id == p.userId)
                            ? widget.otherUserId
                            : user.id,
                        sellerId: p.userId,
                        productId: p.id,
                        quantity: q,
                        totalPrice: total,
                      );

                  if (res['success'] == true) {
                    Navigator.pop(context);
                    await Provider.of<ChatProvider>(
                      context,
                      listen: false,
                    ).sendMessage(
                      senderId: user.id,
                      receiverId: (user.id == p.userId)
                          ? widget.otherUserId
                          : p.userId,
                      text: l10n.dealConfirmed(
                        p.name,
                        q,
                        p.unit,
                        total.toStringAsFixed(2),
                      ),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.orderConfirmedStock)),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          "${l10n.transactionFailed}: ${res['message']}",
                        ),
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: Colors.white,
                ),
                child: Text(l10n.confirmOrder),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildInput(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: InputDecoration(
                hintText: l10n.typeMessage,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[100],
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
              ),
              onSubmitted: (_) => _handleSend(),
            ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            backgroundColor: AppColors.primaryGreen,
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white),
              onPressed: _handleSend,
            ),
          ),
        ],
      ),
    );
  }
}
