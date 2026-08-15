import 'package:flutter/material.dart';

class AppRoutes {
  AppRoutes._();

  static const home = '/home';
  static const about = '/about';
  static const ourPeople = '/our-people';
  static const research = '/research';
  static const partners = '/partners';
  static const contact = '/contact';
  static const events = '/events';
  static const announcements = '/announcements';

  // Legacy routes — redirect to /research
  static const researchKnowledge = '/research-knowledge';
  static const researchAreas = '/research-areas';
  static const publications = '/research-knowledge/publications';
  static const policyBriefs = '/research-knowledge/policy-briefs';
  static const researchProjects = '/research-knowledge/research-projects';
  static const reports = '/research-knowledge/reports';

  static const publicRoutes = [
    home,
    about,
    ourPeople,
    research,
    researchKnowledge,
    researchAreas,
    publications,
    policyBriefs,
    researchProjects,
    reports,
    partners,
    contact,
    events,
    announcements,
  ];

  static void navigate(BuildContext context, String route) {
    Navigator.pushNamed(context, route);
  }
}
