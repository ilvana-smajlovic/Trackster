import 'package:trackster_mobile/models/news.dart';
import 'package:trackster_mobile/models/search_result.dart';
import 'package:trackster_mobile/providers/base_provider.dart';

class NewsProvider extends BaseProvider<News> {
  NewsProvider() : super("News");

  @override
  News fromJson(data) => News.fromJson(data);

  // One page of articles, newest first
  Future<SearchResult<News>> getNewsPage({int page = 0, int pageSize = 20}) =>
      getPage("News/GetList", page: page, pageSize: pageSize);
}
