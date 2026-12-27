import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import '../gen/colors.gen.dart';

class CustomNavItem {
  const CustomNavItem({required this.icon, required this.label});

  /// An `Icon`, or `ImageIcon(AssetImage(Assets.icons.x.path))` so that the
  /// selected color applies.
  final Widget icon;
  final String label;
}

/// Bottom tabs. Pair it with an `IndexedStack` so every tab keeps its state.
class CustomBottomNavBar extends StatelessWidget {
  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<CustomNavItem> items;

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      type: BottomNavigationBarType.fixed,
      backgroundColor: AppColors.cFFFFFF,
      selectedItemColor: AppColors.allPrimaryColor,
      unselectedItemColor: AppColors.c949494,
      selectedFontSize: 12.sp,
      unselectedFontSize: 12.sp,
      iconSize: 24.sp,
      items: [
        for (final CustomNavItem item in items)
          BottomNavigationBarItem(icon: item.icon, label: item.label),
      ],
    );
  }
}
