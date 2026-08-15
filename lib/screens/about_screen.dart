import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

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
                      'GREAT Research Hub is an interdisciplinary research institute committed to turning knowledge into practical solutions for sustainable and just development. We conduct research that responds to environmental and social challenges.',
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
                      'We collaborate with communities, policymakers, practitioners, and other stakeholders to translate evidence and knowledge into practical action, informed decisions, and meaningful change. We aim to bridge the gap between research and practice by supporting the uptake, application, and scaling of solutions that can create lasting impact.',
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
                        .fadeIn(duration: 800.ms, delay: 400.ms)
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
                      'The GREAT Research Hub is committed to generating interdisciplinary research and evidence-based solutions that promote sustainable and just development.',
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
                      'To be a leading research institute that advances innovative solutions for environmental sustainability and climate resilience, fostering a just world where inclusive development and wellbeing are achieved through indigenous knowledge and scientific advancement.',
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

