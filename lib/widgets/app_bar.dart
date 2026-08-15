import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';
import '../utils/app_routes.dart';
import 'search_bar.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 1200) {
          return _buildDesktopAppBar(context);
        } else if (constraints.maxWidth > 800) {
          return _buildTabletAppBar(context);
        }
        return _buildMobileAppBar(context);
      },
    );
  }

  Widget _buildDesktopAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      elevation: 0,
      automaticallyImplyLeading: false,
      title: null,
      actions: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: CustomSearchBar(),
          ),
        ),
        const _LogoHomeButton(height: 38),
        _buildMenuButton(context, 'Research', Icons.menu_book, () {
          AppRoutes.navigate(context, AppRoutes.research);
        }),
        _buildMenuButton(context, 'About', Icons.info, () {
          AppRoutes.navigate(context, AppRoutes.about);
        }),
        _buildMenuButton(context, 'Our People', Icons.people, () {
          AppRoutes.navigate(context, AppRoutes.ourPeople);
        }),
        _buildMoreMenu(context),
        _buildThemeMenu(context),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildTabletAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      elevation: 0,
      automaticallyImplyLeading: false,
      title: null,
      actions: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: CustomSearchBar(),
          ),
        ),
        const _LogoHomeButton(height: 34),
        _buildIconButton(context, Icons.menu_book, 'Research', () {
          AppRoutes.navigate(context, AppRoutes.research);
        }),
        _buildIconButton(context, Icons.people, 'Our People', () {
          AppRoutes.navigate(context, AppRoutes.ourPeople);
        }),
        _buildMoreMenu(context, iconOnly: true),
        _buildThemeMenu(context),
        const SizedBox(width: 4),
      ],
    );
  }

  Widget _buildMobileAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      elevation: 0,
      leading: PopupMenuButton<String>(
        icon: const Icon(Icons.menu),
        onSelected: (value) => _handleMobileNav(context, value),
        itemBuilder: (context) => const [
          PopupMenuItem(
            value: 'research',
            child: _NavItem(Icons.menu_book, 'Research'),
          ),
          PopupMenuItem(value: 'about', child: _NavItem(Icons.info, 'About')),
          PopupMenuItem(
            value: 'people',
            child: _NavItem(Icons.people, 'Our People'),
          ),
          PopupMenuItem(
            value: 'partners',
            child: _NavItem(Icons.handshake_outlined, 'Partners'),
          ),
          PopupMenuItem(value: 'events', child: _NavItem(Icons.event, 'Events')),
          PopupMenuItem(
            value: 'announcements',
            child: _NavItem(Icons.campaign, 'Announcements'),
          ),
        ],
      ),
      title: const _LogoHomeButton(height: 30),
      actions: [
        IconButton(
          icon: const Icon(Icons.search),
          onPressed: () => _showSearchDialog(context),
        ),
        _buildThemeMenu(context),
        const SizedBox(width: 4),
      ],
    );
  }

  void _handleMobileNav(BuildContext context, String value) {
    switch (value) {
      case 'about':
        AppRoutes.navigate(context, AppRoutes.about);
      case 'research':
        AppRoutes.navigate(context, AppRoutes.research);
      case 'people':
        AppRoutes.navigate(context, AppRoutes.ourPeople);
      case 'partners':
        AppRoutes.navigate(context, AppRoutes.partners);
      case 'events':
        AppRoutes.navigate(context, AppRoutes.events);
      case 'announcements':
        AppRoutes.navigate(context, AppRoutes.announcements);
    }
  }

  Widget _buildMoreMenu(BuildContext context, {bool iconOnly = false}) {
    return PopupMenuButton<String>(
      tooltip: 'More',
      icon: Icon(Icons.more_horiz, size: iconOnly ? 20 : 18),
      onSelected: (value) {
        switch (value) {
          case 'partners':
            AppRoutes.navigate(context, AppRoutes.partners);
          case 'events':
            AppRoutes.navigate(context, AppRoutes.events);
          case 'announcements':
            AppRoutes.navigate(context, AppRoutes.announcements);
        }
      },
      itemBuilder: (context) => const [
        PopupMenuItem(value: 'partners', child: Text('Partners & Collaborators')),
        PopupMenuItem(value: 'events', child: Text('Events')),
        PopupMenuItem(value: 'announcements', child: Text('Announcements')),
      ],
    );
  }

  Widget _buildThemeMenu(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return PopupMenuButton<ThemeMode>(
          icon: Icon(
            themeProvider.isDarkMode
                ? Icons.light_mode
                : themeProvider.isLightMode
                    ? Icons.dark_mode
                    : Icons.brightness_auto,
          ),
          tooltip: 'Theme',
          onSelected: themeProvider.setThemeMode,
          itemBuilder: (context) => [
            PopupMenuItem(
              value: ThemeMode.light,
              child: Row(
                children: [
                  Icon(
                    Icons.light_mode,
                    size: 20,
                    color: themeProvider.isLightMode
                        ? Theme.of(context).primaryColor
                        : null,
                  ),
                  const SizedBox(width: 8),
                  const Text('Light'),
                ],
              ),
            ),
            PopupMenuItem(
              value: ThemeMode.dark,
              child: Row(
                children: [
                  Icon(
                    Icons.dark_mode,
                    size: 20,
                    color: themeProvider.isDarkMode
                        ? Theme.of(context).primaryColor
                        : null,
                  ),
                  const SizedBox(width: 8),
                  const Text('Dark'),
                ],
              ),
            ),
            PopupMenuItem(
              value: ThemeMode.system,
              child: Row(
                children: [
                  Icon(
                    Icons.brightness_auto,
                    size: 20,
                    color: themeProvider.isSystemMode
                        ? Theme.of(context).primaryColor
                        : null,
                  ),
                  const SizedBox(width: 8),
                  const Text('System'),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  void _showSearchDialog(BuildContext context) {
    final searchController = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Search'),
        content: SizedBox(
          width: 300,
          child: TextField(
            controller: searchController,
            decoration: InputDecoration(
              hintText: 'Search research, events, announcements...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(25),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Theme.of(context).brightness == Brightness.light
                  ? Colors.grey[100]
                  : Colors.grey[800],
            ),
            onSubmitted: (value) {
              Navigator.of(dialogContext).pop();
              if (value.trim().isNotEmpty) {
                Navigator.pushNamed(context, '/search', arguments: value.trim());
              }
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              if (searchController.text.trim().isNotEmpty) {
                Navigator.pushNamed(
                  context,
                  '/search',
                  arguments: searchController.text.trim(),
                );
              }
            },
            child: const Text('Search'),
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  Widget _buildMenuButton(
    BuildContext context,
    String label,
    IconData icon,
    VoidCallback onPressed,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: TextButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18, color: Theme.of(context).textTheme.bodyMedium?.color),
        label: Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
        ),
      ),
    );
  }

  Widget _buildIconButton(
    BuildContext context,
    IconData icon,
    String tooltip,
    VoidCallback onPressed,
  ) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      tooltip: tooltip,
    );
  }
}

class _LogoHomeButton extends StatelessWidget {
  final double height;

  const _LogoHomeButton({required this.height});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Tooltip(
        message: 'Home',
        child: InkWell(
          onTap: () => Navigator.pushNamedAndRemoveUntil(
            context,
            AppRoutes.home,
            (route) => false,
          ),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Image.asset(
              'assets/images/logo.png',
              height: height,
              fit: BoxFit.contain,
              semanticLabel: 'GREAT Research Hub home',
              errorBuilder: (context, error, stackTrace) => Text(
                'GREAT Research Hub',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const _NavItem(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: 8),
        Text(label),
      ],
    );
  }
}
