import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_app_bar.dart';
import 'stock_take_screen.dart';

class _MenuItem {
  final String label;
  final IconData icon;
  final Widget Function(String storeId, String userId) screenBuilder;

  const _MenuItem({
    required this.label,
    required this.icon,
    required this.screenBuilder,
  });
}

class MainMenuScreen extends StatelessWidget {
  final String storeId;
  final String userId;

  const MainMenuScreen({
    super.key,
    required this.storeId,
    required this.userId,
  });

  static final List<_MenuItem> _menuItems = [
    _MenuItem(
      label: 'Ordering',
      icon: Icons.assignment_outlined,
      screenBuilder: (s, u) => _PlaceholderScreen(title: 'Ordering', storeId: s, userId: u),
    ),
    _MenuItem(
      label: 'Receiving',
      icon: Icons.people_outlined,
      screenBuilder: (s, u) => _PlaceholderScreen(title: 'Receiving', storeId: s, userId: u),
    ),
    _MenuItem(
      label: 'Return',
      icon: Icons.replay_outlined,
      screenBuilder: (s, u) => _PlaceholderScreen(title: 'Return', storeId: s, userId: u),
    ),
    _MenuItem(
      label: 'Confirm Return',
      icon: Icons.checklist_outlined,
      screenBuilder: (s, u) => _PlaceholderScreen(title: 'Confirm Return', storeId: s, userId: u),
    ),
    _MenuItem(
      label: 'Transfer Out',
      icon: Icons.logout_outlined,
      screenBuilder: (s, u) => _PlaceholderScreen(title: 'Transfer Out', storeId: s, userId: u),
    ),
    _MenuItem(
      label: 'Verify Transfer',
      icon: Icons.login_outlined,
      screenBuilder: (s, u) => _PlaceholderScreen(title: 'Verify Transfer', storeId: s, userId: u),
    ),
    _MenuItem(
      label: 'Transfer Note',
      icon: Icons.description_outlined,
      screenBuilder: (s, u) => _PlaceholderScreen(title: 'Transfer Note', storeId: s, userId: u),
    ),
    _MenuItem(
      label: 'Material\nRequisition',
      icon: Icons.task_outlined,
      screenBuilder: (s, u) => _PlaceholderScreen(title: 'Material Requisition', storeId: s, userId: u),
    ),
    _MenuItem(
      label: 'Disposal',
      icon: Icons.liquor_outlined,
      screenBuilder: (s, u) => _PlaceholderScreen(title: 'Disposal', storeId: s, userId: u),
    ),
    _MenuItem(
      label: 'Stock Take',
      icon: Icons.shopping_cart_outlined,
      screenBuilder: (s, u) => StockTakeScreen(storeId: s, userId: u),
    ),
    _MenuItem(
      label: 'CDO Confirm\nPickup',
      icon: Icons.people_alt_outlined,
      screenBuilder: (s, u) => _PlaceholderScreen(title: 'CDO Confirm Pickup', storeId: s, userId: u),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        storeId: storeId,
        userId: userId,
        title: 'Main Menu',
        showBack: false,
        action: Padding(
          padding: const EdgeInsets.only(right: 8),
          child: Icon(Icons.home, color: AppColors.white, size: 28),
        ),
      ),
      backgroundColor: AppColors.lightGrey,
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 0.85,
        ),
        itemCount: _menuItems.length,
        itemBuilder: (context, index) {
          final item = _menuItems[index];
          return _MenuItemCard(
            label: item.label,
            icon: item.icon,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => item.screenBuilder(storeId, userId),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MenuItemCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _MenuItemCard({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: const BoxDecoration(
              color: AppColors.menuBlue,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: AppColors.white,
              size: 36,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.darkText,
              fontSize: 13,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

/// Placeholder screen for menu items not yet implemented
class _PlaceholderScreen extends StatelessWidget {
  final String title;
  final String storeId;
  final String userId;

  const _PlaceholderScreen({
    required this.title,
    required this.storeId,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        storeId: storeId,
        userId: userId,
        title: title,
        showBack: true,
      ),
      body: Center(
        child: Text(
          title,
          style: const TextStyle(fontSize: 20, color: AppColors.textGrey),
        ),
      ),
    );
  }
}
