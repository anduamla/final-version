import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_app/l10n/app_localizations.dart';
import 'package:ethiopian_datetime/ethiopian_datetime.dart';
import 'package:intl/intl.dart';
import 'package:mobile_app/providers/market_price_provider.dart';
import 'package:mobile_app/providers/language_provider.dart';
import 'package:mobile_app/providers/user_provider.dart';
import 'package:mobile_app/models/user_model.dart';
import 'package:mobile_app/widgets/unassigned_orders_list.dart';
import 'package:mobile_app/theme/app_colors.dart';
import 'package:mobile_app/screens/market/market_analysis_tab.dart';
import 'package:mobile_app/screens/announcements/announcement_screen.dart';

enum HomeView { overview, analysis, announcements }

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  HomeView _currentView = HomeView.overview;
  String _searchRegion = '';
  String _searchZone = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MarketPriceProvider>(context, listen: false).fetchPrices();
    });
  }

  void _setView(HomeView view) {
    setState(() {
      _currentView = view;
    });
  }

  // Removed _showSearchDialog as search is now inline

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).currentUser;
    if (user != null && user.role == UserRole.transporter) {
      return const UnassignedOrdersList();
    }

    final l10n = AppLocalizations.of(context)!;

    return WillPopScope(
      onWillPop: () async {
        if (_currentView != HomeView.overview) {
          _setView(HomeView.overview);
          return false;
        }
        return true;
      },
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _buildCurrentView(context, l10n),
      ),
    );
  }

  Widget _buildCurrentView(BuildContext context, AppLocalizations l10n) {
    switch (_currentView) {
      case HomeView.analysis:
        return MarketAnalysisTab(onBack: () => _setView(HomeView.overview));
      case HomeView.announcements:
        // Use a wrapper to provide a back button if needed, but the user wants to stay in home
        return Column(
          children: [
            _buildInternalHeader(l10n.announcements),
            const Expanded(child: AnnouncementScreen(showAppBar: false)),
          ],
        );
      case HomeView.overview:
        return _buildHomeOverview(context, l10n);
    }
  }

  Widget _buildInternalHeader(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.white,
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.primaryGreen),
            onPressed: () => _setView(HomeView.overview),
          ),
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildHomeOverview(BuildContext context, AppLocalizations l10n) {
    final marketProvider = Provider.of<MarketPriceProvider>(context);
    final isAmharic = Provider.of<LanguageProvider>(context).currentLocale.languageCode == 'am';

    Iterable<MarketPrice> filteredPrices = marketProvider.prices;

    if (_searchRegion.isNotEmpty) {
      filteredPrices = filteredPrices.where((p) =>
          (isAmharic ? p.regionAm : p.regionEn)
              .toLowerCase()
              .contains(_searchRegion.toLowerCase()) ||
          (isAmharic ? p.zoneAm : p.zoneEn)
              .toLowerCase()
              .contains(_searchRegion.toLowerCase()));
    }

    // Group prices by day
    final Map<String, List<MarketPrice>> groupedPrices = {};
    for (var price in filteredPrices) {
      if (price.createdAt != null) {
        final dateKey = DateFormat('yyyy-MM-dd').format(price.createdAt!);
        groupedPrices.putIfAbsent(dateKey, () => []).add(price);
      } else {
        groupedPrices.putIfAbsent('Unknown', () => []).add(price);
      }
    }

    final sortedDates = groupedPrices.keys.toList()..sort((a, b) => b.compareTo(a));

    return RefreshIndicator(
      onRefresh: () => marketProvider.fetchPrices(),
      child: marketProvider.isLoading && marketProvider.prices.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              key: const ValueKey('home_overview'),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                  sliver: SliverToBoxAdapter(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: TextField(
                        onChanged: (value) {
                          setState(() {
                            _searchRegion = value.trim();
                            // We use _searchRegion as a general search term for both region and zone now
                          });
                        },
                        decoration: InputDecoration(
                          hintText: l10n.searchByRegionZone,
                          prefixIcon: const Icon(Icons.search, color: AppColors.primaryGreen),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey[200]!),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey[200]!),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppColors.primaryGreen),
                          ),
                          contentPadding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildActionCard(
                            context: context,
                            title: l10n.marketAnalysis,
                            icon: Icons.analytics_outlined,
                            onTap: () => _setView(HomeView.analysis),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildActionCard(
                            context: context,
                            title: l10n.announcements,
                            icon: Icons.campaign_outlined,
                            onTap: () => _setView(HomeView.announcements),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      l10n.currentMarketPrices,
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                if (marketProvider.prices.isEmpty)
                  const SliverFillRemaining(child: Center(child: Text("No Market Data Available")))
                else
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Wrap(
                        spacing: 24,
                        runSpacing: 24,
                        children: sortedDates.map((dateKey) {
                          return _buildDailyCard(context, dateKey, groupedPrices[dateKey]!, isAmharic, l10n);
                        }).toList(),
                      ),
                    ),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 40)),
              ],
            ),
    );
  }

  Widget _buildDailyCard(BuildContext context, String dateKey, List<MarketPrice> prices, bool isAmharic, AppLocalizations l10n) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDateHeader(dateKey, isAmharic),
          _buildMarketPriceTable(context, prices, isAmharic, l10n),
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
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      color: const Color(0xFF4DE17C),
      child: Text(ethiopianDateStr, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
    );
  }

  String _getAmharicMonth(int month) {
    const months = ["መስከረም", "ጥቅምት", "ኅዳር", "ታኅሣሥ", "ጥር", "የካቲት", "መጋቢት", "ሚያዝያ", "ግንቦት", "ሰኔ", "ሐምሌ", "ነሐሴ", "ጳጉሜ"];
    return months[month - 1];
  }

  String _getEnglishMonth(int month) {
    const ethMonths = ["September", "October", "November", "December", "January", "February", "March", "April", "May", "June", "July", "August", "Pagume"];
    return ethMonths[month - 1];
  }

  Widget _buildMarketPriceTable(BuildContext context, List<MarketPrice> prices, bool isAmharic, AppLocalizations l10n) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: DataTable(
              headingRowHeight: 32,
        dataRowMaxHeight: 36,
        dataRowMinHeight: 32,
        headingRowColor: WidgetStateProperty.all(const Color(0xFF9EA9B1)),
        horizontalMargin: 12,
        columnSpacing: 12,
        columns: [
          DataColumn(label: Text(l10n.productNameHeader, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
          DataColumn(label: Text(l10n.regionHeader, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
          DataColumn(label: Text(l10n.zoneHeader, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
          DataColumn(label: Text(l10n.priceHeader, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
        ],
        rows: prices.map((price) {
          return DataRow(cells: [
            DataCell(Text(isAmharic ? price.nameAm : price.nameEn, style: const TextStyle(fontSize: 12))),
            DataCell(Text(isAmharic ? price.regionAm : price.regionEn, style: const TextStyle(fontSize: 12))),
            DataCell(Text(isAmharic ? price.zoneAm : price.zoneEn, style: const TextStyle(fontSize: 12))),
            DataCell(Text(isAmharic ? price.priceAm : price.priceEn, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF16A34A), fontSize: 12))),
          ]);
        }).toList(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildActionCard({required BuildContext context, required String title, required IconData icon, required VoidCallback onTap}) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey[200]!)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            children: [
              Icon(icon, color: AppColors.primaryGreen, size: 32),
              const SizedBox(height: 8),
              Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87), textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}





