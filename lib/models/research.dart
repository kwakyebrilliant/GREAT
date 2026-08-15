class Research {
  final String id;
  final String title;
  final String abstract;
  final List<String> authors;
  final String publicationDate;
  final String journal;
  final String doi;
  final String pdfUrl;
  final List<String> keywords;
  final String category;
  final String thumbnailUrl;
  final int downloadCount;
  final int citationCount;
  final String contentType;

  Research({
    required this.id,
    required this.title,
    required this.abstract,
    required this.authors,
    required this.publicationDate,
    required this.journal,
    required this.doi,
    required this.pdfUrl,
    required this.keywords,
    required this.category,
    required this.thumbnailUrl,
    this.downloadCount = 0,
    this.citationCount = 0,
    this.contentType = 'publication',
  });

  factory Research.fromJson(Map<String, dynamic> json) {
    return Research(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      abstract: json['abstract'] as String? ?? '',
      authors: List<String>.from(json['authors'] as List<dynamic>? ?? []),
      publicationDate: json['publicationDate'] as String? ?? '',
      journal: json['journal'] as String? ?? '',
      doi: json['doi'] as String? ?? '',
      pdfUrl: json['pdfUrl'] as String? ?? '',
      keywords: List<String>.from(json['keywords'] as List<dynamic>? ?? []),
      category: json['category'] as String? ?? '',
      thumbnailUrl: json['thumbnailUrl'] as String? ?? '',
      downloadCount: json['downloadCount'] as int? ?? 0,
      citationCount: json['citationCount'] as int? ?? 0,
      contentType: json['contentType'] as String? ?? 'publication',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'abstract': abstract,
      'authors': authors,
      'publicationDate': publicationDate,
      'journal': journal,
      'doi': doi,
      'pdfUrl': pdfUrl,
      'keywords': keywords,
      'category': category,
      'thumbnailUrl': thumbnailUrl,
      'downloadCount': downloadCount,
      'citationCount': citationCount,
      'contentType': contentType,
    };
  }
}
