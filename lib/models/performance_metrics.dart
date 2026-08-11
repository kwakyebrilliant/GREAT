class PerformanceMetrics {
  final double pageLoadTime; // in seconds
  final double uptime; // percentage (0-100)

  PerformanceMetrics({
    required this.pageLoadTime,
    required this.uptime,
  });

  String get formattedPageLoadTime {
    return '${pageLoadTime.toStringAsFixed(1)}s';
  }

  String get formattedUptime {
    return '${uptime.toStringAsFixed(1)}%';
  }

  factory PerformanceMetrics.fromJson(Map<String, dynamic> json) {
    return PerformanceMetrics(
      pageLoadTime: (json['pageLoadTime'] as num?)?.toDouble() ?? 0.0,
      uptime: (json['uptime'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pageLoadTime': pageLoadTime,
      'uptime': uptime,
    };
  }
}
