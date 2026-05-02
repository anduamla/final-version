import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_app/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:async';

import 'package:mobile_app/providers/language_provider.dart';
import 'package:mobile_app/providers/user_provider.dart';
import 'package:mobile_app/theme/app_colors.dart';
import 'package:mobile_app/screens/products/products_tab.dart';
import 'package:mobile_app/screens/chat/messages_tab.dart';
import 'package:mobile_app/screens/dashboard/home_tab.dart';
import 'package:mobile_app/screens/products/my_stock_tab.dart';
import 'package:mobile_app/screens/transport/orders_tab.dart';
import 'package:mobile_app/screens/transport/transport_tab.dart';
import 'package:mobile_app/screens/transport/transporter_duty_tab.dart';
import 'package:mobile_app/providers/chat_provider.dart';
import 'package:mobile_app/providers/transaction_provider.dart';
import 'package:mobile_app/models/user_model.dart';
import 'package:mobile_app/models/product_model.dart';
import 'package:mobile_app/network/api_service.dart';
import 'package:mobile_app/screens/products/add_product_screen.dart';
import 'package:mobile_app/screens/chat/chat_screen.dart';
import 'package:mobile_app/screens/products/product_detail_screen.dart';
import 'package:mobile_app/screens/settings/settings_screen.dart';
import 'package:mobile_app/screens/transport/transaction_history_tab.dart';
import 'package:mobile_app/screens/settings/profile_settings_dialog.dart';
import 'package:mobile_app/screens/reports/send_report_screen.dart';
import 'package:mobile_app/screens/announcements/announcement_screen.dart';
import 'package:mobile_app/providers/announcement_provider.dart';
import 'package:mobile_app/providers/market_price_provider.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  int? _activeChatUserId;
  String? _activeChatUserName;
  Product? _activeChatProduct;
  Product? _activeProductDetail;
  bool _showTransactionHistory = false;
  bool _showFavorites = false;
  Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchInitialCounts();
      _startPolling();
    });
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  void _startPolling() {
    _pollingTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      _fetchInitialCounts(isPolling: true);
    });
  }

  Future<void> _fetchInitialCounts({bool isPolling = false}) async {
    final user = Provider.of<UserProvider>(context, listen: false).currentUser;
    if (user == null) return;

    // Standard Polling for all users
    Provider.of<MarketPriceProvider>(context, listen: false)
        .fetchPrices(isSilent: isPolling);
    
    Provider.of<ChatProvider>(context, listen: false)
        .fetchConversations(user.id, silent: isPolling);

    Provider.of<AnnouncementProvider>(context, listen: false)
        .fetchAnnouncements(user.id, silent: isPolling);

    // Role-specific Polling
    if (user.role == UserRole.admin) {
      Provider.of<UserProvider>(context, listen: false)
          .fetchAdminStats(isSilent: isPolling);
      Provider.of<UserProvider>(context, listen: false)
          .fetchReports(isSilent: isPolling);
    } else {
      final role = user.role == UserRole.consumer ? 'buyer' : 'both';
      Provider.of<TransactionProvider>(context, listen: false)
          .fetchOrders(user.id, role, silent: isPolling);
    }
  }

  void _openInlineChat(int userId, String userName, [Product? product]) {
    setState(() {
      _closeAllInline();
      _activeChatUserId = userId;
      _activeChatUserName = userName;
      _activeChatProduct = product;
    });
  }

  void _openInlineProductDetail(Product product) {
    setState(() {
      _closeAllInline();
      _activeProductDetail = product;
    });
  }

  void _openInlineTransactionHistory() {
    setState(() {
      _closeAllInline();
      _showTransactionHistory = true;
    });
  }

  void _closeAllInline() {
    setState(() {
      _activeChatUserId = null;
      _activeChatUserName = null;
      _activeChatProduct = null;
      _activeProductDetail = null;
      _showTransactionHistory = false;
      _showFavorites = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final user = userProvider.currentUser;
    final l10n = AppLocalizations.of(context)!;
    final langProvider = Provider.of<LanguageProvider>(context);

    if (user == null) {
      return Scaffold(body: Center(child: Text(l10n.pleaseLogin)));
    }

    final bool isDesktop = MediaQuery.of(context).size.width >= 900;
    final List<Widget> tabs = _getTabsByRole(user.role, isDesktop);
    final List<BottomNavigationBarItem> navItems = _getNavItemsByRole(
      user.role,
      l10n,
    );

    if (isDesktop) {
      return Scaffold(
        key: _scaffoldKey,
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? AppColors.darkBackground
            : const Color(0xFFF1F5F9), // Light background like image
        drawer: _buildDrawer(context, user, l10n, userProvider),
        body: Column(
          children: [
            // Web Header
            Container(
              height: 64,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xFF166534)
                    : const Color(0xFF00C853),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.menu, color: Colors.white),
                    onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Ethiopian Market place',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: kIsWeb ? 24 : 18,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Custom Language Toggle for Web
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF27AE60).withOpacity(0.5),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: InkWell(
                            onTap: () {
                              final newLocale =
                                  langProvider.currentLocale.languageCode ==
                                      'en'
                                  ? const Locale('am')
                                  : const Locale('en');
                              langProvider.changeLanguage(newLocale);
                            },
                            child: Text(
                              langProvider.currentLocale.languageCode == 'en' ? 'አማርኛ' : 'English',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF27AE60).withOpacity(0.5),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: InkWell(
                            onTap: () => _showProfileModal(context, user, l10n, userProvider),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.person, color: Colors.white, size: 16),
                                SizedBox(width: 4),
                                Text(
                                  'Profile',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Row(
                children: [
                  // Web Sidebar (Responsive Width)
                  LayoutBuilder(
                    builder: (context, constraints) {
                      double sidebarWidth =
                          MediaQuery.of(context).size.width * 0.18;
                      if (sidebarWidth < 180) sidebarWidth = 180;
                      if (sidebarWidth > 280) sidebarWidth = 280;

                      return Container(
                        width: sidebarWidth,
                        decoration: BoxDecoration(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? const Color(0xFF1E293B)
                              : const Color(0xFF94A3B8), // Neutral slate grey
                        ),
                        child: Column(
                          children: [
                            const SizedBox(height: 30),
                            CircleAvatar(
                              radius: 45,
                              backgroundColor: Colors.white,
                              backgroundImage: user.digitalIdPath != null
                                  ? NetworkImage(
                                      '${ApiService.imageBaseUrl}${user.digitalIdPath}',
                                    )
                                  : null,
                              child: user.digitalIdPath == null
                                  ? const Icon(
                                      Icons.person,
                                      size: 50,
                                      color: Colors.grey,
                                    )
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              user.fullName,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color:
                                    Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? Colors.white
                                    : Colors.black,
                              ),
                            ),
                            Text(
                              user.role.name[0].toUpperCase() +
                                  user.role.name.substring(1),
                              style: TextStyle(
                                color:
                                    Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? Colors.white70
                                    : Colors.black87,
                                fontSize: 13,
                              ),
                            ),
                            if (user.region != null && user.region!.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                '${user.region}, ${user.zone ?? ""}',
                                style: TextStyle(
                                  color: Theme.of(context).brightness == Brightness.dark
                                      ? Colors.white54
                                      : Colors.black54,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                            const SizedBox(height: 4),
                            Text(
                              user.phoneNumber,
                              style: TextStyle(
                                color: Theme.of(context).brightness == Brightness.dark
                                    ? Colors.white54
                                    : Colors.black54,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 30),
                            Expanded(
                              child: ListView.builder(
                                itemCount: navItems.length,
                                itemBuilder: (context, index) {
                                  final item = navItems[index];
                                  final chatProvider =
                                      Provider.of<ChatProvider>(context);
                                  final transProvider =
                                      Provider.of<TransactionProvider>(context);

                                  bool isSelected =
                                      _selectedIndex == index &&
                                      _activeChatUserId == null &&
                                      _activeProductDetail == null &&
                                      !_showTransactionHistory;

                                  int? badgeCount;
                                  if (item.label == l10n.messages) {
                                    badgeCount = chatProvider.unreadCount;
                                  }
                                  if (item.label == l10n.orders) {
                                    badgeCount = transProvider.orderCount;
                                  }

                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 4,
                                    ),
                                    child: ListTile(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 20,
                                          ),
                                      title: Row(
                                        children: [
                                          Text(
                                            item.label ?? "",
                                            style: TextStyle(
                                              color: isSelected
                                                  ? AppColors.neonGreen
                                                  : Colors.white,
                                              fontWeight: isSelected
                                                  ? FontWeight.bold
                                                  : FontWeight.normal,
                                              fontSize: 18,
                                            ),
                                          ),
                                          if (badgeCount != null &&
                                              badgeCount > 0) ...[
                                            const SizedBox(width: 12),
                                            Container(
                                              padding: const EdgeInsets.all(6),
                                              decoration: const BoxDecoration(
                                                color: Colors.redAccent,
                                                shape: BoxShape.circle,
                                              ),
                                              constraints: const BoxConstraints(
                                                minWidth: 24,
                                                minHeight: 24,
                                              ),
                                              child: Center(
                                                child: Text(
                                                  badgeCount.toString(),
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                      onTap: () {
                                        _closeAllInline();
                                        setState(() => _selectedIndex = index);
                                      },
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  // Content
                  Expanded(
                    child: _activeProductDetail != null
                        ? ProductDetailScreen(
                            product: _activeProductDetail!,
                            isInline: true,
                            onBack: _closeAllInline,
                            onChatOpen: _openInlineChat,
                          )
                        : (_showTransactionHistory
                            ? TransactionHistoryTab(
                                isInline: true,
                                onBack: _closeAllInline,
                              )
                            : (_activeChatUserId != null
                                ? ChatScreen(
                                    otherUserId: _activeChatUserId!,
                                    otherUserName: _activeChatUserName!,
                                    product: _activeChatProduct,
                                    isInline: true,
                                    onBack: _closeAllInline,
                                  )
                                : tabs[_selectedIndex])),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Mobile Layout
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: Text(
          _showTransactionHistory
              ? l10n.transactionHistory
              : _getAppBarTitleByRole(user.role, l10n, _selectedIndex),
        ),
        leading: _showTransactionHistory
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: _closeAllInline,
              )
            : IconButton(
                icon: const Icon(Icons.menu),
                onPressed: () => _scaffoldKey.currentState?.openDrawer(),
              ),
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF166534)
            : AppColors.primaryGreen,
        foregroundColor: Colors.white,
        actions: [
          TextButton(
            onPressed: () {
              final newLocale = langProvider.currentLocale.languageCode == 'en'
                  ? const Locale('am')
                  : const Locale('en');
              langProvider.changeLanguage(newLocale);
            },
            child: Text(
              langProvider.currentLocale.languageCode == 'en'
                  ? 'አማርኛ'
                  : 'English',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),

          IconButton(
            icon: const Icon(Icons.account_circle, size: 28),
            onPressed: () => _showProfileModal(context, user, l10n, userProvider),
          ),
        ],
      ),
      drawer: _buildDrawer(context, user, l10n, userProvider),
      body: _showTransactionHistory
          ? TransactionHistoryTab(
              isInline: true,
              onBack: _closeAllInline,
            )
          : tabs[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) async {
          final l10n = AppLocalizations.of(context)!;
          if (navItems[index].label == l10n.messages) {
            Provider.of<ChatProvider>(
              context,
              listen: false,
            ).markMessagesAsRead();
          }
          if (navItems[index].label == l10n.orders) {
            final user = Provider.of<UserProvider>(
              context,
              listen: false,
            ).currentUser;
            if (user != null) {
              final role = user.role == UserRole.consumer ? 'buyer' : 'both';
              // Mark as viewed FIRST to ensure server update starts before tab build
              await Provider.of<TransactionProvider>(
                context,
                listen: false,
              ).markAsViewed(user.id, role);
            }
          }
          setState(() {
            _selectedIndex = index;
            _showFavorites = false; // Reset favorites when using bottom nav
            _closeAllInline();
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primaryGreen,
        unselectedItemColor: const Color.fromARGB(255, 22, 86, 198),
        items: navItems,
      ),
    );
  }

  List<Widget> _getTabsByRole(UserRole role, bool isDesktop) {
    switch (role) {
      case UserRole.transporter:
        return [
          const HomeTab(),
          const TransporterDutyTab(),
          isDesktop
              ? MessagesTab(onChatOpen: _openInlineChat)
              : const MessagesTab(),
        ];
      case UserRole.consumer:
        return [
          const HomeTab(),
          ProductsTab(
            onChatOpen: isDesktop ? _openInlineChat : null,
            onProductOpen: isDesktop ? _openInlineProductDetail : null,
            showOnlyFavorites: _showFavorites,
          ),
          const TransportTab(),
          isDesktop
              ? MessagesTab(onChatOpen: _openInlineChat)
              : const MessagesTab(),
          const OrdersTab(),
        ];
      default: // Farmer, Trader
        return [
          const HomeTab(),
          ProductsTab(
            onChatOpen: isDesktop ? _openInlineChat : null,
            onProductOpen: isDesktop ? _openInlineProductDetail : null,
            showOnlyFavorites: _showFavorites,
          ),
          const TransportTab(),
          MyStockTab(onProductOpen: isDesktop ? _openInlineProductDetail : null),
          isDesktop
              ? MessagesTab(onChatOpen: _openInlineChat)
              : const MessagesTab(),
          const OrdersTab(),
        ];
    }
  }

  List<BottomNavigationBarItem> _getNavItemsByRole(
    UserRole role,
    AppLocalizations l10n,
  ) {
    if (role == UserRole.transporter) {
      return [
        BottomNavigationBarItem(
          icon: const Icon(Icons.home_outlined),
          label: l10n.home,
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.local_shipping_outlined),
          label: l10n.transport,
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.message_outlined),
          label: l10n.messages,
        ),
      ];
    }

    List<BottomNavigationBarItem> items = [
      BottomNavigationBarItem(
        icon: const Icon(Icons.home_outlined),
        label: l10n.home,
      ),
      BottomNavigationBarItem(
        icon: const Icon(Icons.shopping_bag_outlined),
        label: l10n.products,
      ),
      BottomNavigationBarItem(
        icon: const Icon(Icons.local_shipping_outlined),
        label: l10n.transport,
      ),
    ];

    if (role != UserRole.consumer) {
      items.add(
        BottomNavigationBarItem(
          icon: const Icon(Icons.inventory_2_outlined),
          label: l10n.myStock,
        ),
      );
    }

    final chatProvider = Provider.of<ChatProvider>(context);
    final transProvider = Provider.of<TransactionProvider>(context);

    items.add(
      BottomNavigationBarItem(
        icon: Badge(
          isLabelVisible: chatProvider.hasNewMessages,
          label: Text(chatProvider.unreadCount.toString()),
          child: const Icon(Icons.message_outlined),
        ),
        label: l10n.messages,
      ),
    );
    items.add(
      BottomNavigationBarItem(
        icon: Badge(
          isLabelVisible: transProvider.orderCount > 0,
          label: Text(transProvider.orderCount.toString()),
          child: const Icon(Icons.assignment_outlined),
        ),
        label: l10n.orders,
      ),
    );

    return items;
  }

  Widget _buildDrawer(
    BuildContext context,
    User user,
    AppLocalizations l10n,
    UserProvider userProvider,
  ) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: AppColors.primaryGreen),
            child: Center(
              child: Text(
                'Ethiopian Marketplace', // Fallback, or l10n.appName if defined
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          if (user.role == UserRole.farmer || user.role == UserRole.trader)
            ListTile(
              leading: const Icon(
                Icons.add_box_outlined,
                color: AppColors.primaryGreen,
              ),
              title: Text(
                l10n.addNewProduct,
                style: const TextStyle(
                  color: AppColors.primaryGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                if (kIsWeb) {
                  showDialog(
                    context: context,
                    builder: (_) => Dialog(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: 600,
                          maxHeight: MediaQuery.of(context).size.height * 0.8,
                        ),
                        child: const AddProductPage(),
                      ),
                    ),
                  );
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddProductPage()),
                  );
                }
              },
            ),
          if (user.role != UserRole.transporter)
            ListTile(
              leading: const Icon(Icons.favorite_border, color: Colors.redAccent),
              title: Text(l10n.favorites),
              onTap: () {
                Navigator.pop(context); // Close drawer
                _closeAllInline();
                setState(() {
                  _selectedIndex = 1; // Products tab (standard for all but Transporter)
                  _showFavorites = true;
                });
              },
            ),
          ListTile(
            leading: const Icon(Icons.assessment_outlined),
            title: Text(l10n.reports),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SendReportScreen()),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.settings),
            title: Text(l10n.settings),
            onTap: () {
              Navigator.pop(context); // Close drawer
              showDialog(
                context: context,
                builder: (context) => const SettingsDialog(),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: Text(l10n.transactionHistory),
            onTap: () {
              Navigator.pop(context);
              if (kIsWeb) {
                _openInlineTransactionHistory();
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const TransactionHistoryTab(),
                  ),
                );
              }
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(l10n.aboutUs),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.contact_support_outlined),
            title: Text(l10n.contact),
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  String _getAppBarTitleByRole(
    UserRole role,
    AppLocalizations l10n,
    int index,
  ) {
    final List<String> transporterTitles = [
      l10n.home,
      l10n.transportRequests,
      l10n.messages,
    ];
    final List<String> consumerTitles = [
      l10n.home,
      l10n.products,
      l10n.transport,
      l10n.messages,
      l10n.myOrders,
    ];
    final List<String> standardTitles = [
      l10n.home,
      l10n.products,
      l10n.transport,
      l10n.myStock,
      l10n.messages,
      l10n.orders,
    ];

    try {
      if (role == UserRole.transporter) return transporterTitles[index];
      if (role == UserRole.consumer) return consumerTitles[index];
      return standardTitles[index];
    } catch (_) {
      return l10n.appName;
    }
  }

  void _showProfileModal(BuildContext context, User user, AppLocalizations l10n, UserProvider userProvider) {
    showDialog(
      context: context,
      builder: (ctx) => ProfileSettingsDialog(user: user),
    );
  }
}

class _PlaceholderTab extends StatelessWidget {
  final String title;
  final IconData icon;
  const _PlaceholderTab({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(fontSize: 18, color: Colors.grey)),
        ],
      ),
    );
  }
}





