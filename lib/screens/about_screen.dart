import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';

import '../widgets/app_bar.dart';
import '../widgets/app_drawer.dart';
import '../widgets/footer.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(),
      drawer: const AppDrawer(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // About Us Section
            Container(
              padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 24),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'About Us',
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontWeight: FontWeight.bold,
                          ),
                    )
                        .animate()
                        .fadeIn(duration: 800.ms)
                        .slideY(begin: -0.3, end: 0),
                    const SizedBox(height: 32),
                    Text(
                      'GREAT Research Hub was established in 2015 with a vision to create a collaborative platform for researchers, academics, and students to share knowledge and advance scientific discovery. Over the years, we have grown into a leading research institution with over 500 active researchers and 1,200+ published papers.',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withOpacity(0.7),
                            fontWeight: FontWeight.w300,
                            height: 1.6,
                          ),
                      textAlign: TextAlign.justify,
                    )
                        .animate()
                        .fadeIn(duration: 800.ms, delay: 200.ms)
                        .slideY(begin: -0.2, end: 0),
                    const SizedBox(height: 24),
                    Text(
                      'Our team consists of dedicated professionals from diverse backgrounds including data science, biotechnology, environmental studies, and social sciences. We have partnerships with over 50 universities worldwide and have received funding from major research organizations including the National Science Foundation and the European Research Council.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withOpacity(0.7),
                            fontWeight: FontWeight.w300,
                            height: 1.6,
                          ),
                      textAlign: TextAlign.justify,
                    )
                        .animate()
                        .fadeIn(duration: 800.ms, delay: 400.ms)
                        .slideY(begin: -0.2, end: 0),
                    const SizedBox(height: 24),
                    Text(
                      'In 2023, we launched our digital platform to make research more accessible and foster global collaboration. Today, our platform hosts thousands of research publications, facilitates international conferences, and provides resources for researchers at all levels.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withOpacity(0.7),
                            fontWeight: FontWeight.w300,
                            height: 1.6,
                          ),
                      textAlign: TextAlign.justify,
                    )
                        .animate()
                        .fadeIn(duration: 800.ms, delay: 600.ms)
                        .slideY(begin: -0.2, end: 0),
                  ],
                ),
              ),
            ),

            // Mission Section
            Container(
              padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 24),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Column(
                  children: [
                    Text(
                      'Our Mission',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                      textAlign: TextAlign.center,
                    )
                        .animate()
                        .fadeIn(duration: 800.ms)
                        .slideY(begin: 0.3, end: 0),
                    const SizedBox(height: 32),
                    Text(
                      'To advance knowledge and understanding through innovative research, collaboration, and knowledge sharing. We are committed to solving global challenges and making a positive impact on society through evidence-based research and interdisciplinary collaboration.',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withOpacity(0.7),
                            height: 1.6,
                          ),
                      textAlign: TextAlign.center,
                    )
                        .animate()
                        .fadeIn(duration: 800.ms, delay: 200.ms)
                        .slideY(begin: 0.2, end: 0),
                  ],
                ),
              ),
            ),

            // Vision Section
            Container(
              padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 24),
              color: Theme.of(context).colorScheme.surface,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Column(
                  children: [
                    Text(
                      'Our Vision',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                      textAlign: TextAlign.center,
                    )
                        .animate()
                        .fadeIn(duration: 800.ms)
                        .slideY(begin: 0.3, end: 0),
                    const SizedBox(height: 32),
                    Text(
                      'To be a leading global research institution that drives innovation, fosters collaboration, and creates solutions for the world\'s most pressing challenges. We envision a future where research knowledge is accessible, collaborative, and transformative.',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withOpacity(0.7),
                            height: 1.6,
                          ),
                      textAlign: TextAlign.center,
                    )
                        .animate()
                        .fadeIn(duration: 800.ms, delay: 200.ms)
                        .slideY(begin: 0.2, end: 0),
                  ],
                ),
              ),
            ),

            // Values Section
            Container(
              padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 24),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Column(
                  children: [
                    Text(
                      'Our Values',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                      textAlign: TextAlign.center,
                    )
                        .animate()
                        .fadeIn(duration: 800.ms)
                        .slideY(begin: 0.3, end: 0),
                    const SizedBox(height: 48),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth > 800) {
                          return const _ValuesGrid();
                        } else {
                          return const _ValuesList();
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),

            // Our Profile Section
            Container(
              padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 24),
              color: Theme.of(context).colorScheme.surface,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Column(
                  children: [
                    Text(
                      'Our Profile',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                      textAlign: TextAlign.center,
                    )
                        .animate()
                        .fadeIn(duration: 800.ms)
                        .slideY(begin: 0.3, end: 0),
                    const SizedBox(height: 48),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth > 800) {
                          return const _ProfileGrid();
                        } else {
                          return const _ProfileList();
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            // Footer
            const Footer(),
          ],
        ),
      ),
    );
  }
}

