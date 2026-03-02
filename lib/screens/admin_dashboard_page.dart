import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../utils/app_colors.dart';
import '../../l10n/app_localizations.dart';
import 'tabs/admin_user_verification_tab.dart';
import 'tabs/admin_market_price_tab.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final userProvider = Provider.of<UserProvider>(context);

    final List<Widget> pages = [
      const AdminUserVerificationTab(),
      const AdminMarketPriceTab(),
      Center(child: Text(l10n.settings)),
      Center(child: Text(l10n.messages)),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F9),
      body: Column(
        children: [
          // Top Header Bar
          Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: const BoxDecoration(
              color: AppColors.primaryGreen,
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
            ),
            child: Row(
              children: [
                const Icon(Icons.menu, color: Colors.white),
                const SizedBox(width: 16),
                const Text(
                  'Admin Control Panel',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: () {
                    userProvider.logout();
                    Navigator.of(context).pushReplacementNamed('/landing');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white.withOpacity(0.2),
                    foregroundColor: Colors.white,
                    elevation: 0,
                  ),
                  child: const Text('Logout'),
                ),
              ],
            ),
          ),

          Expanded(
            child: Row(
              children: [
                // Sidebar
                Container(
                  width: 200,
                  color: const Color(0xFF334155),
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      // Profile Section
                      Column(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: Colors.white.withOpacity(0.1),
                            child: const Icon(
                              Icons.person,
                              color: Colors.white,
                              size: 40,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Admin',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'System Administrator',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.6),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 30),
                      _buildSidebarItem(
                        0,
                        Icons.verified_user,
                        'User Verification',
                      ),
                      _buildSidebarItem(
                        1,
                        Icons.trending_up,
                        'Post Market Price',
                      ),
                      _buildSidebarItem(2, Icons.settings, 'System Settings'),
                      _buildSidebarItem(3, Icons.history, 'Activity Logs'),
                    ],
                  ),
                ),

                // Content Area
                Expanded(child: pages[_selectedIndex]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarItem(int index, IconData icon, String label) {
    bool isSelected = _selectedIndex == index;
    return InkWell(
      onTap: () => setState(() => _selectedIndex = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.white.withOpacity(0.05)
              : Colors.transparent,
          border: isSelected
              ? const Border(
                  left: BorderSide(color: AppColors.primaryGreen, width: 4),
                )
              : null,
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.white70,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
