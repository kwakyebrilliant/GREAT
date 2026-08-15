enum ResearchContentType {
  publication,
  policyBrief,
  researchProject,
  report;

  static ResearchContentType fromFirestore(String? value) {
    switch (value) {
      case 'policyBrief':
        return ResearchContentType.policyBrief;
      case 'researchProject':
        return ResearchContentType.researchProject;
      case 'report':
        return ResearchContentType.report;
      case 'publication':
      default:
        return ResearchContentType.publication;
    }
  }
}

extension ResearchContentTypeX on ResearchContentType {
  String get label {
    switch (this) {
      case ResearchContentType.publication:
        return 'Publications';
      case ResearchContentType.policyBrief:
        return 'Policy Briefs';
      case ResearchContentType.researchProject:
        return 'Research Projects';
      case ResearchContentType.report:
        return 'Reports';
    }
  }

  String get description {
    switch (this) {
      case ResearchContentType.publication:
        return 'Peer-reviewed articles and academic papers from GREAT Research Hub.';
      case ResearchContentType.policyBrief:
        return 'Concise evidence-based briefs for policymakers and practitioners.';
      case ResearchContentType.researchProject:
        return 'Ongoing and completed research initiatives across our focus areas.';
      case ResearchContentType.report:
        return 'Technical reports, working papers, and institutional publications.';
    }
  }

  String get route {
    switch (this) {
      case ResearchContentType.publication:
        return '/research-knowledge/publications';
      case ResearchContentType.policyBrief:
        return '/research-knowledge/policy-briefs';
      case ResearchContentType.researchProject:
        return '/research-knowledge/research-projects';
      case ResearchContentType.report:
        return '/research-knowledge/reports';
    }
  }

  String get firestoreValue {
    switch (this) {
      case ResearchContentType.publication:
        return 'publication';
      case ResearchContentType.policyBrief:
        return 'policyBrief';
      case ResearchContentType.researchProject:
        return 'researchProject';
      case ResearchContentType.report:
        return 'report';
    }
  }
}
