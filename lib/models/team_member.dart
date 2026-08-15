class TeamMember {
  final String id;
  final String name;
  final String title;
  final String bio;
  final String email;
  final String phone;
  final String profileImageUrl;
  final String department;
  final List<String> specializations;
  final List<String> socialLinks;
  final String education;
  final List<String> publications;
  final bool isActive;

  TeamMember({
    required this.id,
    required this.name,
    required this.title,
    required this.bio,
    required this.email,
    required this.phone,
    required this.profileImageUrl,
    required this.department,
    this.specializations = const [],
    this.socialLinks = const [],
    this.education = '',
    this.publications = const [],
    this.isActive = true,
  });

  factory TeamMember.fromJson(Map<String, dynamic> json) {
    return TeamMember(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      title: json['title'] as String? ?? '',
      bio: json['bio'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      profileImageUrl: json['profileImageUrl'] as String? ?? '',
      department: json['department'] as String? ?? '',
      specializations:
          List<String>.from(json['specializations'] as List<dynamic>? ?? []),
      socialLinks:
          List<String>.from(json['socialLinks'] as List<dynamic>? ?? []),
      education: json['education'] as String? ?? '',
      publications:
          List<String>.from(json['publications'] as List<dynamic>? ?? []),
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'title': title,
      'bio': bio,
      'email': email,
      'phone': phone,
      'profileImageUrl': profileImageUrl,
      'department': department,
      'specializations': specializations,
      'socialLinks': socialLinks,
      'education': education,
      'publications': publications,
      'isActive': isActive,
    };
  }
}
