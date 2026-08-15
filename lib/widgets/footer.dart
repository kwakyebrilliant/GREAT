import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../utils/app_constants.dart';
import '../utils/app_routes.dart';
import 'footer_newsletter_form.dart';
import 'footer_work_with_us_form.dart';

class Footer extends StatelessWidget {
  const Footer({super.key});

  static const _quickLinks = [
    _FooterQuickLink('Home', AppRoutes.home),
    _FooterQuickLink('About', AppRoutes.about),
    _FooterQuickLink('Research', AppRoutes.research),
    _FooterQuickLink('Our People', AppRoutes.ourPeople),
    _FooterQuickLink('Partners', AppRoutes.partners),
    _FooterQuickLink('Events', AppRoutes.events),
    _FooterQuickLink('Announcements', AppRoutes.announcements),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
            width: 1,
          ),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 800) {
            // Mobile layout - stacked vertically
            return Column(
              children: [
                _buildMobileFooter(context),
                const SizedBox(height: 24.0),
                _buildBottomSection(context),
              ],
            );
          } else {
            // Desktop layout - horizontal
            return Column(
              children: [
                _buildDesktopFooter(context),
                const SizedBox(height: 24.0),
                _buildBottomSection(context),
              ],
            );
          }
        },
      ),
    );
  }

  Widget _buildDesktopFooter(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Company Info
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'GREAT Research Hub',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
              const SizedBox(height: 16.0),
              Text(
                'Advancing research excellence through collaboration, innovation, and knowledge sharing.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.8),
                    ),
              ),
              const SizedBox(height: 24.0),
              _buildSocialLinks(context),
            ],
          ),
        ),

        const SizedBox(width: 48.0),

        // Quick Links
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Quick Links',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
              ),
              const SizedBox(height: 16.0),
              ..._buildQuickLinks(context),
            ],
          ),
        ),

        const SizedBox(width: 48.0),

        // Newsletter Subscription
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Newsletter',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
              ),
              const SizedBox(height: 16.0),
              Text(
                'Stay updated with our latest research and events.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.8),
                    ),
              ),
              const SizedBox(height: 16.0),
              const FooterNewsletterForm(),
              const SizedBox(height: 32.0),
              Text(
                'Work With Us',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
              ),
              const SizedBox(height: 8.0),
              Text(
                'Interested in collaborating? Send us a message.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.8),
                    ),
              ),
              const SizedBox(height: 16.0),
              const FooterWorkWithUsForm(),
            ],
          ),
        ),

        const SizedBox(width: 48.0),

        // Contact Info
        Expanded(
          flex: 2,
          child: _buildContactSection(context),
        ),
      ],
    );
  }

  Widget _buildMobileFooter(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Company Info
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'GREAT Research Hub',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
            const SizedBox(height: 16.0),
            Text(
              'Advancing research excellence through collaboration, innovation, and knowledge sharing.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.color
                        ?.withOpacity(0.8),
                  ),
            ),
            const SizedBox(height: 24.0),
            _buildSocialLinks(context),
          ],
        ),

        const SizedBox(height: 32.0),

        // Quick Links
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Links',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16.0),
            ..._buildQuickLinks(context),
          ],
        ),

        const SizedBox(height: 32.0),

        // Newsletter Subscription
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Newsletter',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16.0),
            Text(
              'Stay updated with our latest research and events.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.color
                        ?.withOpacity(0.8),
                  ),
            ),
            const SizedBox(height: 16.0),
            const FooterNewsletterForm(),
            const SizedBox(height: 32.0),
            Text(
              'Work With Us',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8.0),
            Text(
              'Interested in collaborating? Send us a message.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.color
                        ?.withOpacity(0.8),
                  ),
            ),
            const SizedBox(height: 16.0),
            const FooterWorkWithUsForm(),
          ],
        ),

        const SizedBox(height: 32.0),

        // Contact Info
        _buildContactSection(context),
      ],
    );
  }

  List<Widget> _buildQuickLinks(BuildContext context) {
    return _quickLinks
        .map(
          (link) => _buildLink(
            context,
            link.label,
            () => _navigateQuickLink(context, link.route),
          ),
        )
        .toList();
  }

  void _navigateQuickLink(BuildContext context, String route) {
    if (route == AppRoutes.home) {
      Navigator.pushNamedAndRemoveUntil(context, route, (r) => false);
    } else {
      AppRoutes.navigate(context, route);
    }
  }

  Widget _buildSocialLinks(BuildContext context) {
    return Row(
      children: [
        _buildSocialButton(
            context, Icons.alternate_email, 'Twitter', 'https://twitter.com'),
        const SizedBox(width: 12.0),
        _buildSocialButton(
            context, Icons.work, 'LinkedIn', 'https://linkedin.com'),
        const SizedBox(width: 12.0),
        _buildSocialButton(
            context, Icons.play_circle, 'YouTube', 'https://youtube.com'),
      ],
    );
  }

  Widget _buildSocialButton(
      BuildContext context, IconData icon, String tooltip, String url) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: () => _launchUrl(url),
        borderRadius: BorderRadius.circular(8.0),
        child: Container(
          padding: const EdgeInsets.all(8.0),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8.0),
          ),
          child: Icon(
            icon,
            size: 20,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    );
  }

  Widget _buildLink(BuildContext context, String text, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4.0),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
        ),
      ),
    );
  }

  Widget _buildContactSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Contact',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
        ),
        const SizedBox(height: 16.0),
        Text(
          'Address',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
        ),
        const SizedBox(height: 8.0),
        _buildContactInfo(
          context,
          Icons.location_on,
          'CX-077-2667, Kasoa.\nCentral Region, Ghana.',
        ),
        const SizedBox(height: 12.0),
        Text(
          'Email Address',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
        ),
        const SizedBox(height: 8.0),
        InkWell(
          onTap: () => _launchUrl('mailto:${AppConstants.contactEmail}'),
          borderRadius: BorderRadius.circular(4.0),
          child: _buildContactInfo(
            context,
            Icons.email,
            AppConstants.contactEmail,
          ),
        ),
      ],
    );
  }

  Widget _buildContactInfo(BuildContext context, IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 8.0),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.color
                        ?.withOpacity(0.8),
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomSection(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 600) {
          // Mobile layout - stacked
          return Column(
            children: [
              Text(
                '© 2024 GREAT Research Hub. All rights reserved.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.6),
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildPolicyLink(context, 'Privacy Policy'),
                  const SizedBox(width: 16.0),
                  _buildPolicyLink(context, 'Terms of Service'),
                ],
              ),
            ],
          );
        } else {
          // Desktop layout - horizontal
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '© 2024 GREAT Research Hub. All rights reserved.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.6),
                    ),
              ),
              Row(
                children: [
                  _buildPolicyLink(context, 'Privacy Policy'),
                  const SizedBox(width: 16.0),
                  _buildPolicyLink(context, 'Terms of Service'),
                ],
              ),
            ],
          );
        }
      },
    );
  }

  Widget _buildPolicyLink(BuildContext context, String text) {
    return InkWell(
      onTap: () {},
      borderRadius: BorderRadius.circular(4.0),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
        child: Text(
          text,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
              ),
        ),
      ),
    );
  }

  Future<void> _launchUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}

class _FooterQuickLink {
  final String label;
  final String route;

  const _FooterQuickLink(this.label, this.route);
}
