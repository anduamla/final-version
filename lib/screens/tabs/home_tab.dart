import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_app/l10n/app_localizations.dart';
import '../../providers/market_price_provider.dart';
import '../../providers/language_provider.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MarketPriceProvider>(context, listen: false).fetchPrices();
    });
  }

  @override
  Widget build(BuildContext context) {
    final marketProvider = Provider.of<MarketPriceProvider>(context);
    final l10n = AppLocalizations.of(context)!;
    final isAmharic =
        Provider.of<LanguageProvider>(context).currentLocale.languageCode ==
        'am';

    return RefreshIndicator(
      onRefresh: () => marketProvider.fetchPrices(),
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            l10n.currentMarketPrices,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 16),
          if (marketProvider.isLoading && marketProvider.prices.isEmpty)
            const Center(child: CircularProgressIndicator())
          else if (marketProvider.prices.isEmpty)
            Center(child: Text(l10n.noMarketDataAvailable))
          else
            _buildMarketPriceTable(
              context,
              marketProvider.prices,
              isAmharic,
              l10n,
            ),
        ],
      ),
    );
  }

  Widget _buildMarketPriceTable(
    BuildContext context,
    List<MarketPrice> prices,
    bool isAmharic,
    AppLocalizations l10n,
  ) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(const Color(0xFF3498DB)),
          headingTextStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
          columnSpacing: 24,
          columns: [
            DataColumn(label: Text(isAmharic ? "የምርት ስም" : "PRODUCT NAME")),
            DataColumn(label: Text(isAmharic ? "ክልል" : "REGION")),
            DataColumn(label: Text(isAmharic ? "ዞን" : "ZONE")),
            DataColumn(label: Text(isAmharic ? "ዋጋ" : "PRICE")),
          ],
          rows: prices.map((price) {
            return DataRow(
              cells: [
                DataCell(Text(isAmharic ? price.nameAm : price.nameEn)),
                DataCell(Text(isAmharic ? price.regionAm : price.regionEn)),
                DataCell(Text(isAmharic ? price.zoneAm : price.zoneEn)),
                DataCell(
                  Text(
                    isAmharic ? price.priceAm : price.priceEn,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
