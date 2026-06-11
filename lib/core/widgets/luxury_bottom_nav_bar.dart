import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../pages/homeP.dart';
import '../../pages/exploreP.dart';
import '../../pages/bookmarkP.dart';
import '../../pages/profileP.dart';
import '../providers/auth_provider.dart';
import 'page_routes.dart';

/// Luxury glassmorphic bottom navigation bar
/// Features: frosted glass effect, rounded corners, floating design
class LuxuryBottomNavBar extends ConsumerWidget {
  final int activeIndex;

  const LuxuryBottomNavBar({
    super.key,
    required this.activeIndex,
  });

  static const Color kGold = Color(0xFFC9A633);
  static const Color kActiveColor = Color(0xFF0D3B2E);
  static const Color kInactiveColor = Color(0xFFFFFBF0);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        color: kGold,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Container(
          height: 56, // Compact height for bottom nav
          padding:
              const EdgeInsets.only(left: 20, right: 20, top: 8, bottom: 8),
          alignment: Alignment.bottomCenter,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: _LuxuryNavItem(
                  label: 'Home',
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home_rounded,
                  isActive: activeIndex == 0,
                  onTap: () => _navigateToHome(context),
                ),
              ),
              Expanded(
                child: _LuxuryNavItem(
                  label: 'Explore',
                  icon: Icons.search_outlined,
                  activeIcon: Icons.search,
                  isActive: activeIndex == 1,
                  onTap: () => _navigateToExplore(context),
                ),
              ),
              Expanded(
                child: _LuxuryNavItem(
                  label: 'Bookmark',
                  icon: Icons.favorite_border_rounded,
                  activeIcon: Icons.favorite_rounded,
                  isActive: activeIndex == 2,
                  onTap: () => _navigateToBookmark(context, ref),
                ),
              ),
              Expanded(
                child: _LuxuryNavItem(
                  label: 'Profile',
                  icon: Icons.person_outline_rounded,
                  activeIcon: Icons.person_rounded,
                  isActive: activeIndex == 3,
                  onTap: () => _navigateToProfile(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToHome(BuildContext context) {
    if (activeIndex == 0) return;
    Navigator.pushReplacement(
      context,
      FadePageRoute(
        page: const HomePage(
          initialTabIndex: 0,
        ),
      ),
    );
  }

  void _navigateToExplore(BuildContext context) {
    if (activeIndex == 1) return;
    Navigator.pushReplacement(
      context,
      FadePageRoute(page: const ExplorePage()),
    );
  }

  void _navigateToBookmark(BuildContext context, WidgetRef ref) {
    if (activeIndex == 2) return;

    final user = ref.read(authProvider).user;
    final isGuest = user == null;

    // Guests cannot access bookmarks - require login
    if (isGuest) {
      _showLoginPrompt(context, 'Bookmarks');
      return;
    }

    Navigator.pushReplacement(
      context,
      FadePageRoute(page: const BookmarkPage()),
    );
  }

  void _navigateToProfile(BuildContext context) {
    if (activeIndex == 3) return;
    Navigator.pushReplacement(
      context,
      FadePageRoute(page: const ProfilePage()),
    );
  }

  void _showLoginPrompt(BuildContext context, String feature) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text('Sign In Required'),
        content: Text('Please sign in to access $feature'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: kGold,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const ProfilePage(),
                ),
              );
            },
            child: const Text('Sign In', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

/// Luxury navigation item with smooth animations
class _LuxuryNavItem extends StatefulWidget {
  const _LuxuryNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool isActive;
  final VoidCallback onTap;

  @override
  State<_LuxuryNavItem> createState() => _LuxuryNavItemState();
}

class _LuxuryNavItemState extends State<_LuxuryNavItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.isActive
        ? LuxuryBottomNavBar.kActiveColor
        : LuxuryBottomNavBar.kInactiveColor.withValues(alpha: 0.9);

    return GestureDetector(
      behavior: HitTestBehavior.opaque, // Maximize touch area
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap();
      },
      onTapCancel: () => _controller.reverse(),
      child: Container(
        height: double.infinity,
        alignment: Alignment.center,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: Container(
            constraints: const BoxConstraints(
              minWidth: 50,
              maxWidth: 70,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: null,
            child: Icon(
              widget.isActive ? widget.activeIcon : widget.icon,
              color: color,
              size: widget.isActive ? 28 : 26,
            ),
          ),
        ),
      ),
    );
  }
}
