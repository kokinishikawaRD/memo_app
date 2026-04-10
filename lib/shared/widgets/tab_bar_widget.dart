import 'package:flutter/material.dart';
import '../../core/models/tab_config.dart';
import '../../core/theme/app_theme.dart';

class AppTabBar extends StatelessWidget {
  final List<TabConfig> tabs;
  final int activeIndex;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onSettingsTap;

  const AppTabBar({
    super.key,
    required this.tabs,
    required this.activeIndex,
    required this.onTabSelected,
    required this.onSettingsTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor =
        isDark ? AppColors.onSurfaceDark : AppColors.onSurfaceLight;
    final inactiveColor = isDark
        ? AppColors.secondaryTextDark
        : AppColors.secondaryTextLight;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 48,
          child: Row(
            children: [
              // タブ一覧（スクロール可能）
              Expanded(
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.only(left: AppSpacing.s12),
                  itemCount: tabs.length,
                  itemBuilder: (_, i) {
                    final isActive = i == activeIndex;
                    return GestureDetector(
                      onTap: () => onTabSelected(i),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s12),
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              tabs[i].label,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: isActive
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color:
                                    isActive ? activeColor : inactiveColor,
                              ),
                            ),
                            const SizedBox(height: 4),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              height: 2,
                              width: 48,
                              decoration: BoxDecoration(
                                color: isActive
                                    ? activeColor
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(1),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              // 設定アイコン
              IconButton(
                onPressed: onSettingsTap,
                icon: Icon(
                  Icons.settings_outlined,
                  color: inactiveColor,
                  size: 22,
                ),
              ),
            ],
          ),
        ),
        Divider(
          height: 1,
          thickness: 1,
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ],
    );
  }
}
