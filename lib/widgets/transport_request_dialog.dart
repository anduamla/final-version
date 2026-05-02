import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_app/l10n/app_localizations.dart';
import 'package:mobile_app/models/user_model.dart';
import 'package:mobile_app/providers/chat_provider.dart';
import 'package:mobile_app/providers/user_provider.dart';
import 'package:mobile_app/theme/app_colors.dart';
import 'package:mobile_app/screens/chat/chat_screen.dart';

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
      title: Text(l10n.requestTransporter(widget.transporter.fullName)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _startController,
              decoration: InputDecoration(
                labelText: l10n.startLocation,
                hintText: l10n.startLocationHint,
              ),
            ),
            TextField(
              controller: _destController,
              decoration: InputDecoration(
                labelText: l10n.destination,
                hintText: l10n.destinationHint,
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
                    initialValue: _selectedUnit,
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
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(l10n.pleaseFillAllFields)));
              return;
            }

            final localizedUnit = _getLocalizedUnit(l10n, _selectedUnit);
            final message = l10n.transportRequestMessage(
              _startController.text,
              _destController.text,
              _amountController.text,
              localizedUnit,
            );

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
                SnackBar(
                  content: Text('${l10n.connectionFailed}'),
                ),
              );
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryGreen,
            foregroundColor: Colors.white,
          ),
          child: Text(l10n.sendRequest),
        ),
      ],
    );
  }

  String _getLocalizedUnit(AppLocalizations l10n, String unit) {
    switch (unit) {
      case 'kg':
        return l10n.kg;
      case 'quintal':
        return l10n.quintal;
      case 'liter':
        return l10n.liter;
      case 'piece':
        return l10n.piece;
      default:
        return unit;
    }
  }
}





