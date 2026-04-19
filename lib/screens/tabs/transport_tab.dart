import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_app/l10n/app_localizations.dart';
import '../../providers/transporter_provider.dart';
import '../../providers/user_provider.dart';
import '../../utils/app_colors.dart';
import '../../widgets/transport_request_dialog.dart';

class TransportTab extends StatefulWidget {
  const TransportTab({super.key});

  @override
  State<TransportTab> createState() => _TransportTabState();
}

class _TransportTabState extends State<TransportTab> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchTransporters();
  }

  void _fetchTransporters() {
    Future.microtask(() {
      final user = Provider.of<UserProvider>(
        context,
        listen: false,
      ).currentUser;
      Provider.of<TransporterProvider>(
        context,
        listen: false,
      ).fetchTransporters(
        region: user?.region,
        zone: _searchController.text.isEmpty ? null : _searchController.text,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final transporterProvider = Provider.of<TransporterProvider>(context);
    final l10n = AppLocalizations.of(context)!;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            controller: _searchController,
            onChanged: (_) => _fetchTransporters(),
            decoration: InputDecoration(
              hintText: 'Search by Zone...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchController.clear();
                  _fetchTransporters();
                },
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.white,
            ),
            onSubmitted: (_) => _fetchTransporters(),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async => _fetchTransporters(),
            child: transporterProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : transporterProvider.transporters.isEmpty
                ? _buildEmptyState(l10n)
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: transporterProvider.transporters.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final transporter =
                          transporterProvider.transporters[index];
                      return _buildTransporterCard(transporter, l10n);
                    },
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.local_shipping_outlined,
            size: 64,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 16),
          const Text(
            'No transporters found in this area.',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildTransporterCard(var transporter, AppLocalizations l10n) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey[200]!),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: AppColors.primaryGreen.withOpacity(0.1),
          child: const Icon(Icons.person, color: AppColors.primaryGreen),
        ),
        title: Text(
          transporter.fullName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 14,
                  color: Colors.grey,
                ),
                const SizedBox(width: 4),
                Text(
                  "${transporter.region}, ${transporter.zone}",
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
            Row(
              children: [
                const Icon(
                  Icons.car_repair_outlined,
                  size: 14,
                  color: Colors.grey,
                ),
                const SizedBox(width: 4),
                Text(
                  "Plate: ${transporter.carPlateNumber ?? 'N/A'}",
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
            Row(
              children: [
                const Icon(Icons.phone_outlined, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  transporter.phoneNumber,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: ElevatedButton(
          onPressed: () {
            showDialog(
              context: context,
              builder: (context) =>
                  TransportRequestDialog(transporter: transporter),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryGreen,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text('Request'),
        ),
      ),
    );
  }
}
