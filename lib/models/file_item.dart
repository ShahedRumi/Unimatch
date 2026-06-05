class FileItem {
  final String url;
  final String key;

  FileItem({required this.url, required this.key});

  factory FileItem.fromJson(Map<String, dynamic> json) {
    return FileItem(
      url: json['url'] ?? '',
      key: json['key'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'url': url,
    'key': key,
  };
}
