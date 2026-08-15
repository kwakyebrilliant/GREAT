import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../utils/app_colors.dart';
import '../widgets/app_bar.dart';
import '../widgets/app_drawer.dart';
import '../widgets/footer.dart';

class ResearchArea {
  final String title;
  final String description;
  final IconData icon;

  const ResearchArea({
    required this.title,
    required this.description,
    required this.icon,
  });
}

const List<ResearchArea> researchAreas = [
  ResearchArea(
    title: 'Climate Smart Technology',
    description:
        'Developing and evaluating technologies and practices that strengthen climate resilience, adaptation, and low-carbon development.',
    icon: Icons.eco_outlined,
  ),
  ResearchArea(
    title: 'Waste and Circular Economy',
    description:
        'Examining waste governance, recycling systems, and circular economy transitions with a focus on environmental justice.',
    icon: Icons.recycling_outlined,
  ),
  ResearchArea(
    title: 'Energy Transition',
    description:
        'Researching just energy transitions, energy access, and informal energy economies in urban and rural contexts.',
    icon: Icons.bolt_outlined,
  ),
  ResearchArea(
    title: 'Sustainable Development',
    description:
        'Advancing interdisciplinary evidence on sustainable livelihoods, urban planning, and inclusive development pathways.',
    icon: Icons.public_outlined,
  ),
];

class ResearchAreasScreen extends StatelessWidget {
  const ResearchAreasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(),
      drawer: const AppDrawer(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 24),
              decoration: const BoxDecoration(gradient: AppColors.heroGradient),
              child: Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: Column(
                    children: [
                      Text(
                        'Research Areas',
                        style: Theme.of(context).textTheme.displayMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                        textAlign: TextAlign.center,
                      ).animate().fadeIn(duration: 800.ms),
                      const SizedBox(height: 16),
                      Text(
                        'Major thematic areas where GREAT Research Hub generates evidence and solutions.',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: Colors.white.withOpacity(0.9),
                            ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 24),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final crossAxisCount = constraints.maxWidth > 900 ? 2 : 1;
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        mainAxisSpacing: 24,
                        crossAxisSpacing: 24,
                        childAspectRatio: crossAxisCount == 2 ? 1.4 : 1.2,
                      ),
                      itemCount: researchAreas.length,
                      itemBuilder: (context, index) {
                        final area = researchAreas[index];
                        return Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  area.icon,
                                  size: 36,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  area.title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 12),
                                Expanded(
                                  child: Text(
                                    area.description,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(height: 1.6),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ).animate().fadeIn(duration: 600.ms, delay: (index * 100).ms);
                      },
                    );
                  },
                ),
              ),
            ),
            const Footer(),
          ],
        ),
      ),
    );
  }
}
