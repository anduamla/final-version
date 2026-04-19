import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_app/l10n/app_localizations.dart';
import 'package:ethiopian_datetime/ethiopian_datetime.dart';
import '../../providers/market_price_provider.dart';
import '../../utils/app_colors.dart';

class AdminMarketPriceTab extends StatefulWidget {
  const AdminMarketPriceTab({super.key});

  @override
  State<AdminMarketPriceTab> createState() => _AdminMarketPriceTabState();
}

class _AdminMarketPriceTabState extends State<AdminMarketPriceTab> {
  final List<PriceEntry> _entries = [PriceEntry()];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MarketPriceProvider>(context, listen: false).fetchPrices();
    });
  }

  void _addEntry() {
    setState(() {
      _entries.add(PriceEntry());
    });
  }

  void _removeEntry(int index) {
    if (_entries.length > 1) {
      setState(() {
        _entries.removeAt(index);
      });
    }
  }

  Future<void> _handlePost() async {
    final provider = Provider.of<MarketPriceProvider>(context, listen: false);
    final l10n = AppLocalizations.of(context)!;

    final newPrices = _entries
        .map(
          (e) => MarketPrice(
            id: 0,
            nameEn: e.nameEn.text,
            nameAm: e.nameAm.text,
            regionEn: e.regionEn.text,
            regionAm: e.regionAm.text,
            zoneEn: e.zoneEn.text,
            zoneAm: e.zoneAm.text,
            priceEn: e.priceEn.text,
            priceAm: e.priceAm.text,
          ),
        )
        .toList();

    if (newPrices.any(
      (p) => p.nameEn.isEmpty || p.nameAm.isEmpty || p.priceEn.isEmpty,
    )) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.pleaseFillFields)));
      return;
    }

    final res = await provider.postPrices(newPrices);
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(res['message'])));
      if (res['success'] == true) {
        setState(() {
          _entries.clear();
          _entries.add(PriceEntry());
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = Provider.of<MarketPriceProvider>(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.postMarketPrice,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              ElevatedButton.icon(
                onPressed: _addEntry,
                icon: const Icon(Icons.add),
                label: Text(l10n.addRow),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildEntryTable(l10n),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: provider.isLoading ? null : _handlePost,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3498DB),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: provider.isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Text(l10n.post),
          ),
          const SizedBox(height: 48),
          Text(
            l10n.recentDayMarketPriceList,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildRecentTable(l10n, provider.prices),
        ],
      ),
    );
  }

  Widget _buildEntryTable(AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(const Color(0xFF3498DB)),
          columns: [
            DataColumn(
              label: Text(
                l10n.productNameHeader,
                style: const TextStyle(color: Colors.white),
              ),
            ),
            DataColumn(
              label: Text(
                '${l10n.productNameHeader} (AM)',
                style: const TextStyle(color: Colors.white),
              ),
            ),
            DataColumn(
              label: Text(
                l10n.regionHeader,
                style: const TextStyle(color: Colors.white),
              ),
            ),
            DataColumn(
              label: Text(
                '${l10n.regionHeader} (AM)',
                style: const TextStyle(color: Colors.white),
              ),
            ),
            DataColumn(
              label: Text(
                l10n.zoneHeader,
                style: const TextStyle(color: Colors.white),
              ),
            ),
            DataColumn(
              label: Text(
                '${l10n.zoneHeader} (AM)',
                style: const TextStyle(color: Colors.white),
              ),
            ),
            DataColumn(
              label: Text(
                l10n.priceHeader,
                style: const TextStyle(color: Colors.white),
              ),
            ),
            DataColumn(
              label: Text(
                '${l10n.priceHeader} (AM)',
                style: const TextStyle(color: Colors.white),
              ),
            ),
            const DataColumn(label: Text('')),
          ],
          rows: _entries.asMap().entries.map((entry) {
            final idx = entry.key;
            final e = entry.value;
            return DataRow(
              cells: [
                DataCell(_buildSmallTextField(e.nameEn, 'e.g. Wheat')),
                DataCell(_buildSmallTextField(e.nameAm, 'ምሳሌ፡ ስንዴ')),
                DataCell(_buildSmallTextField(e.regionEn, 'State')),
                DataCell(_buildSmallTextField(e.regionAm, 'ክልል')),
                DataCell(_buildSmallTextField(e.zoneEn, 'Zone')),
                DataCell(_buildSmallTextField(e.zoneAm, 'ዞን')),
                DataCell(_buildSmallTextField(e.priceEn, '9500 ETB')),
                DataCell(_buildSmallTextField(e.priceAm, '9500 ብር')),
                DataCell(
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _removeEntry(idx),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildRecentTable(AppLocalizations l10n, List<MarketPrice> prices) {
    if (prices.isEmpty) return Center(child: Text(l10n.noDataPosted));

    // Optional: grouping here as well? The user asked for it in HomeTab, but let's at least show the date here.
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(Colors.grey[200]),
          columns: [
            DataColumn(label: Text(l10n.dateLabel)),
            DataColumn(label: Text(l10n.productNameHeader)),
            DataColumn(label: Text('${l10n.productNameHeader} (AM)')),
            DataColumn(label: Text(l10n.regionHeader)),
            DataColumn(label: Text(l10n.priceHeader)),
            const DataColumn(label: Text('Action')),
          ],
          rows: prices.map((p) {
            String dateStr = "---";
            if (p.createdAt != null) {
              final ethiopianDate = p.createdAt!.convertToEthiopian();
              dateStr =
                  "${ethiopianDate.day}/${ethiopianDate.month}/${ethiopianDate.year}";
            }
            return DataRow(
              cells: [
                DataCell(Text(dateStr)),
                DataCell(Text(p.nameEn)),
                DataCell(Text(p.nameAm)),
                DataCell(Text(p.regionEn)),
                DataCell(Text(p.priceEn)),
                DataCell(
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                    onPressed: () => _confirmDelete(p.id),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  void _confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Entry"),
        content: const Text(
          "Are you sure you want to delete this market price entry?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final provider = Provider.of<MarketPriceProvider>(
                context,
                listen: false,
              );
              final res = await provider.deletePrice(id);
              if (mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(res['message'])));
              }
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _buildSmallTextField(TextEditingController controller, String hint) {
    return SizedBox(
      width: 120,
      child: TextField(
        controller: controller,
        style: const TextStyle(fontSize: 12),
        decoration: InputDecoration(
          hintText: hint,
          border: const UnderlineInputBorder(),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 8),
        ),
      ),
    );
  }
}

class PriceEntry {
  final nameEn = TextEditingController();
  final nameAm = TextEditingController();
  final regionEn = TextEditingController();
  final regionAm = TextEditingController();
  final zoneEn = TextEditingController();
  final zoneAm = TextEditingController();
  final priceEn = TextEditingController();
  final priceAm = TextEditingController();
}
