import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// ── Fixed heights ──────────────────────────────────────────────────────────
/// Height of the two-line status row (Store + User ID)
const double _kStatusBarHeight = 36.0;
/// Total height of our custom app bar
const double _kTotalAppBarHeight = _kStatusBarHeight + kToolbarHeight;

// ── Status bar ─────────────────────────────────────────────────────────────

class AppStatusBar extends StatelessWidget {
  final String storeId;
  final String userId;

  const AppStatusBar({
    super.key,
    required this.storeId,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primaryBlue,
      width: double.infinity,
      height: _kStatusBarHeight,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.max,
        children: [
          Text(
            'Store  $storeId',
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 12,
              height: 1.1,
            ),
          ),
          Text(
            'User ID  $userId',
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 12,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

// ── CustomAppBar ───────────────────────────────────────────────────────────

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String storeId;
  final String userId;
  final String title;
  final bool showBack;
  final Widget? action;

  const CustomAppBar({
    super.key,
    required this.storeId,
    required this.userId,
    required this.title,
    this.showBack = false,
    this.action,
  });

  @override
  Size get preferredSize => const Size.fromHeight(_kTotalAppBarHeight);

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: SizedBox(
        height: _kTotalAppBarHeight,
        child: Column(
          mainAxisSize: MainAxisSize.max,
          children: [
            AppStatusBar(storeId: storeId, userId: userId),
            Expanded(
              child: Container(
                color: AppColors.primaryBlue,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    if (showBack)
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back,
                            color: AppColors.white),
                        padding: EdgeInsets.zero,
                      )
                    else
                      const SizedBox(width: 48),
                    Expanded(
                      child: Center(
                        child: Text(
                          title,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    if (action != null)
                      action!
                    else
                      const SizedBox(width: 48),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── LoginAppBar ────────────────────────────────────────────────────────────

class LoginAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String storeId;

  const LoginAppBar({super.key, required this.storeId});

  @override
  Size get preferredSize => const Size.fromHeight(_kTotalAppBarHeight);

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: SizedBox(
        height: _kTotalAppBarHeight,
        child: Column(
          mainAxisSize: MainAxisSize.max,
          children: [
            // Status bar — Store shown, User ID blank
            Container(
              color: AppColors.primaryBlue,
              width: double.infinity,
              height: _kStatusBarHeight,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.max,
                children: const [
                  Text(
                    'Store  0049',
                    style: TextStyle(
                        color: AppColors.white, fontSize: 12, height: 1.1),
                  ),
                  Text(
                    'User ID',
                    style: TextStyle(
                        color: AppColors.white, fontSize: 12, height: 1.1),
                  ),
                ],
              ),
            ),
            // Title bar
            Expanded(
              child: Container(
                color: AppColors.primaryBlue,
                child: const Center(
                  child: Text(
                    'ACMM Store',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
