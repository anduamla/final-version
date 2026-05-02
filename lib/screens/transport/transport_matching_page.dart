import 'package:flutter/material.dart';
import 'package:mobile_app/utils/error_mapper.dart';
import 'package:provider/provider.dart';
import 'package:mobile_app/providers/transporter_provider.dart';
import 'package:mobile_app/providers/user_provider.dart';
import 'package:mobile_app/theme/app_colors.dart';
import 'package:mobile_app/screens/chat/chat_screen.dart';
import 'package:mobile_app/l10n/app_localizations.dart';

class TransportMatchingPage extends StatefulWidget {
  final int productId;
  final String productName;
  final int? transactionId;
  final int requesterId;
  final double initialQuantity;
  final String? startLocation;
  final String? destination;

  const TransportMatchingPage({
    super.key,
    required this.productId,
    required this.productName,
    required this.requesterId,
    required this.initialQuantity,
    this.transactionId,
    this.startLocation,
    this.destination,
  });

  @override
  State<TransportMatchingPage> createState() => _TransportMatchingPageState();
}

class _TransportMatchingPageState extends State<TransportMatchingPage> {
  String _searchQuery = "";
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = Provider.of<UserProvider>(context, listen: false).currentUser;
      // Fetch all transporters with proximity sorting
      Provider.of<TransporterProvider>(context, listen: false).fetchTransporters(
        userWereda: user?.wereda,
        userZone: user?.zone,
        userRegion: user?.region,
      );
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final transporterProvider = Provider.of<TransporterProvider>(context);
    final l10n = AppLocalizations.of(context)!;

    final filteredTransporters = transporterProvider.transporters.where((t) {
      final name = t.fullName.toLowerCase();
      return name.contains(_searchQuery);
    }).toList();

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${l10n.transport} - ${widget.productName}',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: l10n.searchTransporters,
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.grey[100],
            ),
          ),
          const SizedBox(height: 16),
          const Divider(),
          Expanded(
            child: transporterProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredTransporters.isEmpty
                    ? Center(
                        child: Text(
                          _searchQuery.isEmpty
                              ? 'No transporters available.'
                              : l10n.noResultsFoundFor(_searchQuery),
                        ),
                      )
                    : ListView.builder(
                        itemCount: filteredTransporters.length,
                        itemBuilder: (context, index) {
                          final t = filteredTransporters[index];
                          
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(color: Colors.grey[200]!),
                            ),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: AppColors.primaryGreen.withOpacity(0.1),
                                child: const Icon(Icons.local_shipping, color: AppColors.primaryGreen),
                              ),
                              title: Text(t.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text(
                                '${t.region ?? 'Unknown'} - ${t.zone ?? 'Unknown'}\n${t.phoneNumber}',
                              ),
                              isThreeLine: true,
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.chat, color: AppColors.primaryGreen),
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => ChatScreen(
                                            otherUserId: t.id,
                                            otherUserName: t.fullName,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                  ElevatedButton(
                                    onPressed: () => _showAssignDialog(t, transporterProvider, l10n),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primaryGreen,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    child: Text(l10n.pickUp),
                                  ),
                                ],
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

  Future<void> _showAssignDialog(dynamic t, TransporterProvider provider, AppLocalizations l10n) async {
    // Note: t is User model here because fetchTransporters uses User.fromJson
    final pickupCtrl = TextEditingController(text: widget.startLocation ?? 'Farm Address');
    final dropoffCtrl = TextEditingController(text: widget.destination ?? 'Market Address');
    final qtyCtrl = TextEditingController(text: widget.initialQuantity.toString());
    final amountCtrl = TextEditingController();

    final Map<String, dynamic>? result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.confirmAssignTransporter),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Assign ${t.fullName} to this order?'),
              const SizedBox(height: 16),
              TextField(
                controller: pickupCtrl,
                decoration: InputDecoration(labelText: l10n.startLocation),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: dropoffCtrl,
                decoration: InputDecoration(labelText: l10n.destination),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: qtyCtrl,
                decoration: InputDecoration(labelText: l10n.quantity),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: amountCtrl,
                decoration: const InputDecoration(
                  labelText: 'Offered Amount (ETB)',
                  hintText: 'Enter payment for transporter',
                ),
                keyboardType: TextInputType.number,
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
            onPressed: () async {
              if (pickupCtrl.text.isEmpty || dropoffCtrl.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.pleaseFillFields)),
                );
                return;
              }
              
              final res = await provider.requestTransport(
                productId: widget.productId,
                transactionId: widget.transactionId,
                transporterId: t.id,
                pickupLocation: pickupCtrl.text,
                dropoffLocation: dropoffCtrl.text,
                weight: double.tryParse(qtyCtrl.text),
                offeredPrice: amountCtrl.text,
              );

              debugPrint("Transport request response: $res");

              if (ctx.mounted) {
                if (res['status'] == 'success') {
                  // Return transporter details back to the await showDialog
                  Navigator.pop(ctx, {
                    'id': t.id,
                    'name': t.fullName,
                    'phone': t.phoneNumber,
                    'plate': t.carPlateNumber ?? 'Not registered',
                    'amount': amountCtrl.text,
                  });
                } else {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(content: Text(res['message'] != null ? ErrorMapper.map(context, res['message']) : l10n.error)),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
              foregroundColor: Colors.white,
            ),
            child: Text(l10n.ok),
          ),
        ],
      ),
    );

    if (result != null && mounted) {
      Navigator.pop(context, result);
    }
  }
}





