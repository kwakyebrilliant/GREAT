import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../utils/app_colors.dart';
import '../widgets/app_bar.dart';
import '../widgets/app_drawer.dart';
import '../widgets/footer.dart';
import '../widgets/people_profiles_section.dart';

class OurPeopleScreen extends StatelessWidget {
  const OurPeopleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(),
      drawer: const AppDrawer(),
      backgroundColor: AppColors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth > 900) {
                  return const _DesktopLayout();
                }
                return const _MobileLayout();
              },
            ),
            const Footer(),
          ],
        ),
      ),
    );
  }
}

class _PageHeader extends StatelessWidget {
  const _PageHeader();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Column(
          children: [
            Text(
              'Our leadership team',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
              textAlign: TextAlign.center,
            ).animate().fadeIn(duration: 600.ms),
            const SizedBox(height: 16),
            Text(
              'The Team Behind GREAT Research Hub Innovators and Experts',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.gray900,
                    height: 1.2,
                  ),
              textAlign: TextAlign.center,
            ).animate().fadeIn(duration: 700.ms, delay: 100.ms),
            const SizedBox(height: 20),
            Text(
              'Meet the dedicated professionals driving our mission and delivering evidence-based solutions to advance sustainable and just development.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.gray500,
                    height: 1.6,
                  ),
              textAlign: TextAlign.center,
            ).animate().fadeIn(duration: 700.ms, delay: 200.ms),
          ],
        ),
      ),
    );
  }
}

class _DesktopLayout extends StatelessWidget {
  const _DesktopLayout();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Column(
          children: [
            Container(
              width: double.infinity,
              color: AppColors.white,
              padding: const EdgeInsets.fromLTRB(24, 64, 24, 0),
              child: const _PageHeader(),
            ),
            const SizedBox(height: 300),
            Container(
              width: double.infinity,
              color: AppColors.gray900,
              padding: const EdgeInsets.fromLTRB(24, 120, 24, 80),
            ),
          ],
        ),
        Positioned(
          left: 24,
          right: 24,
          top: 220,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: const PeopleProfilesSection(),
            ),
          ),
        ),
      ],
    );
  }
}

class _MobileLayout extends StatelessWidget {
  const _MobileLayout();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          color: AppColors.white,
          padding: const EdgeInsets.fromLTRB(24, 48, 24, 32),
          child: const _PageHeader(),
        ),
        Container(
          width: double.infinity,
          color: AppColors.gray900,
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 48),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: const PeopleProfilesSection(),
            ),
          ),
        ),
      ],
    );
  }
}
