import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_app/l10n/app_localizations.dart';
import 'package:ethiopian_datetime/ethiopian_datetime.dart';
import 'package:mobile_app/providers/market_price_provider.dart';
import 'package:mobile_app/theme/app_colors.dart';

class AdminMarketPriceTab extends StatefulWidget {
  const AdminMarketPriceTab({super.key});

  @override
  State<AdminMarketPriceTab> createState() => _AdminMarketPriceTabState();
}

class _AdminMarketPriceTabState extends State<AdminMarketPriceTab> {
  final List<PriceEntry> _entries = [PriceEntry()];
  
  // New Global Controllers for Region and Zone
  final TextEditingController _regionEnController = TextEditingController();
  final TextEditingController _regionAmController = TextEditingController();
  final TextEditingController _zoneEnController = TextEditingController();
  final TextEditingController _zoneAmController = TextEditingController();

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
            regionEn: _regionEnController.text,
            regionAm: _regionAmController.text,
            zoneEn: _zoneEnController.text,
            zoneAm: _zoneAmController.text,
            priceEn: e.priceEn.text,
            priceAm: e.priceAm.text,
          ),
        )
        .toList();

    if (_regionEnController.text.isEmpty || 
        _regionAmController.text.isEmpty ||
        newPrices.any(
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

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                l10n.postMarketPrice,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ElevatedButton.icon(
              onPressed: _addEntry,
              icon: const Icon(Icons.add, size: 18),
              label: Text(l10n.addRow),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Global Region and Zone Selection
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFF8F9FA),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.location_on, color: AppColors.primaryGreen, size: 20),
                  const SizedBox(width: 8),
                  const Text(
                    "Select Location (Applies to all rows)",
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildFieldGroup(
                l10n.regionHeader,
                _buildModernTextField(_regionEnController, 'Region (English)'),
                _buildModernTextField(_regionAmController, 'ክልል (Amharic)'),
              ),
              const SizedBox(height: 12),
              _buildFieldGroup(
                l10n.zoneHeader,
                _buildModernTextField(_zoneEnController, 'Zone (English)'),
                _buildModernTextField(_zoneAmController, 'ዞን (Amharic)'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        _buildEntryCards(l10n),
        const SizedBox(height: 16),
        Center(
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: provider.isLoading ? null : _handlePost,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3498DB),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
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
                  : Text(l10n.post, style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ),
        const SizedBox(height: 48),
        Text(
          l10n.recentDayMarketPriceList,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        _buildRecentTable(l10n, provider.prices),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildEntryCards(AppLocalizations l10n) {
    return Column(
      children: _entries.asMap().entries.map((entry) {
        return _buildPriceEntryCard(l10n, entry.value, entry.key);
      }).toList(),
    );
  }

  Widget _buildPriceEntryCard(AppLocalizations l10n, PriceEntry e, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.edit_note, size: 20, color: Colors.blue.shade600),
                    const SizedBox(width: 8),
                    Text(
                      "Entry #${index + 1}",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blueGrey.shade800,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                if (_entries.length > 1)
                  GestureDetector(
                    onTap: () => _removeEntry(index),
                    child: const Padding(
                      padding: EdgeInsets.all(4.0),
                      child: Icon(Icons.close_rounded, color: Colors.red, size: 22),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            const Divider(),
            const SizedBox(height: 8),
            _buildFieldGroup(
              l10n.productNameHeader,
              _buildModernTextField(e.nameEn, 'e.g. Wheat (English)'),
              _buildModernTextField(e.nameAm, 'ለምሳሌ፥ ስንዴ (Amharic)'),
            ),
            const SizedBox(height: 16),
            _buildFieldGroup(
              l10n.priceHeader,
              _buildModernTextField(e.priceEn, 'Price (English)'),
              _buildModernTextField(e.priceAm, 'ዋጋ (Amharic)'),
            ),
          ],
        ),
      ),
    ],
  ),
);
}

  Widget _buildFieldGroup(String label, Widget field1, Widget field2) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: field1),
            const SizedBox(width: 8),
            Expanded(child: field2),
          ],
        ),
      ],
    );
  }

  Widget _buildModernTextField(TextEditingController controller, String hint) {
    return TextField(
      controller: controller,
      style: const TextStyle(fontSize: 13),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(fontSize: 11, color: Colors.grey.shade400),
        filled: true,
        fillColor: Colors.grey.shade50,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade100),
        ),
        isDense: true,
      ),
    );
  }

  Widget _buildRecentTable(AppLocalizations l10n, List<MarketPrice> prices) {
    if (prices.isEmpty) return Center(child: Text(l10n.noDataPosted));

    return Column(
      children: prices.map((p) {
        String dateStr = "---";
        if (p.createdAt != null) {
          final ethiopianDate = p.createdAt!.convertToEthiopian();
          dateStr = "${ethiopianDate.day}/${ethiopianDate.month}/${ethiopianDate.year}";
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade100),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F3F4),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.show_chart, size: 22, color: AppColors.primaryGreen),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${p.nameEn} / ${p.nameAm}",
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "$dateStr • ${p.regionEn}, ${p.zoneEn}",
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "${p.priceEn} ETB",
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                  const SizedBox(height: 4),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                    onPressed: () => _confirmDelete(p.id),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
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
}

class PriceEntry {
  final nameEn = TextEditingController();
  final nameAm = TextEditingController();
  final priceEn = TextEditingController();
  final priceAm = TextEditingController();
}





