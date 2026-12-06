import 'package:flutter/material.dart';

import '../notebooks/notebooks_screen.dart';
import '../notes/notes_screen.dart';
import '../search/search_screen.dart';
import '../settings/settings_screen.dart';

/// Root shell with animated, minimal bottom navigation.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  static const List<Widget> _pages = <Widget>[
    NotesScreen(),
    NotebooksScreen(),
    SearchScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border(
            top: BorderSide(
              color: isDark
                  ? const Color(0xFF262A33)
                  : const Color(0xFFECECF2),
              width: 1,
            ),
          ),
        ),
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            backgroundColor: colors.surface,
            indicatorColor: Colors.transparent,
            elevation: 0,
            height: 68,
            labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>(
              (Set<WidgetState> states) {
                final bool selected = states.contains(WidgetState.selected);
                return TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected
                      ? colors.primary
                      : colors.onSurfaceVariant,
                );
              },
            ),
          ),
          child: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (int i) {
              if (i != _index) setState(() => _index = i);
            },
            height: 68,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: <NavigationDestination>[
              NavigationDestination(
                icon: _AnimatedNavIcon(
                  icon: Icons.note_alt_outlined,
                  selectedIcon: Icons.note_alt_rounded,
                  selected: _index == 0,
                  activeColor: colors.primary,
                  inactiveColor: colors.onSurfaceVariant,
                ),
                label: 'Notes',
              ),
              NavigationDestination(
                icon: _AnimatedNavIcon(
                  icon: Icons.library_books_outlined,
                  selectedIcon: Icons.auto_stories_rounded,
                  selected: _index == 1,
                  activeColor: colors.primary,
                  inactiveColor: colors.onSurfaceVariant,
                ),
                label: 'Notebooks',
              ),
              NavigationDestination(
                icon: _AnimatedNavIcon(
                  icon: Icons.search_outlined,
                  selectedIcon: Icons.manage_search_rounded,
                  selected: _index == 2,
                  activeColor: colors.primary,
                  inactiveColor: colors.onSurfaceVariant,
                ),
                label: 'Search',
              ),
              NavigationDestination(
                icon: _AnimatedNavIcon(
                  icon: Icons.tune_outlined,
                  selectedIcon: Icons.tune_rounded,
                  selected: _index == 3,
                  activeColor: colors.primary,
                  inactiveColor: colors.onSurfaceVariant,
                ),
                label: 'Settings',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Swaps between distinct outline/filled glyphs with a short scale-and-turn
/// transition whenever its destination becomes selected or unselected.
class _AnimatedNavIcon extends StatelessWidget {
  const _AnimatedNavIcon({
    required this.icon,
    required this.selectedIcon,
    required this.selected,
    required this.activeColor,
    required this.inactiveColor,
  });

  final IconData icon;
  final IconData selectedIcon;
  final bool selected;
  final Color activeColor;
  final Color inactiveColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 28,
      height: 28,
      child: Center(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 260),
          reverseDuration: const Duration(milliseconds: 200),
          switchInCurve: Curves.easeOutBack,
          switchOutCurve: Curves.easeIn,
          transitionBuilder: (Widget child, Animation<double> animation) {
            final Animation<double> rotation = Tween<double>(
              begin: -0.08,
              end: 0,
            ).animate(animation);
            return FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: animation,
                child: RotationTransition(
                  turns: rotation,
                  child: child,
                ),
              ),
            );
          },
          child: Icon(
            selected ? selectedIcon : icon,
            key: ValueKey<bool>(selected),
            size: 23,
            color: selected ? activeColor : inactiveColor,
          ),
        ),
      ),
    );
  }
}
