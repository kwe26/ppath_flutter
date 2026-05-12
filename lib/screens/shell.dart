import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets/fun_nav_bar.dart';
import 'home.dart';
import 'shop.dart';
import 'wallet.dart';
import 'notifications.dart';
import 'profile.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _i = 0;
  final _pages = const [
    HomeScreen(),
    ShopScreen(),
    WalletScreen(),
    NotificationsScreen(),
    ProfileScreen(),
  ];

  static const _items = <FunNavItem>[
    FunNavItem(Icons.home_rounded, 'Home', AppColors.primary),
    FunNavItem(Icons.storefront_rounded, 'Shop', AppColors.orange),
    FunNavItem(
        Icons.account_balance_wallet_rounded, 'Wallet', AppColors.tertiary),
    FunNavItem(Icons.notifications_rounded, 'Inbox', AppColors.accent),
    FunNavItem(Icons.person_rounded, 'Me', AppColors.pink),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: KeyedSubtree(key: ValueKey(_i), child: _pages[_i]),
        ),
      ),
      bottomNavigationBar: FunBottomNavBar(
        index: _i,
        items: _items,
        onChanged: (v) => setState(() => _i = v),
      ),
    );
  }
}