class _ValuesGrid extends StatelessWidget {
  const _ValuesGrid();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ValueCard(
            icon: Icons.science,
            title: 'Excellence',
            description:
                'We strive for the highest standards in research quality and methodology.',
            delay: 300,
          ),
        ),
        const SizedBox(width: 24),
        Expanded(
          child: _ValueCard(
            icon: Icons.people,
            title: 'Collaboration',
            description:
                'We believe in the power of interdisciplinary collaboration and knowledge sharing.',
            delay: 400,
          ),
        ),
        const SizedBox(width: 24),
        Expanded(
          child: _ValueCard(
            icon: Icons.lightbulb,
            title: 'Innovation',
            description:
                'We embrace creativity and innovative approaches to solve complex problems.',
            delay: 500,
          ),
        ),
      ],
    );
  }
}

class _ValuesList extends StatelessWidget {
  const _ValuesList();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _ValueCard(
          icon: Icons.science,
          title: 'Excellence',
          description:
              'We strive for the highest standards in research quality and methodology.',
          delay: 300,
        ),
        const SizedBox(height: 24),
        _ValueCard(
          icon: Icons.people,
          title: 'Collaboration',
          description:
              'We believe in the power of interdisciplinary collaboration and knowledge sharing.',
          delay: 400,
        ),
        const SizedBox(height: 24),
        _ValueCard(
          icon: Icons.lightbulb,
          title: 'Innovation',
          description:
              'We embrace creativity and innovative approaches to solve complex problems.',
          delay: 500,
        ),
      ],
    );
  }
}

class _ValueCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final int delay;

  const _ValueCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Theme.of(context).colorScheme.outline),
      ),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 32,
                color: Theme.of(context).colorScheme.primary,
              ),
            )
                .animate()
                .scale(duration: 600.ms, delay: delay.ms)
                .then()
                .shimmer(duration: 1000.ms),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
              textAlign: TextAlign.center,
            )
                .animate()
                .fadeIn(duration: 600.ms, delay: (delay + 200).ms)
                .slideY(begin: 0.3, end: 0),
            const SizedBox(height: 8),
            Text(
              description,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.7),
                    height: 1.5,
                  ),
              textAlign: TextAlign.center,
            )
                .animate()
                .fadeIn(duration: 600.ms, delay: (delay + 300).ms)
                .slideY(begin: 0.2, end: 0),
          ],
        ),
      ),
    );
  }
}

// Profile Data Model
class _ProfileData {
  final String name;
  final String title;
  final String imageUrl;
  final String bio;
  final String? email;
  final String? tel;
  final String? orcid;
  final String? scholar;

  const _ProfileData({
    required this.name,
    required this.title,
    required this.imageUrl,
    required this.bio,
    this.email,
    this.tel,
    this.orcid,
    this.scholar,
  });
}

// Dummy Profile Data
final List<_ProfileData> _profiles = const [
  _ProfileData(
    name: 'Dr. Ebenezer Gyampoh Amoah',
    title: 'President',
    imageUrl: 'assets/images/profile/ebenezer',
    bio:
        'Dr. Ebenezer Gyampoh Amoah is the president at the GREAT Research Hub. He is a Geographer whose work examines how environmental and sustainability challenges are assembled, contested, and governed through relations between people, institutions, technologies, and materials, with a strong empirical focus on e-waste. He holds a PhD in Geography from Northumbria University, Newcastle upon Tyne, United Kingdom. He also holds an MSc in Environmental Partnership Management (now renamed MSc Sustainability Transitions) from the University of Aberdeen, Scotland, United Kingdom, and a BA in Geography from Kwame Nkrumah University of Science and Technology (KNUST), Kumasi, Ghana. His research interests centre on waste management, sustainability transitions, climate change and urban planning. He has experience producing and communicating research across environmental governance and sustainability themes.',
    email: 'edibuamoah2@gmail.com',
    orcid: 'https://orcid.org/0000-0003-0589-7884',
    scholar:
        'https://scholar.google.com/citations?user=PcrxM_cAAAAJ&hl=en&oi=ao',
  ),
  _ProfileData(
    name: 'Kwame Anokye',
    title: 'Vice President',
    imageUrl: 'assets/images/profile/kwame.jpeg',
    bio:
        'Kwame Anokye is the current Vice President of GREAT Research Hub. He is pursuing PhD in Forage Science at Gansu Agricultural University, China. His research focuses on sustainable waste management, agroecology, restoration ecology and the conservation of natural resources through Indigenous Traditional Knowledge. He holds an MPhil in Environmental Science and integrates environmental sustainability, biodiversity conservation, and food security, with a strong emphasis on African agricultural and environmental systems. His doctoral work investigates the potential of Ridge Furrow Rainwater Harvesting technology to mitigate/control soil dessication and cracking in semi-arid environment.',
    email: 'anokyekwame73@gmail.com',
    tel: '+233 545566564',
    orcid: 'https://orcid.org/0000-0002-1242-229X',
    scholar: 'https://scholar.google.com/citations?user=OW6dO5oAAAAJ&hl=en',
  ),
  _ProfileData(
    name: 'Stephen Sodoke',
    title: 'Director of Research and Stakeholder Affairs',
    imageUrl: 'assets/images/profile/stephen.jpeg',
    bio:
        'Stephen Sodoke is Director of Research and Stakeholder Affairs at the GREAT Research Hub and a PhD candidate in the School of Arts and Social Sciences at the University of Sydney. His doctoral research examines energy poverty, just energy transition, and informal energy economies in urban sub-Saharan Africa, with an empirical focus on Ghana. At the GREAT Research Hub he leads work that links research, policy, and community engagement on energy access, environmental management, and livelihoods.\n\n'
        'He holds a Master\'s degree in Population and Development from the National Research University Higher School of Economics, Moscow, and an MPhil in Geographic Information Systems from Kwame Nkrumah University of Science and Technology, Kumasi. His methodological work draws on Q methodology, GIS and remote sensing, Google Earth Engine, and qualitative analysis. His research has appeared in Energy Research and Social Science, Energy Policy and Environmental and Sustainability Indicators. He is a student member of the Australian Institute of Energy and the Energy Institute, London.\n\n'
        'His wider interests cover climate change, waste management, urban sustainability, and environmental governance in Ghana and the Global South.',
    email: 'ssod0541@uni.sydney.edu.au',
    tel: '+614068654114',
    orcid: 'https://orcid.org/0000-0002-1249-7232',
  ),
];

