class WatchOption {
  final String serviceName;
  final String? url;
  final String? logo;
  final String type;
  final List<String> sources;

  const WatchOption({
    required this.serviceName,
    this.url,
    this.logo,
    this.type = 'stream',
    this.sources = const [],
  });

  factory WatchOption.fromJson(Map<String, dynamic> json) => WatchOption(
    serviceName: json['service_name'] as String? ?? '',
    url: json['url'] as String?,
    logo: json['logo'] as String?,
    type: json['type'] as String? ?? 'stream',
    sources: (json['sources'] as List<dynamic>? ?? const [])
        .map((source) => source as String)
        .toList(),
  );
}
