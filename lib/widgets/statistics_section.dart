import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class StatisticsSection extends StatelessWidget {
  const StatisticsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: Column(
          children: [
            Text(
              'Our Impact in Numbers',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
              textAlign: TextAlign.center,
            ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.3, end: 0),

            const SizedBox(height: 16),

            Text(
              'Driving change through research excellence',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.7),
                  ),
              textAlign: TextAlign.center,
            )
                .animate()
                .fadeIn(duration: 800.ms, delay: 200.ms)
                .slideY(begin: 0.2, end: 0),

            const SizedBox(height: 64),

            // Statistics Grid
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth > 800) {
                  return const _StatisticsGrid();
                } else {
                  return const _StatisticsList();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StatisticsGrid extends StatelessWidget {
  const _StatisticsGrid();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatisticCard(
            number: '150+',
            label: 'Research Projects',
            icon: Icons.science,
            delay: 300,
          ),
        ),
        const SizedBox(width: 24),
        Expanded(
          child: _StatisticCard(
            number: '500+',
            label: 'Publications',
            icon: Icons.article,
            delay: 400,
          ),
        ),
        const SizedBox(width: 24),
        Expanded(
          child: _StatisticCard(
            number: '50+',
            label: 'Team Members',
            icon: Icons.people,
            delay: 500,
          ),
        ),
        const SizedBox(width: 24),
        Expanded(
          child: _StatisticCard(
            number: '25+',
            label: 'Countries',
            icon: Icons.public,
            delay: 600,
          ),
        ),
      ],
    );
  }
}

class _StatisticsList extends StatelessWidget {
  const _StatisticsList();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatisticCard(
                number: '150+',
                label: 'Research Projects',
                icon: Icons.science,
                delay: 300,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _StatisticCard(
                number: '500+',
                label: 'Publications',
                icon: Icons.article,
                delay: 400,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _StatisticCard(
                number: '50+',
                label: 'Team Members',
                icon: Icons.people,
                delay: 500,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _StatisticCard(
                number: '25+',
                label: 'Countries',
                icon: Icons.public,
                delay: 600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatisticCard extends StatelessWidget {
  final String number;
  final String label;
  final IconData icon;
  final int delay;

  const _StatisticCard({
    required this.number,
    required this.label,
    required this.icon,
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
              child: Icon(icon,
                  size: 32, color: Theme.of(context).colorScheme.primary),
            )
                .animate()
                .scale(duration: 600.ms, delay: delay.ms)
                .then()
                .shimmer(duration: 1000.ms),
            const SizedBox(height: 16),
            Text(
              number,
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
            )
                .animate()
                .fadeIn(duration: 600.ms, delay: (delay + 200).ms)
                .slideY(begin: 0.3, end: 0),
            const SizedBox(height: 8),
            Text(
              label,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.7),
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
