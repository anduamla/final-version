import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_app/l10n/app_localizations.dart';
import '../models/user.dart';
import '../providers/chat_provider.dart';
import '../providers/user_provider.dart';
import '../utils/app_colors.dart';
import '../screens/chat_screen.dart';

class TransportRequestDialog extends StatefulWidget {
  final User transporter;
  const TransportRequestDialog({super.key, required this.transporter});

  @override
  State<TransportRequestDialog> createState() => _TransportRequestDialogState();
}

class _TransportRequestDialogState extends State<TransportRequestDialog> {
  final _startController = TextEditingController();
  final _destController = TextEditingController();
  final _amountController = TextEditingController();
  String _selectedUnit = 'quintal';

  @override
  void dispose() {
    _startController.dispose();
    _destController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currentUser = Provider.of<UserProvider>(context).currentUser;

    return AlertDialog(
      title: Text("Request ${widget.transporter.fullName}"),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _startController,
              decoration: const InputDecoration(
                labelText: 'Start Location',
                hintText: 'e.g. My Farm, Gondar',
              ),
            ),
            TextField(
              controller: _destController,
              decoration: const InputDecoration(
                labelText: 'Destination',
                hintText: 'e.g. Addis Ababa Market',
              ),
            ),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _amountController,
                    decoration: InputDecoration(labelText: l10n.quantity),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedUnit,
                    items: [
                      DropdownMenuItem(value: 'kg', child: Text(l10n.kg)),
                      DropdownMenuItem(
                        value: 'quintal',
                        child: Text(l10n.quintal),
                      ),
                      DropdownMenuItem(value: 'liter', child: Text(l10n.liter)),
                      DropdownMenuItem(value: 'piece', child: Text(l10n.piece)),
                    ],
                    onChanged: (val) => setState(() => _selectedUnit = val!),
                    decoration: InputDecoration(labelText: l10n.unit),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        ElevatedButton(
          onPressed: () async {
            if (_startController.text.isEmpty ||
                _destController.text.isEmpty ||
                _amountController.text.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Please fill all fields')),
              );
              return;
            }

            final message =
                "🚛 *TRANSPORT REQUEST*\n"
                "📍 From: ${_startController.text}\n"
                "🏁 To: ${_destController.text}\n"
                "📦 Amount: ${_amountController.text} $_selectedUnit\n\n"
                "Please reply with your price and agreement.";

            if (currentUser == null) return;

            final res = await Provider.of<ChatProvider>(context, listen: false)
                .sendMessage(
                  senderId: currentUser.id,
                  receiverId: widget.transporter.id,
                  text: message,
                );

            if (res['success'] == true) {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ChatScreen(
                    otherUserId: widget.transporter.id,
                    otherUserName: widget.transporter.fullName,
                  ),
                ),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Failed: ${res['message']}')),
              );
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryGreen,
            foregroundColor: Colors.white,
          ),
          child: const Text('Send Request'),
        ),
      ],
    );
  }
}
