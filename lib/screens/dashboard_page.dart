import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_app/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../providers/language_provider.dart';
import '../providers/user_provider.dart';
import '../utils/app_colors.dart';
import 'tabs/products_tab.dart';
import 'tabs/messages_tab.dart';
import 'tabs/home_tab.dart';
import 'tabs/my_stock_tab.dart';
import 'tabs/orders_tab.dart';
import 'tabs/transport_tab.dart';
import '../providers/chat_provider.dart';
import '../models/user.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import 'add_product_screen.dart';
import 'chat_screen.dart';
import 'product_detail_screen.dart';
import 'tabs/transaction_history_tab.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Web-specific inline state
  int? _activeChatUserId;
  String? _activeChatUserName;
  Product? _activeChatProduct;
  Product? _activeProductDetail;
  bool _showTransactionHistory = false;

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

    final List<Widget> tabs = _getTabsByRole(user.role);
    final List<BottomNavigationBarItem> navItems = _getNavItemsByRole(
      user.role,
      l10n,
    );

    if (kIsWeb) {
      return Scaffold(
        key: _scaffoldKey,
        backgroundColor: const Color(0xFFF8FAFC),
        drawer: _buildDrawer(context, user, l10n, userProvider),
        body: Column(
          children: [
            // Web Header
            Container(
              height: 64,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: const BoxDecoration(color: Color(0xFF00C853)),
              child: Stack(
                children: [
                  Center(
                    child: const Text(
                      'Ethiopian Market place',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.menu, color: Colors.white),
                        onPressed: () =>
                            _scaffoldKey.currentState?.openDrawer(),
                      ),
                      const Spacer(),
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
                                langProvider.currentLocale.languageCode == 'en'
                                ? const Locale('am')
                                : const Locale('en');
                            langProvider.changeLanguage(newLocale);
                          },
                          child: const Text(
                            'EN | አማ',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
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
                          onTap: () {
                            userProvider.logout();
                            Navigator.of(
                              context,
                            ).popUntil((route) => route.isFirst);
                          },
                          child: const Text(
                            'logout',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ],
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
                        decoration: const BoxDecoration(
                          color: Color(0xFF9BAAB9),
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
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            Text(
                              user.role.name[0].toUpperCase() +
                                  user.role.name.substring(1),
                              style: const TextStyle(
                                color: Colors.black54,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 30),
                            Expanded(
                              child: ListView.builder(
                                itemCount: navItems.length,
                                itemBuilder: (context, index) {
                                  final item = navItems[index];
                                  bool isSelected =
                                      _selectedIndex == index &&
                                      _activeChatUserId == null &&
                                      _activeProductDetail == null &&
                                      !_showTransactionHistory;

                                  // Icon mapping based on labels
                                  IconData iconData = Icons.home;
                                  if (item.label == l10n.products)
                                    iconData = Icons.grid_view;
                                  if (item.label == l10n.transport)
                                    iconData = Icons.local_shipping_outlined;
                                  if (item.label == l10n.myStock)
                                    iconData = Icons.inventory_2_outlined;
                                  if (item.label == l10n.messages)
                                    iconData = Icons.chat_bubble_outline;
                                  if (item.label == l10n.orders)
                                    iconData = Icons.assignment_outlined;

                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 4,
                                    ),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? const Color(0xFFC8E6C9)
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(15),
                                      ),
                                      child: ListTile(
                                        leading: Icon(
                                          iconData,
                                          color: isSelected
                                              ? const Color(0xFF2E7D32)
                                              : Colors.orange.withOpacity(0.7),
                                        ),
                                        title: Text(
                                          item.label ?? "",
                                          style: TextStyle(
                                            color: isSelected
                                                ? const Color(0xFF2E7D32)
                                                : Colors.black,
                                            fontWeight: isSelected
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                            fontSize: 16,
                                          ),
                                        ),
                                        onTap: () {
                                          _closeAllInline();
                                          setState(
                                            () => _selectedIndex = index,
                                          );
                                        },
                                      ),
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
        title: Text(_getAppBarTitleByRole(user.role, l10n, _selectedIndex)),
        backgroundColor: AppColors.primaryGreen,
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
                  ? 'አማ|eng'
                  : 'eng|አማ',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              userProvider.logout();
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          ),
        ],
      ),
      drawer: _buildDrawer(context, user, l10n, userProvider),
      body: tabs[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() => _selectedIndex = index);
          if (navItems[index].label == l10n.messages) {
            Provider.of<ChatProvider>(
              context,
              listen: false,
            ).markMessagesAsRead();
          }
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primaryGreen,
        unselectedItemColor: const Color.fromARGB(255, 22, 86, 198),
        items: navItems,
      ),
    );
  }

  List<Widget> _getTabsByRole(UserRole role) {
    switch (role) {
      case UserRole.transporter:
        return [
          const HomeTab(),
          const _PlaceholderTab(
            title: 'Requested Transport',
            icon: Icons.local_shipping_outlined,
          ),
          const MessagesTab(),
        ];
      case UserRole.consumer:
        return [
          const HomeTab(),
          ProductsTab(
            onChatOpen: _openInlineChat,
            onProductOpen: _openInlineProductDetail,
          ),
          const TransportTab(),
          MessagesTab(onChatOpen: _openInlineChat),
          const OrdersTab(),
        ];
      default: // Farmer, Trader
        return [
          const HomeTab(),
          ProductsTab(
            onChatOpen: _openInlineChat,
            onProductOpen: _openInlineProductDetail,
          ),
          const TransportTab(),
          MyStockTab(onProductOpen: _openInlineProductDetail),
          MessagesTab(onChatOpen: _openInlineChat),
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

    items.add(
      BottomNavigationBarItem(
        icon: Badge(
          isLabelVisible: chatProvider.hasNewMessages,
          child: const Icon(Icons.message_outlined),
        ),
        label: l10n.messages,
      ),
    );
    items.add(
      BottomNavigationBarItem(
        icon: const Icon(Icons.assignment_outlined),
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
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: AppColors.primaryGreen),
            accountName: Text(user.fullName),
            accountEmail: Text(user.phoneNumber),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              backgroundImage: user.digitalIdPath != null
                  ? NetworkImage(
                      '${ApiService.imageBaseUrl}${user.digitalIdPath}',
                    )
                  : null,
              child: user.digitalIdPath == null
                  ? const Icon(
                      Icons.person,
                      color: AppColors.primaryGreen,
                      size: 40,
                    )
                  : null,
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
                        constraints: const BoxConstraints(maxWidth: 600),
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
          ListTile(
            leading: const Icon(Icons.settings),
            title: Text(l10n.settings),
            onTap: () => Navigator.pop(context),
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
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: Text(l10n.logout, style: const TextStyle(color: Colors.red)),
            onTap: () {
              userProvider.logout();
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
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
