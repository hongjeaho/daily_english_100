import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:daily_english_100/providers/word_provider.dart';
import 'package:daily_english_100/models/word.dart';

/// 단어 상세 정보 화면
///
/// 개별 단어의 상세 정보를 표시하는 화면으로,
/// 영어 단어, 발음, 품사, 한글 뜻, 예문, 동의어, 반의어 등을 보여줍니다.
/// 암기 상태 토글과 즐겨찾기 기능을 제공합니다.
class WordDetailScreen extends StatefulWidget {
  /// 표시할 단어 데이터
  final Word word;
  /// 전체 단어 목록 (이전/다음 단어 이동용)
  final List<Word> allWords;

  const WordDetailScreen({
    super.key,
    required this.word,
    this.allWords = const [],
  });

  @override
  State<WordDetailScreen> createState() => _WordDetailScreenState();
}

class _WordDetailScreenState extends State<WordDetailScreen> {
  late int _currentWordIndex;

  @override
  void initState() {
    super.initState();
    _currentWordIndex = widget.allWords.indexWhere((word) => word.id == widget.word.id);
    // 초기 즐겨찾기 상태를 WordProvider에서 가져오기
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WordProvider>().isFavorite(widget.word.id.toString());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: _buildBody(context),
      bottomNavigationBar: _buildBottomNavigation(context),
    );
  }

  /// 앱 바를 생성합니다.
  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      title: const Text('단어 상세'),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () {
          Navigator.of(context).pop();
        },
      ),
      actions: [
        Consumer<WordProvider>(
          builder: (context, wordProvider, child) {
            final isMemorized = wordProvider.memorizedWords.contains(widget.word.id.toString());

            return IconButton(
              icon: Icon(
                isMemorized ? Icons.check_box : Icons.check_box_outline_blank,
                color: isMemorized ? Colors.green : null,
              ),
              onPressed: () {
                wordProvider.toggleMemorized(widget.word.id.toString());
              },
            );
          },
        ),
        Consumer<WordProvider>(
          builder: (context, wordProvider, child) {
            return FutureBuilder<bool>(
              future: wordProvider.isFavorite(widget.word.id.toString()),
              initialData: false,
              builder: (context, snapshot) {
                final isFavorite = snapshot.data ?? false;

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  child: IconButton(
                    icon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder: (child, animation) {
                        return ScaleTransition(
                          scale: animation,
                          child: child,
                        );
                      },
                      child: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        key: ValueKey(isFavorite),
                        color: isFavorite ? Colors.red : Colors.grey.shade600,
                        size: 24,
                      ),
                    ),
                    onPressed: () async {
                      // 햅틱 피드백 추가
                      HapticFeedback.lightImpact();
                      await wordProvider.toggleFavorite(widget.word.id.toString());

                      // 토스트 메시지 표시
                      if (mounted) {
                        final newFavoriteState = await wordProvider.isFavorite(widget.word.id.toString());
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              newFavoriteState
                                ? '즐겨찾기에 추가되었습니다'
                                : '즐겨찾기에서 제거되었습니다',
                            ),
                            duration: const Duration(seconds: 1),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        );
                      }
                    },
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  /// 본문 내용을 생성합니다.
  Widget _buildBody(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildWordInfo(context),
          const SizedBox(height: 24),
          _buildMeanings(context),
          const SizedBox(height: 24),
          _buildExamples(context),
          if (widget.word.synonyms.isNotEmpty) ...[
            const SizedBox(height: 24),
            _buildSynonyms(context),
          ],
          if (widget.word.antonyms.isNotEmpty) ...[
            const SizedBox(height: 24),
            _buildAntonyms(context),
          ],
        ],
      ),
    );
  }

  /// 단어 기본 정보를 생성합니다.
  Widget _buildWordInfo(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 영어 단어
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              child: Text(
                widget.word.english,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor,
                ),
              ),
            ),
            const SizedBox(height: 8),
            // 발음 기호
            Text(
              widget.word.pronunciation,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.grey.shade600,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 8),
            // 품사
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.blue.shade100,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withValues(alpha: 0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                widget.word.partOfSpeech,
                style: TextStyle(
                  color: Colors.blue.shade800,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 한글 뜻을 생성합니다.
  Widget _buildMeanings(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.translate,
                  size: 20,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(width: 8),
                Text(
                  '의미',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...widget.word.meanings.asMap().entries.map((entry) {
              final index = entry.key;
              final meaning = entry.value;
              return AnimatedContainer(
                duration: Duration(milliseconds: 200 + (index * 50)),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        meaning,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  /// 예문을 생성합니다.
  Widget _buildExamples(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.format_quote,
                  size: 20,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(width: 8),
                Text(
                  '예문',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...widget.word.examples.asMap().entries.map((entry) {
              final index = entry.key;
              final example = entry.value;

              return AnimatedContainer(
                duration: Duration(milliseconds: 200 + (index * 50)),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.shade100),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: Colors.blue.shade600,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              example['english'] as String,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          example['korean'] as String,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.blue.shade800,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  /// 동의어를 생성합니다.
  Widget _buildSynonyms(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '동의어',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: widget.word.synonyms.map((synonym) {
                return Chip(
                  label: Text(synonym),
                  backgroundColor: Colors.green.shade100,
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  /// 반의어를 생성합니다.
  Widget _buildAntonyms(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '반의어',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: widget.word.antonyms.map((antonym) {
                return Chip(
                  label: Text(antonym),
                  backgroundColor: Colors.red.shade100,
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  /// 하단 네비게이션을 생성합니다.
  Widget _buildBottomNavigation(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: 1, // 중간 버튼 (목록)이 기본 선택
      onTap: (index) {
        if (index == 0) {
          // 이전 단어
          _navigateToPreviousWord(context);
        } else if (index == 1) {
          // 목록으로 돌아가기
          Navigator.of(context).pop();
        } else if (index == 2) {
          // 다음 단어
          _navigateToNextWord(context);
        }
      },
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.navigate_before),
          label: '이전',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.list),
          label: '목록',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.navigate_next),
          label: '다음',
        ),
      ],
    );
  }

  /// 이전 단어로 네비게이션합니다.
  void _navigateToPreviousWord(BuildContext context) {
    if (_currentWordIndex > 0) {
      final previousWord = widget.allWords[_currentWordIndex - 1];
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => WordDetailScreen(
            word: previousWord,
            allWords: widget.allWords,
          ),
        ),
      );
    } else {
      // 첫 단어인 경우 토스트 메시지 표시
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('첫 번째 단어입니다'),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  /// 다음 단어로 네비게이션합니다.
  void _navigateToNextWord(BuildContext context) {
    if (_currentWordIndex < widget.allWords.length - 1) {
      final nextWord = widget.allWords[_currentWordIndex + 1];
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => WordDetailScreen(
            word: nextWord,
            allWords: widget.allWords,
          ),
        ),
      );
    } else {
      // 마지막 단어인 경우 토스트 메시지 표시
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('마지막 단어입니다'),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }
}