import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:daily_english_100/providers/word_provider.dart';
import 'package:daily_english_100/widgets/progress_indicator_widget.dart';
import 'package:daily_english_100/widgets/category_tab.dart';
import 'package:daily_english_100/widgets/word_list_item.dart';
import 'package:daily_english_100/models/word.dart';
import 'package:daily_english_100/screens/word_detail_screen.dart';
import 'dart:async';

/// 단어 목록 화면
///
/// 앱의 메인 화면으로, 전체 단어 목록을 표시하고
/// 검색, 암기 상태 관리 등 핵심 기능을 제공합니다.
class WordListScreen extends StatefulWidget {
  const WordListScreen({super.key});

  @override
  State<WordListScreen> createState() => _WordListScreenState();
}

class _WordListScreenState extends State<WordListScreen> {
  Timer? _debounceTimer;
  String _lastSearchQuery = '';

  @override
  void initState() {
    super.initState();
    // 화면이 로드될 때 단어 데이터 자동 로딩
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WordProvider>().loadWords();
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: RefreshIndicator(
        onRefresh: () => _onRefresh(context.read<WordProvider>()),
        child: Selector<WordProvider, bool>(
          selector: (context, wordProvider) => wordProvider.isLoading,
          builder: (context, isLoading, child) {
            // 로딩 상태
            if (isLoading) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            return Column(
              children: [
                // 진도율 표시
                const ProgressIndicatorWidget(),

                // 카테고리 탭
                const CategoryTab(),

                // 검색 바
                _buildSearchBar(context),

                // 단어 목록 또는 빈 상태
                Expanded(
                  child: Selector<WordProvider, List<Word>>(
                    selector: (context, wordProvider) => wordProvider.filteredWords,
                    builder: (context, filteredWords, child) {
                      return filteredWords.isEmpty
                        ? _buildEmptyState(context)
                        : _buildWordList(context, filteredWords);
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// 앱 바를 생성합니다.
  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      title: const Text('Daily English 100'),
      elevation: 0,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      foregroundColor: Theme.of(context).colorScheme.onSurface,
    );
  }

  /// 검색 바를 생성합니다.
  Widget _buildSearchBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: TextField(
        onChanged: (query) {
          _onSearchChanged(query);
        },
        controller: _textEditingController,
        decoration: InputDecoration(
          hintText: '검색어를 입력하세요',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _lastSearchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _textEditingController.clear();
                    _onSearchChanged('');
                  },
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.grey.shade100,
        ),
      ),
    );
  }

  /// 검색 변경 처리 (디바운스 적용)
  void _onSearchChanged(String query) {
    _lastSearchQuery = query;

    // 기존 타이머 취소
    _debounceTimer?.cancel();

    // 새로운 타이머 설정 (300ms 디바운스)
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        context.read<WordProvider>().searchWords(query);
      }
    });
  }

  final TextEditingController _textEditingController = TextEditingController();

  /// 단어 목록을 생성합니다.
  Widget _buildWordList(BuildContext context, List<Word> words) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      itemCount: words.length,
      // 성능 최적화: 고정된 아이템 높이로 스크롤 성능 개선
      itemExtent: 100.0,
      // 성능 최적화: 캐시 범위 증가로 부드러운 스크롤
      cacheExtent: 500.0,
      itemBuilder: (context, index) => _buildWordListItem(context, words[index], index + 1),
    );
  }

  /// 개별 단어 리스트 아이템을 생성합니다.
  Widget _buildWordListItem(BuildContext context, Word word, int wordNumber) {
    final isMemorized = context.read<WordProvider>().memorizedWords.contains(word.id.toString());

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
      child: WordListItem(
        wordNumber: wordNumber,
        word: word,
        isMemorized: isMemorized,
        onTap: () => _onWordItemTapped(context, word),
      ),
    );
  }

  /// 단어 아이템 탭 이벤트를 처리합니다.
  void _onWordItemTapped(BuildContext context, Word word) {
    final wordProvider = context.read<WordProvider>();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => WordDetailScreen(
          word: word,
          allWords: wordProvider.words,
        ),
      ),
    );
  }

  /// 새로고침 기능을 처리합니다.
  Future<void> _onRefresh(WordProvider wordProvider) async {
    try {
      await wordProvider.loadWords();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('단어 목록을 새로고쳤습니다'),
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('새로고침에 실패했습니다: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  /// 빈 상태 위젯을 생성합니다.
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 64,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            '검색 결과가 없습니다',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '다른 검색어로 시도해보세요',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              _textEditingController.clear();
              _onSearchChanged('');
            },
            icon: const Icon(Icons.refresh),
            label: const Text('검색 초기화'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        ],
      ),
    );
  }
}