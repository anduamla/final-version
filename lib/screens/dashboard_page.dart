import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_app/l10n/app_localizations.dart';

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
import 'add_product_screen.dart';
import '../models/user.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final user = userProvider.currentUser;
    final l10n = AppLocalizations.of(context)!;

    if (user == null) {
      return Scaffold(
        body: Center(child: Text(AppLocalizations.of(context)!.pleaseLogin)),
      );
    }

    // Role-based Layout Setup
    final List<Widget> tabs = _getTabsByRole(user.role);
    final List<BottomNavigationBarItem> navItems = _getNavItemsByRole(
      user.role,
      l10n,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(_getAppBarTitleByRole(user.role, l10n, _selectedIndex)),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.language),
            onPressed: () {
              final langProvider = Provider.of<LanguageProvider>(
                context,
                listen: false,
              );
              final newLocale = langProvider.currentLocale.languageCode == 'en'
                  ? const Locale('am')
                  : const Locale('en');
              langProvider.changeLanguage(newLocale);
            },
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
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: AppColors.primaryGreen),
              accountName: Text(user.fullName),
              accountEmail: Text(user.phoneNumber),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.person,
                  color: AppColors.primaryGreen,
                  size: 40,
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
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddProductPage()),
                  );
                },
              ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: Text(l10n.settings), // System settings or similar
              onTap: () => Navigator.pop(context),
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
              title: Text(
                l10n.logout,
                style: const TextStyle(color: Colors.red),
              ),
              onTap: () {
                userProvider.logout();
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
            ),
          ],
        ),
      ),
      body: tabs[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() => _selectedIndex = index);
          // If messages tab is selected (index 3 or 4 depending on role)
          final navItems = _getNavItemsByRole(
            Provider.of<UserProvider>(context, listen: false).currentUser!.role,
            AppLocalizations.of(context)!,
          );
          if (navItems[index].label == AppLocalizations.of(context)!.messages) {
            Provider.of<ChatProvider>(
              context,
              listen: false,
            ).markMessagesAsRead();
          }
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primaryGreen,
        unselectedItemColor: AppColors.textSecondary,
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
          const ProductsTab(),
          const TransportTab(),
          const MessagesTab(),
          const OrdersTab(),
        ];
      default: // Farmer, Trader
        return [
          const HomeTab(),
          const ProductsTab(),
          const TransportTab(),
          const MyStockTab(),
          const MessagesTab(),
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
