import 'package:flutter/material.dart';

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

List<String> get researchAreaTitles =>
    researchAreas.map((area) => area.title).toList();

ResearchArea? researchAreaByTitle(String title) {
  for (final area in researchAreas) {
    if (area.title == title) return area;
  }
  return null;
}
