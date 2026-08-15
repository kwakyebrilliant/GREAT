import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/person_profile.dart';
import '../utils/app_colors.dart';

class PeopleProfilesSection extends StatelessWidget {
  const PeopleProfilesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 900) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(leadershipProfiles.length, (index) {
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: index == 0 ? 0 : 12,
                    right: index == leadershipProfiles.length - 1 ? 0 : 12,
                  ),
                  child: PeopleProfileCard(
                    profile: leadershipProfiles[index],
                    index: index,
                  ),
                ),
              );
            }),
          );
        }

        return Column(
          children: List.generate(leadershipProfiles.length, (index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: PeopleProfileCard(
                profile: leadershipProfiles[index],
                index: index,
              ),
            );
          }),
        );
      },
    );
  }
}

class PeopleProfileCard extends StatelessWidget {
  final PersonProfile profile;
  final int index;

  const PeopleProfileCard({
    super.key,
    required this.profile,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white.withOpacity(0.35),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.18),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          height: 420,
          child: Stack(
            fit: StackFit.expand,
            children: [
              _ProfileImage(imageUrl: profile.imageUrl),
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(20, 20, 16, 16),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.45),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.15),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    profile.name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  SizedBox(
                                    width: double.infinity,
                                    child: Text(
                                      profile.title,
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.85),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      softWrap: false,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            _GlassIconButton(
                              icon: Icons.north_east,
                              onTap: () =>
                                  showPeopleProfileDialog(context, profile),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          profile.summary,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.75),
                            fontSize: 13,
                            height: 1.5,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 16),
                        _ProfileSocialRow(profile: profile),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
    )
        .animate()
        .fadeIn(duration: 600.ms, delay: (index * 120).ms)
        .slideY(begin: 0.15, end: 0);
  }
}

class _ProfileImage extends StatelessWidget {
  final String imageUrl;

  const _ProfileImage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.primary.withOpacity(0.8),
                AppColors.primaryDark,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: const Center(
            child: Icon(Icons.person, size: 80, color: Colors.white54),
          ),
        );
      },
    );
  }
}

class _GlassIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _GlassIconButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withOpacity(0.12),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: Colors.white, size: 18),
        ),
      ),
    );
  }
}

class _ProfileSocialRow extends StatelessWidget {
  final PersonProfile profile;

  const _ProfileSocialRow({required this.profile});

  @override
  Widget build(BuildContext context) {
    final links = <_SocialLink>[];
    if (profile.email != null) {
      links.add(_SocialLink(
        icon: Icons.email_outlined,
        onTap: () => launchUrl(Uri.parse('mailto:${profile.email}')),
      ));
    }
    if (profile.orcid != null) {
      links.add(_SocialLink(
        icon: Icons.link,
        onTap: () => launchUrl(
          Uri.parse(profile.orcid!),
          mode: LaunchMode.externalApplication,
        ),
      ));
    }
    if (profile.scholar != null) {
      links.add(_SocialLink(
        icon: Icons.school_outlined,
        onTap: () => launchUrl(
          Uri.parse(profile.scholar!),
          mode: LaunchMode.externalApplication,
        ),
      ));
    }

    if (links.isEmpty) return const SizedBox.shrink();

    return Row(
      children: links
          .map(
            (link) => Padding(
              padding: const EdgeInsets.only(right: 10),
              child: _SocialButton(link: link),
            ),
          )
          .toList(),
    );
  }
}

class _SocialLink {
  final IconData icon;
  final VoidCallback onTap;

  const _SocialLink({required this.icon, required this.onTap});
}

class _SocialButton extends StatelessWidget {
  final _SocialLink link;

  const _SocialButton({required this.link});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withOpacity(0.12),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: link.onTap,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(link.icon, color: Colors.white, size: 16),
        ),
      ),
    );
  }
}

Future<void> showPeopleProfileDialog(
  BuildContext context,
  PersonProfile profile,
) {
  return showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 640),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.name,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      profile.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      profile.bio,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            height: 1.6,
                          ),
                    ),
                    if (profile.email != null ||
                        profile.tel != null ||
                        profile.orcid != null ||
                        profile.scholar != null) ...[
                      const SizedBox(height: 24),
                      Text(
                        'Contact',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 12),
                      if (profile.email != null)
                        _ContactLink(
                          icon: Icons.email_outlined,
                          label: profile.email!,
                          onTap: () =>
                              launchUrl(Uri.parse('mailto:${profile.email}')),
                        ),
                      if (profile.tel != null)
                        _ContactLink(
                          icon: Icons.phone_outlined,
                          label: profile.tel!,
                          onTap: () {
                            final cleanPhone = profile.tel!
                                .replaceAll(' ', '')
                                .replaceAll('-', '');
                            launchUrl(Uri.parse('tel:$cleanPhone'));
                          },
                        ),
                      if (profile.orcid != null)
                        _ContactLink(
                          icon: Icons.link_outlined,
                          label: 'ORCID Profile',
                          onTap: () => launchUrl(
                            Uri.parse(profile.orcid!),
                            mode: LaunchMode.externalApplication,
                          ),
                        ),
                      if (profile.scholar != null)
                        _ContactLink(
                          icon: Icons.school_outlined,
                          label: 'Google Scholar',
                          onTap: () => launchUrl(
                            Uri.parse(profile.scholar!),
                            mode: LaunchMode.externalApplication,
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Close'),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ContactLink extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ContactLink({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.primary,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
