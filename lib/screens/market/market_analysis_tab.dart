import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_app/providers/market_price_provider.dart';
import 'package:mobile_app/providers/product_provider.dart';
import 'package:mobile_app/providers/language_provider.dart';
import 'package:mobile_app/theme/app_colors.dart';
import 'package:mobile_app/l10n/app_localizations.dart';
import 'package:ethiopian_datetime/ethiopian_datetime.dart';

class MarketAnalysisTab extends StatefulWidget {
  final VoidCallback onBack;
  const MarketAnalysisTab({super.key, required this.onBack});

  @override
  State<MarketAnalysisTab> createState() => _MarketAnalysisTabState();
}

class _MarketAnalysisTabState extends State<MarketAnalysisTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MarketPriceProvider>(context, listen: false).fetchPrices();
      Provider.of<ProductProvider>(context, listen: false).fetchProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final marketProvider = Provider.of<MarketPriceProvider>(context);
    final productProvider = Provider.of<ProductProvider>(context);
    final isAmharic = Provider.of<LanguageProvider>(context).currentLocale.languageCode == 'am';

    if (marketProvider.isLoading || productProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // Analysis Logic
    Map<String, Map<String, dynamic>> analysisData = {};

    // 1. Process Admin Prices
    for (var mp in marketProvider.prices) {
      String key = mp.nameEn.toLowerCase();
      double price = double.tryParse(mp.priceEn.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
      
      analysisData.putIfAbsent(key, () => {
        'nameEn': mp.nameEn,
        'nameAm': mp.nameAm,
        'adminPrices': <double>[],
        'userPrices': <double>[],
        'lastUpdated': mp.createdAt,
      });
      analysisData[key]!['adminPrices'].add(price);
      
      // Keep most recent date
      if (mp.createdAt != null) {
        final currentLast = analysisData[key]!['lastUpdated'] as DateTime?;
        if (currentLast == null || mp.createdAt!.isAfter(currentLast)) {
          analysisData[key]!['lastUpdated'] = mp.createdAt;
        }
      }
    }

    // 2. Process User Product Prices
    for (var p in productProvider.products) {
      String key = p.name.toLowerCase();
      if (analysisData.containsKey(key)) {
        analysisData[key]!['userPrices'].add(p.price);
      } else {
        analysisData[key] = {
          'nameEn': p.name,
          'nameAm': p.name,
          'adminPrices': <double>[],
          'userPrices': <double>[p.price],
          'lastUpdated': null,
        };
      }
    }

    // 3. Finalize Max/Min/Avg
    List<Map<String, dynamic>> finalItems = [];
    analysisData.forEach((key, value) {
      List<double> adminPrices = value['adminPrices'];
      List<double> userPrices = value['userPrices'];
      
      if (adminPrices.isEmpty && userPrices.isEmpty) return;

      double adminAvg = adminPrices.isEmpty ? 0 : adminPrices.reduce((a, b) => a + b) / adminPrices.length;
      double userMin = userPrices.isEmpty ? 0 : userPrices.reduce((a, b) => a < b ? a : b);
      double userMax = userPrices.isEmpty ? 0 : userPrices.reduce((a, b) => a > b ? a : b);
      double userAvg = userPrices.isEmpty ? 0 : userPrices.reduce((a, b) => a + b) / userPrices.length;

      finalItems.add({
        'name': isAmharic ? value['nameAm'] : value['nameEn'],
        'adminAvg': adminAvg,
        'userMin': userMin,
        'userMax': userMax,
        'userAvg': userAvg,
        'lastUpdated': value['lastUpdated'],
      });
    });

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: widget.onBack,
        ),
        title: Text(l10n.marketAnalysis, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildSummaryHeader(l10n, finalItems),
          const SizedBox(height: 28),
          Row(
            children: [
              const Icon(Icons.analytics_outlined, color: Colors.blueGrey, size: 20),
              const SizedBox(width: 8),
              Text(
                l10n.priceTrend,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.blueGrey),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...finalItems.map((item) => _buildAnalysisCard(context, item, l10n)),
        ],
      ),
    );
  }

  Widget _buildSummaryHeader(AppLocalizations l10n, List<Map<String, dynamic>> items) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF065F46), AppColors.primaryGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryGreen.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.insights_rounded, color: Colors.white, size: 28),
              ),
              Text(
                "Live Market",
                style: TextStyle(color: Colors.white.withOpacity(0.6), fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            l10n.marketAnalysis,
            style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          Text(
            "${items.length} ${l10n.products} Analyzed",
            style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.white24),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.update, color: Colors.white70, size: 14),
              const SizedBox(width: 6),
              Text(
                "Real-time data synchronization active",
                style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAnalysisCard(BuildContext context, Map<String, dynamic> item, AppLocalizations l10n) {
    double adminPrice = item['adminAvg'];
    double userMax = item['userMax'];
    double userMin = item['userMin'];
    DateTime? lastUpdated = item['lastUpdated'];
    
    String dateStr = "N/A";
    if (lastUpdated != null) {
      final ethiopianDate = lastUpdated.convertToEthiopian();
      dateStr = "${ethiopianDate.day}/${ethiopianDate.month}/${ethiopianDate.year}";
    }

    double maxVal = [adminPrice, userMax, userMin].reduce((a, b) => a > b ? a : b);
    if (maxVal == 0) maxVal = 1;

    bool isAboveMarket = userMax > adminPrice && adminPrice > 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
        border: Border.all(color: Colors.grey.shade200, width: 1),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['name'],
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF1E293B)),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.history_toggle_off_rounded, size: 14, color: Colors.grey),
                              const SizedBox(width: 6),
                              Text(
                                "Last Market Price: $dateStr",
                                style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (isAboveMarket)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF7ED),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFFFEDD5)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.trending_up_rounded, size: 16, color: Color(0xFFC2410C)),
                            const SizedBox(width: 6),
                            Text(
                              "Above Market",
                              style: TextStyle(fontSize: 11, color: Color(0xFF9A3412), fontWeight: FontWeight.w800),
                            ),
                          ],
                        ),
                      )
                    else
                      const Icon(Icons.check_circle_rounded, color: AppColors.primaryGreen, size: 24),
                  ],
                ),
                const SizedBox(height: 32),
                _buildCustomGraph(l10n, adminPrice, userMax, userMin, maxVal),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
              border: Border(top: BorderSide(color: Colors.grey.shade100)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatItem(l10n.adminPrice, adminPrice, Colors.blue.shade700),
                _buildStatItem(l10n.maxPrice, userMax, const Color(0xFFEF4444)),
                _buildStatItem(l10n.minPrice, userMin, const Color(0xFFF59E0B)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomGraph(AppLocalizations l10n, double admin, double max, double min, double scale) {
    return Container(
      height: 160,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildBar(l10n.adminPrice, admin, scale, Colors.blue.shade600),
          _buildBar(l10n.maxPrice, max, scale, const Color(0xFFEF4444)),
          _buildBar(l10n.minPrice, min, scale, const Color(0xFFF59E0B)),
        ],
      ),
    );
  }

  Widget _buildBar(String label, double val, double scale, Color color) {
    double heightPerc = val / scale;
    if (heightPerc < 0.05 && val > 0) heightPerc = 0.05;

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            val.toStringAsFixed(0),
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: color),
          ),
        ),
        const SizedBox(height: 6),
        AnimatedContainer(
          duration: const Duration(milliseconds: 1000),
          curve: Curves.fastOutSlowIn,
          width: 44,
          height: 100 * heightPerc,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color, color.withOpacity(0.8)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            boxShadow: [
              BoxShadow(color: color.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 4)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label.split(' ')[0],
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.blueGrey.shade700),
        ),
      ],
    );
  }

  Widget _buildStatItem(String label, double val, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 10, color: Colors.grey.shade500, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          "${val.toStringAsFixed(0)} ETB",
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: color),
        ),
      ],
    );
  }
}