class _ProfileGrid extends StatelessWidget {
  const _ProfileGrid();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_profiles.length, (index) {
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: index < _profiles.length - 1 ? 16 : 0,
            ),
            child: _ProfileCard(profile: _profiles[index]),
          ),
        );
      }),
    );
  }
}

class _ProfileList extends StatelessWidget {
  const _ProfileList();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: _profiles.map((profile) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: _ProfileCard(profile: profile),
        );
      }).toList(),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final _ProfileData profile;

  const _ProfileCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: () => _showProfileDialog(context, profile),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Rounded Image with Border
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Theme.of(context).colorScheme.primary,
                    width: 3,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(60),
                  child: Image.asset(
                    profile.imageUrl,
                    width: 120,
                    height: 120,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      // Log error for debugging
                      print('Image load error for: ${profile.imageUrl}');
                      print('Error: $error');
                      return Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceVariant,
                          borderRadius: BorderRadius.circular(60),
                        ),
                        child: Icon(
                          Icons.person,
                          size: 60,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Name
              Text(
                profile.name,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              // Title
              Text(
                profile.title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.7),
                    ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 16),
              // Bio preview
              Text(
                profile.bio,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.6),
                      height: 1.5,
                    ),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 16),
              // View Details button
              OutlinedButton.icon(
                onPressed: () => _showProfileDialog(context, profile),
                icon: const Icon(Icons.info_outline, size: 18),
                label: const Text('View Details'),
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.3, end: 0);
  }

  void _showProfileDialog(BuildContext context, _ProfileData profile) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Profile Image with Border
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline,
                    width: 2,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(60),
                  child: Image.asset(
                    profile.imageUrl,
                    width: 120,
                    height: 120,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      // Log error for debugging
                      print('Image load error for: ${profile.imageUrl}');
                      print('Error: $error');
                      return Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceVariant,
                          borderRadius: BorderRadius.circular(60),
                        ),
                        child: Icon(
                          Icons.person,
                          size: 60,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Name
              Text(
                profile.name,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              // Title
              Text(
                profile.title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.7),
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              // Bio
              Text(
                profile.bio,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.8),
                      height: 1.6,
                    ),
                textAlign: TextAlign.justify,
              ),
              // Contact Information
              if (profile.email != null ||
                  profile.tel != null ||
                  profile.orcid != null ||
                  profile.scholar != null) ...[
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 16),
                Text(
                  'Contact',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                ),
                const SizedBox(height: 12),
                if (profile.email != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      onTap: () async {
                        final uri = Uri.parse('mailto:${profile.email!}');
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(uri);
                        }
                      },
                      child: Row(
                        children: [
                          Icon(
                            Icons.email_outlined,
                            size: 20,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              profile.email!,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (profile.tel != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      onTap: () async {
                        // Clean phone number: remove spaces and dashes, keep +
                        final cleanPhone = profile.tel!.replaceAll(' ', '').replaceAll('-', '');
                        final uri = Uri.parse('tel:$cleanPhone');
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(uri);
                        }
                      },
                      child: Row(
                        children: [
                          Icon(
                            Icons.phone_outlined,
                            size: 20,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              profile.tel!,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (profile.orcid != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      onTap: () async {
                        final uri = Uri.parse(profile.orcid!);
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(uri, mode: LaunchMode.externalApplication);
                        }
                      },
                      child: Row(
                        children: [
                          Icon(
                            Icons.link_outlined,
                            size: 20,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              profile.orcid!,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (profile.scholar != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      onTap: () async {
                        final uri = Uri.parse(profile.scholar!);
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(uri, mode: LaunchMode.externalApplication);
                        }
                      },
                      child: Row(
                        children: [
                          Icon(
                            Icons.school_outlined,
                            size: 20,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              profile.scholar!,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
