import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_routes.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: AppColors.primaryGradient,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Icon(Icons.science, color: AppColors.white, size: 40),
                const SizedBox(height: 8),
                Text(
                  'GREAT Research Hub',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  'Advancing Knowledge Together',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.white.withOpacity(0.9),
                      ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _item(context, Icons.home, 'Home', AppRoutes.home),
                _item(context, Icons.info, 'About', AppRoutes.about),
                _item(context, Icons.menu_book, 'Research', AppRoutes.research),
                _item(context, Icons.people, 'Our People', AppRoutes.ourPeople),
                _item(context, Icons.handshake_outlined, 'Partners',
                    AppRoutes.partners),
                _item(context, Icons.mail_outline, 'Contact / Work With Us',
                    AppRoutes.contact),
                _item(context, Icons.event, 'Events', AppRoutes.events),
                _item(context, Icons.campaign, 'Announcements',
                    AppRoutes.announcements),
              ],
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Theme', style: Theme.of(context).textTheme.bodyMedium),
                Consumer<ThemeProvider>(
                  builder: (context, themeProvider, child) {
                    return Switch(
                      value: themeProvider.isDarkMode,
                      onChanged: (value) => themeProvider.toggleTheme(),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _item(
    BuildContext context,
    IconData icon,
    String title,
    String route,
  ) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      onTap: () {
        Navigator.pop(context);
        if (route == AppRoutes.home) {
          Navigator.pushNamedAndRemoveUntil(context, route, (r) => false);
        } else {
          AppRoutes.navigate(context, route);
        }
      },
      hoverColor: AppColors.primary.withOpacity(0.1),
    );
  }
}
