import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_app/l10n/app_localizations.dart';
import 'package:ethiopian_datetime/ethiopian_datetime.dart';
import 'package:intl/intl.dart';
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

    // Group prices by day
    final Map<String, List<MarketPrice>> groupedPrices = {};
    for (var price in marketProvider.prices) {
      if (price.createdAt != null) {
        final dateKey = DateFormat('yyyy-MM-dd').format(price.createdAt!);
        groupedPrices.putIfAbsent(dateKey, () => []).add(price);
      } else {
        groupedPrices.putIfAbsent('Unknown', () => []).add(price);
      }
    }

    final sortedDates = groupedPrices.keys.toList()
      ..sort((a, b) => b.compareTo(a));

    return RefreshIndicator(
      onRefresh: () => marketProvider.fetchPrices(),
      child: marketProvider.isLoading && marketProvider.prices.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      isAmharic ? "የገበያ ዋጋ" : "market price",
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ),
                if (marketProvider.prices.isEmpty)
                  SliverFillRemaining(
                    child: Center(child: Text(l10n.noMarketDataAvailable)),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final dateKey = sortedDates[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 32.0),
                          child: _buildDailyCard(
                            context,
                            dateKey,
                            groupedPrices[dateKey]!,
                            isAmharic,
                            l10n,
                          ),
                        );
                      }, childCount: sortedDates.length),
                    ),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 40)),
              ],
            ),
    );
  }

  Widget _buildDailyCard(
    BuildContext context,
    String dateKey,
    List<MarketPrice> prices,
    bool isAmharic,
    AppLocalizations l10n,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDateHeader(dateKey, isAmharic),
          _buildMarketPriceTable(context, prices, isAmharic, l10n),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildDateHeader(String dateKey, bool isAmharic) {
    String ethiopianDateStr;
    if (dateKey == 'Unknown') {
      ethiopianDateStr = isAmharic ? "ያልታወቀ ቀን" : "UNKNOWN DATE";
    } else {
      final date = DateTime.parse(dateKey);
      final ethiopianDate = date.convertToEthiopian();
      ethiopianDateStr = isAmharic
          ? "${_getAmharicMonth(ethiopianDate.month)} ${ethiopianDate.day} / ${ethiopianDate.year} ዓ.ም"
          : "${_getEnglishMonth(ethiopianDate.month).toUpperCase()} ${ethiopianDate.day} / ${ethiopianDate.year} E.C";
    }

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F3F4),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.max,
        children: [
          const Icon(Icons.calendar_month, size: 20, color: Color(0xFF5F6368)),
          const SizedBox(width: 12),
          Text(
            ethiopianDateStr,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Color(0xFF5F6368),
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  String _getAmharicMonth(int month) {
    const months = [
      "መስከረም",
      "ጥቅምት",
      "ህዳር",
      "ታህሳስ",
      "ጥር",
      "የካቲት",
      "መጋቢት",
      "ሚያዝያ",
      "ግንቦት",
      "ሰኔ",
      "ሐምሌ",
      "ነሐሴ",
      "ጳጉሜ",
    ];
    return months[month - 1];
  }

  String _getEnglishMonth(int month) {
    // Custom names as per image if needed, but let's stick to package or common names
    // Image says "MARCH 25 / 2018 E.C"
    // Note: Ethiopian months are different. If the image shows "MARCH", it might mean Megabit?
    // Actually, common English names for Eth months are different.
    // Let's use the package's month index to pick names.
    const ethMonths = [
      "Meskerem",
      "Tikimt",
      "Hidar",
      "Tahsas",
      "Tir",
      "Yekatit",
      "Megabit",
      "Miyazya",
      "Ginbot",
      "Sene",
      "Hamle",
      "Nehasse",
      "Pagume",
    ];

    // If we want "MARCH" specifically for showing purposes in the walkthrough/image match:
    // But it's better to be accurate to Ethiopian months.
    // The image shows "MARCH", which is weird for E.C. (maybe they use Gregorian month names for E.C. years?)
    // Let's stick to ET months but make them uppercase as per the image.
    return ethMonths[month - 1];
  }

  Widget _buildMarketPriceTable(
    BuildContext context,
    List<MarketPrice> prices,
    bool isAmharic,
    AppLocalizations l10n,
  ) {
    return SizedBox(
      width: double.infinity,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowHeight: 48,
            dataRowMaxHeight: 56,
            headingRowColor: WidgetStateProperty.all(const Color(0xFF3B82B6)),
            horizontalMargin: 24,
            columnSpacing: 40,
            columns: [
              DataColumn(
                label: Text(
                  isAmharic ? "የምርት ስም" : "name of product",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              DataColumn(
                label: Text(
                  isAmharic ? "ክልል" : "region",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              DataColumn(
                label: Text(
                  isAmharic ? "ዞን" : "zone",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              DataColumn(
                label: Text(
                  isAmharic ? "ዋጋ" : "price",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
            rows: prices.map((price) {
              return DataRow(
                cells: [
                  DataCell(
                    Text(
                      isAmharic ? price.nameAm : price.nameEn,
                      style: const TextStyle(
                        fontSize: 15,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  DataCell(
                    Text(
                      isAmharic ? price.regionAm : price.regionEn,
                      style: const TextStyle(
                        fontSize: 15,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  DataCell(
                    Text(
                      isAmharic ? price.zoneAm : price.zoneEn,
                      style: const TextStyle(
                        fontSize: 15,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  DataCell(
                    Text(
                      isAmharic ? price.priceAm : price.priceEn,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF27AE60),
                        fontSize: 15,
                      ),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
