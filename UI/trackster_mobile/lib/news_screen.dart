import 'package:trackster_mobile/providers/base_provider.dart'
    show imageHeaders;
import 'package:trackster_mobile/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:trackster_mobile/models/news.dart';
import 'package:trackster_mobile/providers/news_provider.dart';
import 'package:trackster_mobile/menu.dart';
import 'package:trackster_mobile/news_article_screen.dart';
import 'package:trackster_mobile/profile_avatar_button.dart';
import 'package:trackster_mobile/media_list_widgets.dart';

String formatNewsDate(DateTime? date) {
  if (date == null) return '';
  return DateFormat('d. M. y. HH:mm').format(date.toLocal());
}

void openNewsArticle(BuildContext context, News article) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => NewsArticleScreen(article: article),
    ),
  );
}

// All stored articles, newest first. Loads more as the list is scrolled.
class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  _NewsScreenState createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  static const _pageSize = 20;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ScrollController _scrollController = ScrollController();
  List<News> _articles = [];
  int _total = 0;
  int _nextPage = 0;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _failed = false;

  bool get _hasMore => _articles.length < _total;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _fetchFirstPage();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.extentAfter < 300) {
      _fetchNextPage();
    }
  }

  Future<void> _fetchFirstPage() async {
    try {
      final result = await context.read<NewsProvider>().getNewsPage(
        page: 0,
        pageSize: _pageSize,
      );
      if (!mounted) return;
      setState(() {
        _articles = result.result;
        _total = result.count;
        _nextPage = 1;
        _isLoading = false;
        _failed = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _failed = _articles.isEmpty;
      });
    }
  }

  Future<void> _fetchNextPage() async {
    if (_isLoading || _isLoadingMore || !_hasMore) return;
    setState(() {
      _isLoadingMore = true;
    });

    try {
      final result = await context.read<NewsProvider>().getNewsPage(
        page: _nextPage,
        pageSize: _pageSize,
      );
      if (!mounted) return;
      setState(() {
        // Articles saved since the first page shift the pages along, so skip any that are already in the list
        final shown = _articles.map((a) => a.news_id).toSet();
        _articles.addAll(
          result.result.where((a) => !shown.contains(a.news_id)),
        );
        _total = result.count;
        _nextPage++;
        _isLoadingMore = false;
      });
    } catch (error) {
      debugPrint("Error fetching more news: $error");
      if (!mounted) return;
      setState(() {
        _isLoadingMore = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFF81689D),
      drawer: Menu(),
      appBar: AppBar(
        backgroundColor: const Color(0xFF81689D),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: () {
            _scaffoldKey.currentState!.openDrawer();
          },
        ),
        actions: const [ProfileAvatarButton()],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageTitle(context.l10n.news),
          Divider(height: 1, thickness: 1.5, color: kListDividerColor),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    if (_failed || _articles.isEmpty) {
      // Still scrollable so pulling down can try again
      return RefreshIndicator(
        onRefresh: _fetchFirstPage,
        child: ListView(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 80),
              child: Text(
                _failed ? context.l10n.newsLoadFailed : context.l10n.noNews,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, color: Colors.white70),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchFirstPage,
      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: _articles.length + (_hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _articles.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            );
          }
          final article = _articles[index];
          return NewsListTile(
            article: article,
            onTap: () => openNewsArticle(context, article),
          );
        },
      ),
    );
  }
}

class NewsSection extends StatefulWidget {
  static const articleCount = 5;

  const NewsSection({super.key});

  @override
  _NewsSectionState createState() => _NewsSectionState();
}

class _NewsSectionState extends State<NewsSection> {
  List<News> _articles = [];
  bool _isLoading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      final result = await context.read<NewsProvider>().getNewsPage(
        page: 0,
        pageSize: NewsSection.articleCount,
      );
      if (!mounted) return;
      setState(() {
        _articles = result.result;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => NewsScreen()),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.news,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.white),
              ],
            ),
          ),
        ),
        SizedBox(height: 8),
        if (_isLoading)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
          )
        else if (_failed || _articles.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              _failed ? context.l10n.newsLoadFailed : context.l10n.noNews,
              style: TextStyle(color: Colors.white70),
            ),
          )
        else
          for (final article in _articles)
            NewsListTile(
              article: article,
              compact: true,
              onTap: () => openNewsArticle(context, article),
            ),
      ],
    );
  }
}

class NewsListTile extends StatelessWidget {
  final News article;
  final VoidCallback? onTap;
  final bool compact;

  const NewsListTile({
    super.key,
    required this.article,
    this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final imageWidth = compact ? 64.0 : 80.0;
    final imageHeight = compact ? 64.0 : 96.0;
    final placeholder = Container(
      width: imageWidth,
      height: imageHeight,
      color: Colors.grey[800],
      child: const Icon(Icons.article, color: Colors.white),
    );
    final image = article.image_url;
    final text = article
        .summaryIn(Localizations.localeOf(context).languageCode)
        .trim();

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 0 : 16,
          vertical: compact ? 10 : 14,
        ),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: kListDividerColor)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            image != null && image.isNotEmpty
                ? Image.network(
                    image,
                    headers: imageHeaders(image),
                    width: imageWidth,
                    height: imageHeight,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => placeholder,
                  )
                : placeholder,
            SizedBox(width: compact ? 12 : 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    article.titleIn(
                      Localizations.localeOf(context).languageCode,
                    ),
                    maxLines: compact ? 2 : 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: compact ? 14 : 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  // The start of the article's text
                  if (text.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      text,
                      key: ValueKey('news-text-${article.news_id}'),
                      maxLines: compact ? 2 : 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        height: 1.3,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    [
                      formatNewsDate(article.published_at),
                      article.source,
                    ].where((s) => s.isNotEmpty).join('   ·   '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
