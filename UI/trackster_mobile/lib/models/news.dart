import 'package:json_annotation/json_annotation.dart';

part 'news.g.dart';

@JsonSerializable()
class News {
  int? news_id;
  String title;
  String summary;
  String? title_bs;
  String? summary_bs;
  String url;
  String? image_url;
  String source;
  DateTime? published_at;

  News({
    this.news_id,
    this.title = '',
    this.summary = '',
    this.title_bs,
    this.summary_bs,
    this.url = '',
    this.image_url,
    this.source = '',
    this.published_at,
  });

  bool isTranslatedFor(String language) =>
      language == 'bs' && (title_bs?.isNotEmpty ?? false);

  String titleIn(String language) =>
      isTranslatedFor(language) ? title_bs! : title;

  String summaryIn(String language) =>
      isTranslatedFor(language) ? summary_bs ?? summary : summary;

  factory News.fromJson(Map<String, dynamic> json) => _$NewsFromJson(json);
  Map<String, dynamic> toJson() => _$NewsToJson(this);
}
