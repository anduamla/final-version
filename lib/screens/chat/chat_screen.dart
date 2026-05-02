import 'package:flutter/material.dart';
import 'package:mobile_app/network/api_service.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import 'package:mobile_app/l10n/app_localizations.dart';
import 'package:mobile_app/providers/chat_provider.dart';
import 'package:mobile_app/providers/user_provider.dart';
import 'package:mobile_app/theme/app_colors.dart';
import 'package:mobile_app/models/product_model.dart';
import 'package:mobile_app/models/message_model.dart';
import 'package:mobile_app/providers/product_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_app/providers/transaction_provider.dart';
import 'package:mobile_app/models/user_model.dart';
import 'dart:typed_data';

class ChatScreen extends StatefulWidget {
  final int otherUserId;
  final String otherUserName;
  final Product? product;
  final bool isInline;
  final VoidCallback? onBack;

  const ChatScreen({
    super.key,
    required this.otherUserId,
    required this.otherUserName,
    this.product,
    this.isInline = false,
    this.onBack,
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
        final chatProvider = Provider.of<ChatProvider>(context, listen: false);
        chatProvider.fetchMessages(currentUser.id, widget.otherUserId, silent: true);
        chatProvider.markAsRead(currentUser.id, widget.otherUserId);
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
        final chatProvider = Provider.of<ChatProvider>(context, listen: false);
        chatProvider.fetchMessages(currentUser.id, widget.otherUserId);
        chatProvider.markAsRead(currentUser.id, widget.otherUserId);
      }
    });
  }

  void _handleSend({Uint8List? imageBytes}) async {
    if (_messageController.text.trim().isEmpty && imageBytes == null) return;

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
          imageBytes: imageBytes,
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

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
      );

      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        _handleSend(imageBytes: bytes);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking image: $e')),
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
    final userProvider = Provider.of<UserProvider>(context);
    final currentUser = userProvider.currentUser;
    final l10n = AppLocalizations.of(context)!;

    final content = Column(
      children: [
        if (widget.isInline)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: const Color.fromARGB(255, 35, 42, 139),
            child: Row(
              children: [
                if (widget.onBack != null)
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: widget.onBack,
                  ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.otherUserName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const Text(
                      'Online',
                      style: TextStyle(fontSize: 12, color: Colors.white70),
                    ),
                  ],
                ),
              ],
            ),
          ),
        if (widget.product != null) _buildProductHeader(l10n),
        Expanded(
          child: chatProvider.getMessages(widget.otherUserId).isEmpty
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
                      Text(l10n.noProductsFound),
                    ],
                  ),
                )
              : ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: chatProvider.getMessages(widget.otherUserId).length,
                  itemBuilder: (context, index) {
                    final msg = chatProvider.getMessages(widget.otherUserId)[index];
                    final isMe = msg.senderId == currentUser?.id;

                    String displayContent = msg.content;
                    int? trackId;
                    String? trackName;

                    final regex = RegExp(r'\[TRACK_TRANSPORTER:(\d+):(.*?)\]');
                    final match = regex.firstMatch(msg.content);
                    if (match != null) {
                      displayContent = msg.content.replaceFirst(match.group(0)!, '').trim();
                      trackId = int.tryParse(match.group(1)!);
                      trackName = match.group(2);
                    }
                    
                    final sysRegex = RegExp(r'\[SYS_MSG:TRANSPORT_ASSIGNED:(.*?):(.*?):(.*?):(.*?)\]');
                    final sysMatch = sysRegex.firstMatch(displayContent);
                    if (sysMatch != null) {
                      final localizedMessage = l10n.transporterAssignedMessage(
                        sysMatch.group(1)!,
                        sysMatch.group(2)!,
                        sysMatch.group(3)!,
                        sysMatch.group(4)!,
                      );
                      displayContent = displayContent.replaceFirst(sysMatch.group(0)!, localizedMessage).trim();
                    }

                    bool isPickRequest = false;
                    Map<String, String> pickData = {};

                    if (displayContent.startsWith('[SYS_MSG:PICK_REQUEST]')) {
                      isPickRequest = true;
                      final lines = displayContent.split('\n');
                      for (var line in lines) {
                        final idx = line.indexOf(':');
                        if (idx != -1) {
                          final key = line.substring(0, idx);
                          final value = line.substring(idx + 1);
                          pickData[key] = value;
                        }
                      }
                      displayContent = '';
                    }

                    return Align(
                      alignment: isMe
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: GestureDetector(
                        onLongPress: isMe
                            ? () => _showMessageOptions(msg)
                            : null,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          padding: const EdgeInsets.all(2), // For border/gradient effect
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(20),
                              topRight: const Radius.circular(20),
                              bottomLeft: isMe
                                  ? const Radius.circular(20)
                                  : const Radius.circular(4),
                              bottomRight: isMe
                                  ? const Radius.circular(4)
                                  : const Radius.circular(20),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.08),
                                blurRadius: 5,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              gradient: isMe
                                  ? const LinearGradient(
                                      colors: [AppColors.primaryGreen, Color(0xFF2E7D32)],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    )
                                  : LinearGradient(
                                      colors: [Colors.grey[50]!, Colors.grey[200]!],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(18),
                                topRight: const Radius.circular(18),
                                bottomLeft: isMe
                                    ? const Radius.circular(18)
                                    : const Radius.circular(2),
                                bottomRight: isMe
                                    ? const Radius.circular(2)
                                    : const Radius.circular(18),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: isMe
                                  ? CrossAxisAlignment.end
                                  : CrossAxisAlignment.start,
                              children: [
                                if (msg.imageUrl != null) ...[
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.network(
                                      "${ApiService.imageBaseUrl}/${msg.imageUrl}",
                                      width: 200,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) =>
                                          const Icon(Icons.image_not_supported, size: 50),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                ],
                                if (isPickRequest) ...[
                                  Container(
                                    decoration: BoxDecoration(
                                      color: isMe ? Colors.white.withOpacity(0.15) : Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: isMe ? Colors.white24 : Colors.grey.shade300),
                                    ),
                                    child: Column(
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.all(12),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(Icons.local_shipping_rounded, size: 24, color: isMe ? Colors.white : AppColors.primaryGreen),
                                              const SizedBox(width: 10),
                                              Text(
                                                l10n.requestToPick,
                                                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: isMe ? Colors.white : AppColors.primaryGreen),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const Divider(height: 1, color: Colors.white24),
                                        Padding(
                                          padding: const EdgeInsets.all(12),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              _buildInfoRow(Icons.inventory_2_outlined, l10n.productNameHeader, pickData['PRODUCT'] ?? '', isMe),
                                              _buildInfoRow(Icons.numbers, l10n.quantity, pickData['QTY'] ?? '', isMe),
                                              const SizedBox(height: 8),
                                              Text(l10n.transporter.toUpperCase(), style: TextStyle(fontSize: 10, color: isMe ? Colors.white70 : Colors.grey, fontWeight: FontWeight.bold, letterSpacing: 1)),
                                              const SizedBox(height: 4),
                                              _buildInfoRow(Icons.person_outline, l10n.nameLabel, pickData['TRANSPORTER_NAME'] ?? '', isMe),
                                              _buildInfoRow(Icons.badge_outlined, l10n.plateLabel, pickData['TRANSPORTER_PLATE'] ?? '', isMe),
                                              const SizedBox(height: 8),
                                              Text(l10n.buyer.toUpperCase(), style: TextStyle(fontSize: 10, color: isMe ? Colors.white70 : Colors.grey, fontWeight: FontWeight.bold, letterSpacing: 1)),
                                              const SizedBox(height: 4),
                                              _buildInfoRow(Icons.person_pin_outlined, l10n.nameLabel, pickData['BUYER_NAME'] ?? '', isMe),
                                              _buildInfoRow(Icons.location_on_outlined, l10n.destination, pickData['BUYER_ZONE'] ?? '', isMe),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (!isMe && (userProvider.currentUser?.role == UserRole.trader || userProvider.currentUser?.role == UserRole.farmer)) ...[
                                    const SizedBox(height: 12),
                                    ElevatedButton.icon(
                                      onPressed: () => _assignFromChat(
                                        context: context,
                                        orderId: int.tryParse(pickData['ORDER_ID'] ?? '') ?? 0,
                                        transporterId: int.tryParse(pickData['TRANSPORTER_ID'] ?? '') ?? 0,
                                        transporterName: pickData['TRANSPORTER_NAME'] ?? '',
                                        transporterPhone: pickData['TRANSPORTER_PHONE'] ?? '',
                                        transporterPlate: pickData['TRANSPORTER_PLATE'] ?? '',
                                        productName: pickData['PRODUCT'] ?? '',
                                        buyerId: int.tryParse(pickData['BUYER_ID'] ?? '') ?? 0,
                                        buyerName: pickData['BUYER_NAME'] ?? '',
                                      ),
                                      icon: const Icon(Icons.check_circle_rounded, size: 18),
                                      label: Text(l10n.confirmOrder, style: const TextStyle(fontWeight: FontWeight.bold)),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.white,
                                        foregroundColor: AppColors.primaryGreen,
                                        elevation: 2,
                                        minimumSize: const Size(double.infinity, 44),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      ),
                                    ),
                                  ],
                                ],
                                if (displayContent.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      displayContent,
                                      style: TextStyle(
                                        color: isMe ? Colors.white : Colors.black87,
                                        fontSize: 16,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                if (trackId != null && trackName != null) ...[
                                  const SizedBox(height: 12),
                                  ElevatedButton.icon(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => ChatScreen(
                                            otherUserId: trackId!,
                                            otherUserName: trackName!,
                                          ),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.location_searching_rounded, size: 16),
                                    label: Text(l10n.trackTransporter, style: const TextStyle(fontWeight: FontWeight.bold)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: isMe ? Colors.white.withOpacity(0.2) : Colors.white,
                                      foregroundColor: isMe ? Colors.white : AppColors.primaryGreen,
                                      elevation: 0,
                                      side: BorderSide(color: isMe ? Colors.white30 : Colors.grey.shade300),
                                      minimumSize: const Size(0, 36),
                                      padding: const EdgeInsets.symmetric(horizontal: 16),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '${msg.sentAt.hour.toString().padLeft(2, '0')}:${msg.sentAt.minute.toString().padLeft(2, '0')}',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500,
                                        color: isMe ? Colors.white70 : Colors.black45,
                                      ),
                                    ),
                                    if (isMe) ...[
                                      const SizedBox(width: 4),
                                      Icon(
                                        msg.isRead ? Icons.done_all : Icons.done,
                                        size: 14,
                                        color: Colors.white70,
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
        _buildInput(l10n),
      ],
    );

    if (widget.isInline) return content;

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
      body: content,
    );
  }

  void _showMessageOptions(Message msg) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.edit, color: Colors.blue),
                title: const Text('Edit Message'),
                onTap: () {
                  Navigator.pop(context);
                  _showEditDialog(msg);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Delete Message'),
                onTap: () {
                  Navigator.pop(context);
                  _deleteMessage(msg);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showEditDialog(Message msg) {
    final editController = TextEditingController(text: msg.content);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Message'),
          content: TextField(
            controller: editController,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: 'Enter new message',
            ),
            maxLines: null,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final newText = editController.text.trim();
                if (newText.isNotEmpty && newText != msg.content) {
                  Navigator.pop(context);
                  await Provider.of<ChatProvider>(
                    context,
                    listen: false,
                  ).editMessage(
                    messageId: msg.id,
                    senderId: msg.senderId,
                    receiverId: msg.receiverId,
                    newText: newText,
                  );
                } else {
                  Navigator.pop(context);
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _deleteMessage(Message msg) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Message'),
        content: const Text('Are you sure you want to delete this message?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      if (!mounted) return;
      await Provider.of<ChatProvider>(context, listen: false).deleteMessage(
        messageId: msg.id,
        senderId: msg.senderId,
        receiverId: msg.receiverId,
      );
    }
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
          IconButton(
            icon: const Icon(Icons.add_photo_alternate, color: AppColors.primaryGreen),
            onPressed: _pickImage,
          ),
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
  Future<void> _assignFromChat({
    required BuildContext context,
    required int orderId,
    required int transporterId,
    required String transporterName,
    required String transporterPhone,
    required String transporterPlate,
    required String productName,
    required int buyerId,
    required String buyerName,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final transactionProvider = Provider.of<TransactionProvider>(context, listen: false);
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);

    // 1. Update Database Status
    final res = await transactionProvider.updateDeliveryStatus(
      orderId,
      'processing',
      transporterId: transporterId,
    );

    if (res['success'] == true) {
      // 2. Send tracking message to Buyer
      String buyerMsg = "[SYS_MSG:TRANSPORT_ASSIGNED:$productName:$transporterName:$transporterPhone:$transporterPlate]";
      buyerMsg += "\n[TRACK_TRANSPORTER:$transporterId:$transporterName]";
      
      await chatProvider.sendMessage(
        senderId: userProvider.currentUser!.id,
        receiverId: buyerId,
        text: buyerMsg,
      );

      // 3. Send confirmation to Transporter
      String transporterMsg = "JOB CONFIRMED: $productName\nBuyer: $buyerName\n"
          "Please check your 'My Jobs' tab for details.";
      transporterMsg += "\n[TRACK_TRANSPORTER:$buyerId:$buyerName]";

      await chatProvider.sendMessage(
        senderId: userProvider.currentUser!.id,
        receiverId: transporterId,
        text: transporterMsg,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.transporterAssignedSuccess), backgroundColor: AppColors.primaryGreen),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res['message'] ?? 'Failed to assign'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Widget _buildInfoRow(IconData icon, String label, String value, bool isMe) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(icon, size: 14, color: isMe ? Colors.white70 : Colors.black45),
          const SizedBox(width: 8),
          Text(
            "$label: ",
            style: TextStyle(
              fontSize: 12,
              color: isMe ? Colors.white70 : Colors.black54,
              fontWeight: FontWeight.w500,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                color: isMe ? Colors.white : Colors.black87,
                fontWeight: FontWeight.bold,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}





