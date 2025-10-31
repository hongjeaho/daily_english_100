# PRD: 자주 쓰는 영단어 100 앱

## 1. 프로젝트 개요

### 1.1 제품명
**"Daily English 100"** (가칭)

### 1.2 프로젝트 목표
한국인이 실생활에서 자주 사용하지만 기억하기 어려워하는 영단어 100개를 효과적으로 학습할 수 있는 모바일 애플리케이션 개발

### 1.3 핵심 가치 제안
- 엄선된 100개의 고빈도 영단어에 집중
- 간단하고 직관적인 UI/UX
- 오프라인 사용 가능
- 학습 진도 추적 및 관리

### 1.4 타겟 유저
- 연령: 20-40대
- 영어 초중급 학습자
- 직장인, 대학생, 여행 준비자
- 짧은 시간에 효율적으로 학습하고 싶은 사용자

### 1.5 개발 방법론
**Test-Driven Development (TDD)** 방식으로 개발하여 높은 코드 품질과 안정성 확보

---

## 2. 기능 명세

### 2.1 Phase 1 - MVP (최소 기능 제품)

#### 2.1.1 단어 목록 화면 (Home Screen)
**목적:** 100개 영단어를 한눈에 보고 접근할 수 있는 메인 화면

**기능 요구사항:**
- 100개 단어를 스크롤 가능한 리스트로 표시
- 각 단어 카드에 표시될 정보:
    - 영어 단어 (굵은 글씨, 18sp)
    - 한글 뜻 (일반 글씨, 14sp)
    - 암기 체크 상태 아이콘
    - 단어 번호 (1-100)
- 리스트 상단에 학습 진도율 표시
    - "23/100 암기 완료 (23%)"
    - 프로그레스 바
- 각 카드 탭 시 상세 화면으로 이동

**UI 스펙:**
```
┌─────────────────────────┐
│  Daily English 100      │
│  [검색 아이콘] [필터]     │
├─────────────────────────┤
│  진도: 23/100 (23%)      │
│  ████░░░░░░░░░░░        │
├─────────────────────────┤
│  [✓] 1. Important       │
│      중요한              │
├─────────────────────────┤
│  [ ] 2. Available       │
│      이용 가능한          │
├─────────────────────────┤
│  ...                    │
└─────────────────────────┘
```

**기술 구현:**
- ListView.builder 사용
- 로컬 JSON 파일에서 단어 데이터 로드
- SharedPreferences로 암기 체크 상태 저장

#### 2.1.2 단어 상세 화면 (Detail Screen)
**목적:** 선택한 단어의 상세 정보를 제공

**기능 요구사항:**
- 표시 정보:
    - 영어 단어 (큰 글씨, 볼드)
    - 발음 기호 [IPA]
    - 품사 (명사, 동사 등)
    - 한글 뜻 (여러 뜻이 있을 경우 번호로 구분)
    - 예문 2개 (영어 + 한글 번역)
    - 동의어/반의어 (선택사항)
- 암기 완료 체크박스
- 이전/다음 단어 이동 버튼
- 목록으로 돌아가기 버튼

**UI 스펙:**
```
┌─────────────────────────┐
│  [←]         [☆] [암기완료]│
├─────────────────────────┤
│                         │
│    Important            │
│    [ɪmˈpɔːrtnt]         │
│    형용사                │
│                         │
│  1. 중요한               │
│  2. 영향력 있는           │
│                         │
│  📝 예문                 │
│  This is important.     │
│  이것은 중요합니다.        │
│                         │
│  It's important to try. │
│  노력하는 것이 중요합니다.  │
│                         │
├─────────────────────────┤
│  [← 이전]        [다음 →] │
└─────────────────────────┘
```

**기술 구현:**
- 단일 단어 데이터 모델
- Hero animation (선택사항)
- PageView로 좌우 스와이프 (선택사항)

#### 2.1.3 검색 기능
**목적:** 원하는 단어를 빠르게 찾기

**기능 요구사항:**
- 검색 바 제공
- 영어 단어 검색 지원
- 한글 뜻 검색 지원
- 실시간 검색 결과 필터링
- 검색 결과가 없을 경우 "검색 결과가 없습니다" 메시지

**기술 구현:**
- TextField with onChanged
- List filtering

---

### 2.2 Phase 2 - 학습 강화 기능

#### 2.2.1 카테고리 분류
**목적:** 상황별로 단어를 분류하여 학습 효율 증대

**카테고리 목록:**
1. 일상 생활 (20개)
2. 비즈니스/업무 (20개)
3. 여행/관광 (15개)
4. 쇼핑/식사 (15개)
5. 감정/상태 (15개)
6. 기타 (15개)

**기능 요구사항:**
- 상단 탭 또는 드롭다운으로 카테고리 선택
- "전체 보기" 옵션
- 각 카테고리별 진도율 표시
- 카테고리 아이콘 표시

**UI 스펙:**
```
┌─────────────────────────┐
│ [전체][일상][비즈니스]...  │
├─────────────────────────┤
│  일상 생활: 15/20 (75%)  │
│  ███████░░░             │
├─────────────────────────┤
│  [✓] 1. Important       │
│      중요한              │
└─────────────────────────┘
```

#### 2.2.2 플래시카드 모드
**목적:** 카드 넘기기 방식으로 반복 학습

**기능 요구사항:**
- 카드 앞면: 영어 단어만 표시
- 카드 탭하면 뒤집기 (한글 뜻 표시)
- 좌우 스와이프로 다음/이전 카드
- 랜덤 순서 옵션
- 암기한 단어 제외 옵션
- 진도 표시 (현재 카드 번호/총 개수)

**UI 스펙:**
```
┌─────────────────────────┐
│        15/100           │
├─────────────────────────┤
│                         │
│                         │
│      Important          │
│                         │
│    [탭하여 뒤집기]        │
│                         │
│                         │
├─────────────────────────┤
│  [← 이전]  [셔플]  [다음→] │
└─────────────────────────┘
```

**기술 구현:**
- PageView with PageController
- AnimatedSwitcher for flip animation
- Random shuffle algorithm

#### 2.2.3 즐겨찾기 기능
**목적:** 어려운 단어를 별도 관리

**기능 요구사항:**
- 상세 화면에서 별(☆) 아이콘 탭으로 즐겨찾기 추가/제거
- 메인 화면에서 "즐겨찾기만 보기" 필터
- 즐겨찾기한 단어 개수 표시

---

### 2.3 Phase 3 - 게이미피케이션

#### 2.3.1 퀴즈 모드
**목적:** 학습 효과 검증 및 재미 요소 추가

**기능 요구사항:**
- 퀴즈 설정 화면:
    - 문제 수 선택 (10, 20, 50, 100)
    - 범위 선택 (전체, 카테고리별, 즐겨찾기만)
    - 난이도 (영→한, 한→영)
- 4지선다형 문제
- 정답/오답 즉시 피드백
- 타이머 (선택사항)
- 결과 화면:
    - 점수 (정답 개수/전체 문제)
    - 정답률
    - 틀린 문제 다시 보기
    - 결과 공유하기

**UI 스펙 (퀴즈 화면):**
```
┌─────────────────────────┐
│  문제 5/10      ⏱ 00:45 │
├─────────────────────────┤
│                         │
│    "Important"의 뜻은?   │
│                         │
│  ○ 불가능한              │
│  ○ 중요한               │
│  ○ 즉시의               │
│  ○ 가능한               │
│                         │
├─────────────────────────┤
│         [다음 문제]       │
└─────────────────────────┘
```

**기술 구현:**
- Random selection algorithm
- Timer using Timer class
- Score calculation logic

#### 2.3.2 학습 통계
**목적:** 학습 동기 부여 및 진도 관리

**기능 요구사항:**
- 전체 통계:
    - 총 암기 단어 수
    - 학습 시작일
    - 연속 학습 일수
    - 오늘 학습한 단어 수
- 카테고리별 통계
- 주간/월간 학습 그래프
- 퀴즈 평균 점수

**UI 스펙:**
```
┌─────────────────────────┐
│       학습 통계          │
├─────────────────────────┤
│  🎯 전체 진도: 23/100   │
│  📅 연속 학습: 7일       │
│  ⭐ 평균 퀴즈 점수: 85점 │
│                         │
│  📊 주간 학습 그래프      │
│  [차트 표시]             │
│                         │
│  📁 카테고리별 진도       │
│  일상생활: 15/20        │
│  비즈니스: 8/20         │
│  ...                    │
└─────────────────────────┘
```

---

## 3. 데이터 구조

### 3.1 Word Model
```dart
class Word {
  final int id;
  final String english;
  final String pronunciation; // IPA
  final String partOfSpeech; // 품사
  final List<String> koreanMeanings;
  final List<Example> examples;
  final String category;
  final List<String>? synonyms;
  final List<String>? antonyms;
  
  Word({
    required this.id,
    required this.english,
    required this.pronunciation,
    required this.partOfSpeech,
    required this.koreanMeanings,
    required this.examples,
    required this.category,
    this.synonyms,
    this.antonyms,
  });
  
  factory Word.fromJson(Map<String, dynamic> json) {
    return Word(
      id: json['id'] as int,
      english: json['english'] as String,
      pronunciation: json['pronunciation'] as String,
      partOfSpeech: json['partOfSpeech'] as String,
      koreanMeanings: (json['koreanMeanings'] as List)
          .map((e) => e as String)
          .toList(),
      examples: (json['examples'] as List)
          .map((e) => Example.fromJson(e as Map<String, dynamic>))
          .toList(),
      category: json['category'] as String,
      synonyms: json['synonyms'] != null
          ? (json['synonyms'] as List).map((e) => e as String).toList()
          : null,
      antonyms: json['antonyms'] != null
          ? (json['antonyms'] as List).map((e) => e as String).toList()
          : null,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'english': english,
      'pronunciation': pronunciation,
      'partOfSpeech': partOfSpeech,
      'koreanMeanings': koreanMeanings,
      'examples': examples.map((e) => e.toJson()).toList(),
      'category': category,
      'synonyms': synonyms,
      'antonyms': antonyms,
    };
  }
}

class Example {
  final String english;
  final String korean;
  
  Example({
    required this.english,
    required this.korean,
  });
  
  factory Example.fromJson(Map<String, dynamic> json) {
    return Example(
      english: json['english'] as String,
      korean: json['korean'] as String,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'english': english,
      'korean': korean,
    };
  }
}
```

### 3.2 User Progress Model
```dart
class UserProgress {
  final int wordId;
  final bool isMemorized;
  final bool isFavorite;
  final int reviewCount;
  final DateTime? lastReviewedAt;
  
  UserProgress({
    required this.wordId,
    this.isMemorized = false,
    this.isFavorite = false,
    this.reviewCount = 0,
    this.lastReviewedAt,
  });
  
  UserProgress copyWith({
    bool? isMemorized,
    bool? isFavorite,
    int? reviewCount,
    DateTime? lastReviewedAt,
  }) {
    return UserProgress(
      wordId: wordId,
      isMemorized: isMemorized ?? this.isMemorized,
      isFavorite: isFavorite ?? this.isFavorite,
      reviewCount: reviewCount ?? this.reviewCount,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
    );
  }
}
```

### 3.3 Quiz Result Model
```dart
class QuizResult {
  final String id;
  final DateTime date;
  final int totalQuestions;
  final int correctAnswers;
  final double score;
  final List<int> wrongWordIds;
  final int timeSpentSeconds;
  
  QuizResult({
    required this.id,
    required this.date,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.score,
    required this.wrongWordIds,
    required this.timeSpentSeconds,
  });
  
  double get accuracy => (correctAnswers / totalQuestions) * 100;
}
```

### 3.4 JSON 데이터 구조 (words.json)
```json
[
  {
    "id": 1,
    "english": "important",
    "pronunciation": "ɪmˈpɔːrtnt",
    "partOfSpeech": "형용사",
    "koreanMeanings": ["중요한", "영향력 있는"],
    "examples": [
      {
        "english": "This is very important.",
        "korean": "이것은 매우 중요합니다."
      },
      {
        "english": "It's important to be on time.",
        "korean": "시간을 지키는 것이 중요합니다."
      }
    ],
    "category": "일상생활",
    "synonyms": ["significant", "crucial"],
    "antonyms": ["unimportant", "trivial"]
  }
]
```

---

## 4. 기술 스택

### 4.1 프레임워크 & 언어
- **Flutter** 3.16+ (최신 stable 버전)
- **Dart** 3.2+

### 4.2 상태 관리
- **Provider** (초급자 추천) 또는
- **Riverpod** (중급자 추천)

### 4.3 로컬 저장소
- **shared_preferences**: 사용자 진도, 설정 저장
- **sqflite** (선택): 퀴즈 결과 이력 저장 (Phase 3)

### 4.4 필수 패키지
```yaml
dependencies:
  flutter:
    sdk: flutter
  
  # 상태 관리
  provider: ^6.1.1
  
  # 로컬 저장소
  shared_preferences: ^2.2.2
  
  # JSON 파싱
  json_annotation: ^4.8.1
  
  # UI 컴포넌트
  flutter_svg: ^2.0.9
  google_fonts: ^6.1.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  
  # JSON 직렬화
  json_serializable: ^6.7.1
  build_runner: ^2.4.7
  
  # 테스트 도구
  mockito: ^5.4.4
  test: ^1.24.9
  
  # 테스트 헬퍼
  fake_async: ^1.3.1
  clock: ^1.1.1
```

### 4.5 선택 패키지 (Phase 2-3)
```yaml
  # TTS (발음 듣기)
  flutter_tts: ^3.8.3
  
  # 차트 (통계)
  fl_chart: ^0.66.0
  
  # 공유하기
  share_plus: ^7.2.1
  
  # 로컬 알림
  flutter_local_notifications: ^16.3.0
```

---

## 5. 테스트 전략 및 TDD

### 5.1 TDD 방법론

이 프로젝트는 **Test-Driven Development (TDD)** 방식으로 개발합니다.

**TDD 사이클:**
```
1. Red: 실패하는 테스트 작성
   ↓
2. Green: 테스트를 통과하는 최소한의 코드 작성
   ↓
3. Refactor: 코드 개선 및 리팩토링
   ↓
반복
```

### 5.2 테스트 유형 및 범위

#### 5.2.1 Unit Test (단위 테스트) - 필수 ⭐⭐⭐
**목표 커버리지: 90%+**

**테스트 대상:**
- 모든 비즈니스 로직
- 데이터 모델 (Word, UserProgress, QuizResult)
- 서비스 레이어 (WordRepository, ProgressService, QuizService)
- 유틸리티 함수 (검색, 필터링, 점수 계산)
- Provider/State Management

**테스트 예시:**
```dart
// test/models/word_test.dart
group('Word Model', () {
  test('should create Word from valid JSON', () {
    // Arrange
    final json = {
      'id': 1,
      'english': 'important',
      'pronunciation': 'ɪmˈpɔːrtnt',
      'partOfSpeech': '형용사',
      'koreanMeanings': ['중요한'],
      'examples': [
        {'english': 'This is important.', 'korean': '이것은 중요합니다.'}
      ],
      'category': '일상생활',
    };
    
    // Act
    final word = Word.fromJson(json);
    
    // Assert
    expect(word.id, 1);
    expect(word.english, 'important');
    expect(word.koreanMeanings, contains('중요한'));
    expect(word.category, '일상생활');
  });
  
  test('should throw FormatException for invalid JSON', () {
    final json = {'invalid': 'data'};
    
    expect(
      () => Word.fromJson(json),
      throwsA(isA<TypeError>()),
    );
  });
  
  test('should convert Word to JSON correctly', () {
    final word = Word(
      id: 1,
      english: 'important',
      pronunciation: 'ɪmˈpɔːrtnt',
      partOfSpeech: '형용사',
      koreanMeanings: ['중요한'],
      examples: [
        Example(english: 'Test', korean: '테스트')
      ],
      category: '일상생활',
    );
    
    final json = word.toJson();
    
    expect(json['id'], 1);
    expect(json['english'], 'important');
  });
});

// test/services/progress_service_test.dart
group('ProgressService', () {
  late ProgressService service;
  late MockSharedPreferences mockPrefs;
  
  setUp(() {
    mockPrefs = MockSharedPreferences();
    service = ProgressService(prefs: mockPrefs);
  });
  
  test('should calculate progress percentage correctly', () {
    // Arrange
    when(mockPrefs.getStringList('memorized_words'))
        .thenReturn(['1', '2', '3']);
    
    // Act
    final progress = service.getProgress(totalWords: 100);
    
    // Assert
    expect(progress.memorizedCount, 3);
    expect(progress.percentage, 3.0);
  });
  
  test('should mark word as memorized', () async {
    // Arrange
    when(mockPrefs.getStringList('memorized_words'))
        .thenReturn([]);
    when(mockPrefs.setStringList(any, any))
        .thenAnswer((_) async => true);
    
    // Act
    await service.markAsMemorized(wordId: 1);
    
    // Assert
    verify(mockPrefs.setStringList('memorized_words', ['1'])).called(1);
  });
});

// test/services/search_service_test.dart
group('SearchService', () {
  late SearchService searchService;
  late List<Word> testWords;
  
  setUp(() {
    searchService = SearchService();
    testWords = [
      Word(id: 1, english: 'important', koreanMeanings: ['중요한'], ...),
      Word(id: 2, english: 'available', koreanMeanings: ['가능한'], ...),
    ];
  });
  
  test('should find words by English query', () {
    final results = searchService.search(testWords, 'import');
    
    expect(results.length, 1);
    expect(results.first.english, 'important');
  });
  
  test('should find words by Korean query', () {
    final results = searchService.search(testWords, '중요');
    
    expect(results.length, 1);
    expect(results.first.koreanMeanings, contains('중요한'));
  });
  
  test('should return empty list for no matches', () {
    final results = searchService.search(testWords, 'xyz');
    
    expect(results, isEmpty);
  });
  
  test('should be case-insensitive', () {
    final results = searchService.search(testWords, 'IMPORTANT');
    
    expect(results.length, 1);
  });
});
```

#### 5.2.2 Widget Test (위젯 테스트) - 중요 ⭐⭐
**목표 커버리지: 70%+**

**테스트 대상:**
- 핵심 UI 컴포넌트
- 사용자 인터랙션
- 상태 변화에 따른 UI 업데이트

**테스트 예시:**
```dart
// test/widgets/word_list_item_test.dart
group('WordListItem Widget', () {
  testWidgets('should display word information correctly', 
    (WidgetTester tester) async {
    // Arrange
    final word = Word(
      id: 1,
      english: 'important',
      koreanMeanings: ['중요한'],
      ...
    );
    
    // Act
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WordListItem(word: word, isMemorized: false),
        ),
      ),
    );
    
    // Assert
    expect(find.text('important'), findsOneWidget);
    expect(find.text('중요한'), findsOneWidget);
    expect(find.byIcon(Icons.check_box_outline_blank), findsOneWidget);
  });
  
  testWidgets('should show checked icon when memorized', 
    (WidgetTester tester) async {
    final word = Word(id: 1, english: 'test', ...);
    
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WordListItem(word: word, isMemorized: true),
        ),
      ),
    );
    
    expect(find.byIcon(Icons.check_box), findsOneWidget);
  });
  
  testWidgets('should trigger onTap callback when tapped', 
    (WidgetTester tester) async {
    var tapped = false;
    final word = Word(id: 1, english: 'test', ...);
    
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WordListItem(
            word: word,
            isMemorized: false,
            onTap: () => tapped = true,
          ),
        ),
      ),
    );
    
    await tester.tap(find.byType(WordListItem));
    await tester.pump();
    
    expect(tapped, true);
  });
});

// test/screens/word_list_screen_test.dart
group('WordListScreen', () {
  testWidgets('should display progress indicator', 
    (WidgetTester tester) async {
    final mockProvider = MockWordProvider();
    when(mockProvider.words).thenReturn(List.generate(
      100, 
      (i) => Word(id: i, english: 'word$i', ...),
    ));
    when(mockProvider.memorizedCount).thenReturn(23);
    
    await tester.pumpWidget(
      ChangeNotifierProvider<WordProvider>.value(
        value: mockProvider,
        child: MaterialApp(home: WordListScreen()),
      ),
    );
    
    expect(find.text('23/100 암기 완료 (23%)'), findsOneWidget);
  });
  
  testWidgets('should show search bar', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(home: WordListScreen()),
    );
    
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byIcon(Icons.search), findsOneWidget);
  });
});
```

#### 5.2.3 Integration Test (통합 테스트) - 선택 ⭐
**목표: 주요 사용자 플로우 3-5개**

**테스트 시나리오:**
1. 앱 시작 → 단어 목록 로드 → 단어 선택 → 상세 보기
2. 단어 검색 → 결과 확인 → 단어 선택
3. 플래시카드 모드 → 카드 넘기기 → 암기 체크
4. 퀴즈 시작 → 문제 풀기 → 결과 확인

**테스트 예시:**
```dart
// integration_test/app_test.dart
void main() {
  group('Main User Flow', () {
    testWidgets('should complete word learning flow', 
      (WidgetTester tester) async {
      // 1. 앱 시작
      await tester.pumpWidget(MyApp());
      await tester.pumpAndSettle();
      
      // 2. 단어 목록 확인
      expect(find.text('Daily English 100'), findsOneWidget);
      expect(find.byType(WordListItem), findsWidgets);
      
      // 3. 첫 번째 단어 선택
      await tester.tap(find.byType(WordListItem).first);
      await tester.pumpAndSettle();
      
      // 4. 상세 화면 확인
      expect(find.byType(WordDetailScreen), findsOneWidget);
      
      // 5. 암기 완료 체크
      await tester.tap(find.text('암기 완료'));
      await tester.pumpAndSettle();
      
      // 6. 뒤로가기
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      
      // 7. 진도율 확인 (1/100)
      expect(find.textContaining('1/100'), findsOneWidget);
    });
  });
}
```

### 5.3 테스트 커버리지 목표

| Phase | Unit Test | Widget Test | Integration Test |
|-------|-----------|-------------|------------------|
| Phase 1 | 85%+ | 60%+ | 1개 플로우 |
| Phase 2 | 90%+ | 70%+ | 2개 플로우 |
| Phase 3 | 90%+ | 75%+ | 3-5개 플로우 |

### 5.4 Mock 객체 사용

**Mockito를 사용한 의존성 모킹:**

```dart
// test/mocks.dart
import 'package:mockito/annotations.dart';
import 'package:shared_preferences/shared_preferences.dart';

@GenerateMocks([
  SharedPreferences,
  WordRepository,
  ProgressService,
  QuizService,
])
void main() {}

// 생성: flutter pub run build_runner build
```

### 5.5 테스트 실행 및 커버리지

**테스트 실행 명령어:**
```bash
# 모든 테스트 실행
flutter test

# 특정 테스트 파일 실행
flutter test test/models/word_test.dart

# 커버리지 리포트 생성
flutter test --coverage

# 커버리지 HTML 리포트 생성
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html
```

### 5.6 TDD 워크플로우 예시

**예시: 진도율 계산 기능 구현**

**Step 1: Red (실패하는 테스트 작성)**
```dart
// test/services/progress_service_test.dart
test('should calculate correct percentage for 23/100', () {
  // Arrange
  final service = ProgressService();
  
  // Act
  final percentage = service.calculatePercentage(
    memorized: 23,
    total: 100,
  );
  
  // Assert
  expect(percentage, 23.0);
});
```

**Step 2: Green (최소 코드로 통과)**
```dart
// lib/services/progress_service.dart
class ProgressService {
  double calculatePercentage({
    required int memorized,
    required int total,
  }) {
    return (memorized / total) * 100;
  }
}
```

**Step 3: Refactor (개선)**
```dart
class ProgressService {
  double calculatePercentage({
    required int memorized,
    required int total,
  }) {
    if (total == 0) return 0.0;
    return ((memorized / total) * 100).clamp(0.0, 100.0);
  }
}

// 추가 테스트 작성
test('should return 0 when total is 0', () {
  final service = ProgressService();
  expect(service.calculatePercentage(memorized: 0, total: 0), 0.0);
});

test('should not exceed 100%', () {
  final service = ProgressService();
  expect(service.calculatePercentage(memorized: 150, total: 100), 100.0);
});
```

### 5.7 테스트 가능한 아키텍처

**레이어드 아키텍처:**
```
┌─────────────────────────┐
│   Presentation Layer    │  ← Widget Tests
│  (Screens, Widgets)     │
├─────────────────────────┤
│   Business Logic Layer  │  ← Unit Tests
│  (Providers, Services)  │
├─────────────────────────┤
│   Data Layer            │  ← Unit Tests
│  (Repository, Models)   │
└─────────────────────────┘
```

**폴더 구조:**
```
lib/
├── models/
│   ├── word.dart
│   ├── user_progress.dart
│   └── quiz_result.dart
├── repositories/
│   └── word_repository.dart
├── services/
│   ├── progress_service.dart
│   ├── search_service.dart
│   └── quiz_service.dart
├── providers/
│   ├── word_provider.dart
│   └── quiz_provider.dart
├── screens/
│   ├── word_list_screen.dart
│   └── word_detail_screen.dart
└── widgets/
    └── word_list_item.dart

test/
├── models/
│   └── word_test.dart
├── repositories/
│   └── word_repository_test.dart
├── services/
│   ├── progress_service_test.dart
│   ├── search_service_test.dart
│   └── quiz_service_test.dart
├── providers/
│   └── word_provider_test.dart
├── widgets/
│   └── word_list_item_test.dart
├── screens/
│   └── word_list_screen_test.dart
└── mocks.dart
```

---

## 6. 화면 구조 (Screen Flow)

```
[스플래시 화면]
      ↓
[홈 화면 - 단어 목록]
      ↓
  ┌───┴───┬────────┬─────────┐
  ↓       ↓        ↓         ↓
[단어상세] [검색]  [플래시카드] [퀴즈]
                              ↓
                          [퀴즈결과]
                              ↓
                          [통계화면]
```

### 6.1 네비게이션 구조
- **Bottom Navigation Bar** (Phase 2+):
    - 홈 (단어 목록)
    - 플래시카드
    - 퀴즈
    - 통계

---

## 7. UI/UX 가이드라인

### 7.1 디자인 원칙
- **단순성**: 깔끔하고 직관적인 인터페이스
- **일관성**: 통일된 색상, 타이포그래피, 간격
- **접근성**: 충분한 대비, 읽기 쉬운 폰트 크기
- **반응성**: 빠른 피드백 (애니메이션, 로딩 인디케이터)

### 7.2 컬러 팔레트
```dart
// Primary Colors
primaryColor: Color(0xFF2196F3), // 파란색
secondaryColor: Color(0xFF03DAC6), // 청록색
accentColor: Color(0xFFFF6B6B), // 빨간색 (틀린 답)
successColor: Color(0xFF4CAF50), // 녹색 (정답)

// Background
backgroundColor: Color(0xFFF5F5F5),
cardColor: Color(0xFFFFFFFF),

// Text
textPrimary: Color(0xFF212121),
textSecondary: Color(0xFF757575),
```

### 7.3 타이포그래피
```dart
// 영어 단어: Google Fonts - Roboto
headlineLarge: 24sp, bold
headlineMedium: 18sp, bold
bodyLarge: 16sp, regular
bodyMedium: 14sp, regular

// 한글: Google Fonts - Noto Sans KR
```

### 7.4 주요 인터랙션
- 카드 탭: 상세 화면 이동 (Material ripple effect)
- 체크박스 탭: 암기 완료 토글 (체크 애니메이션)
- 스와이프: 이전/다음 단어 (PageView transition)
- 플래시카드 탭: 카드 뒤집기 (Flip animation 300ms)

---

## 8. 개발 우선순위 및 일정

### Phase 1: MVP (2주) - TDD 포함

**Week 1:**
- **Day 1-2: 프로젝트 셋업 및 기초**
    - 프로젝트 생성 및 패키지 설치
    - 테스트 환경 구성
    - Word 모델 TDD 구현
    - Example 모델 TDD 구현
    - JSON 파싱 테스트

- **Day 3-4: Repository & Service 레이어**
    - WordRepository TDD 구현
    - JSON 파일 로딩 테스트
    - ProgressService TDD 구현
    - SearchService TDD 구현
    - SharedPreferences Mock 테스트

- **Day 5: Provider & 데이터 준비**
    - WordProvider TDD 구현
    - 100개 단어 JSON 데이터 작성
    - 카테고리별 분류

**Week 2:**
- **Day 1-2: 단어 목록 화면**
    - WordListItem Widget Test
    - WordListScreen Widget Test
    - 진도율 표시 로직 테스트
    - UI 구현

- **Day 3: 단어 상세 화면**
    - WordDetailScreen Widget Test
    - 네비게이션 테스트
    - UI 구현

- **Day 4: 검색 기능**
    - 검색 필터링 로직 Unit Test
    - 실시간 검색 Widget Test
    - UI 구현

- **Day 5: 통합 테스트 & 폴리싱**
    - 메인 플로우 Integration Test
    - 버그 수정
    - UI 개선

### Phase 2: 학습 강화 (2주) - TDD 포함

**Week 3:**
- **Day 1-2: 카테고리 기능**
    - 카테고리 필터링 로직 Unit Test
    - 카테고리별 진도율 계산 Test
    - 탭 UI Widget Test
    - UI 구현

- **Day 3-4: 즐겨찾기 기능**
    - 즐겨찾기 저장/로드 Unit Test
    - 즐겨찾기 필터 Test
    - UI 구현

- **Day 5: 통합 및 리팩토링**
    - 카테고리 플로우 Integration Test
    - 코드 리팩토링
    - 테스트 커버리지 확인 (목표: 90%)

**Week 4:**
- **Day 1-3: 플래시카드 모드**
    - 카드 셔플 알고리즘 Unit Test
    - 카드 필터링 (암기한 단어 제외) Test
    - PageView 네비게이션 Widget Test
    - 플립 애니메이션 구현

- **Day 4-5: 테스트 & 폴리싱**
    - 플래시카드 플로우 Integration Test
    - 애니메이션 튜닝
    - 전체 테스트 실행 및 버그 수정

### Phase 3: 게이미피케이션 (2주) - TDD 포함

**Week 5:**
- **Day 1-2: 퀴즈 로직**
    - 랜덤 문제 생성 Unit Test
    - 보기 생성 알고리즘 Test
    - 정답 체크 로직 Test
    - QuizService 구현

- **Day 3-4: 퀴즈 UI**
    - 퀴즈 설정 화면 Widget Test
    - 퀴즈 문제 화면 Widget Test
    - 타이머 기능 Test
    - UI 구현

- **Day 5: 퀴즈 결과**
    - 점수 계산 Unit Test
    - 결과 저장 Test
    - 결과 화면 구현

**Week 6:**
- **Day 1-2: 학습 통계**
    - 통계 계산 로직 Unit Test
    - 날짜별 데이터 집계 Test
    - 차트 데이터 변환 Test
    - 통계 화면 구현

- **Day 3-4: 통합 테스트**
    - 전체 퀴즈 플로우 Integration Test
    - 통계 플로우 Integration Test
    - E2E 시나리오 테스트

- **Day 5: 최종 마무리**
    - 전체 테스트 커버리지 확인
    - 성능 테스트
    - 버그 수정
    - 문서화

**총 개발 기간: 6주 (TDD 포함)**

---

## 9. 성공 지표 (KPI)

### 9.1 사용자 참여도
- 일일 활성 사용자(DAU)
- 앱 실행 빈도
- 평균 세션 시간: 5분 이상

### 9.2 학습 효과
- 단어 암기 완료율: 평균 70% 이상
- 퀴즈 평균 점수: 80점 이상
- 연속 학습 일수: 평균 7일 이상

### 9.3 앱 품질
- 크래시율: 1% 미만
- 평균 리뷰 점수: 4.5점 이상
- 앱 로딩 시간: 2초 이내

### 9.4 코드 품질 (추가)
- 테스트 커버리지: 90% 이상
- 코드 리뷰 통과율: 95% 이상
- 버그 수정 시간: 평균 24시간 이내

---

## 10. 제약사항 및 고려사항

### 10.1 기술적 제약
- 오프라인 우선 설계 (인터넷 연결 불필요)
- 앱 크기: 50MB 이하
- 최소 지원 버전:
    - Android: API 21 (Lollipop, 5.0) 이상
    - iOS: 12.0 이상

### 10.2 컨텐츠 제약
- 100개 단어로 제한 (MVP)
- 저작권 문제 없는 예문 사용
- 정확한 발음 기호 확인 필요

### 10.3 개인정보 보호
- 사용자 계정 불필요
- 개인정보 수집 없음
- 모든 데이터 로컬 저장

### 10.4 테스트 제약
- 테스트 실행 시간: 전체 5분 이내
- CI/CD 파이프라인 통합 필수
- 테스트 실패 시 배포 차단

---

## 11. 리스크 관리

### 11.1 주요 리스크
| 리스크 | 영향도 | 가능성 | 대응 방안 |
|--------|--------|--------|-----------|
| 단어 선정의 적절성 | 높음 | 중간 | 사용자 피드백 수집, 단어 교체 기능 |
| 성능 이슈 (100개 리스트) | 중간 | 낮음 | ListView.builder 사용, lazy loading |
| 데이터 손실 | 높음 | 낮음 | SharedPreferences 백업 로직 |
| 크로스 플랫폼 UI 차이 | 중간 | 중간 | 플랫폼별 테스트 강화 |
| TDD 학습 곡선 | 중간 | 높음 | 페어 프로그래밍, 코드 리뷰 강화 |
| 테스트 유지보수 비용 | 중간 | 중간 | 명확한 테스트 작성 가이드라인 |

---

## 12. 향후 확장 계획

### Version 2.0 (MVP 이후)
- 단어 추가 구매 (200개, 500개 팩)
- 음성 인식 발음 연습
- 소셜 기능 (친구와 진도 비교)
- 클라우드 동기화

### Version 3.0
- AI 기반 개인화 학습 경로
- 실전 회화 예문 추가
- 게임 모드 (단어 맞추기 게임)

---

## 13. 부록

### 13.1 참고 앱
- Duolingo (게이미피케이션 참고)
- Quizlet (플래시카드 참고)
- Drops (UI/UX 참고)

### 13.2 단어 선정 기준
1. 한국인 영어 학습자 대상 연구 자료
2. TOEIC/TOEFL 고빈도 단어
3. 일상 회화 빈출 단어
4. 비즈니스 영어 필수 단어

### 13.3 테스트 가이드라인

**좋은 테스트 작성 원칙:**
1. **FIRST 원칙**
    - Fast: 빠르게 실행
    - Independent: 독립적
    - Repeatable: 반복 가능
    - Self-validating: 자가 검증
    - Timely: 적시에 작성

2. **AAA 패턴**
    - Arrange: 테스트 준비
    - Act: 실행
    - Assert: 검증

3. **명확한 테스트 이름**
    - should_ExpectedBehavior_When_StateUnderTest
    - 예: should_ReturnEmptyList_When_SearchQueryHasNoMatch

4. **하나의 테스트는 하나의 개념만**
    - 단일 책임 원칙 적용

### 13.4 CI/CD 통합

**GitHub Actions 예시:**
```yaml
name: Flutter CI

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.16.0'
      - run: flutter pub get
      - run: flutter analyze
      - run: flutter test --coverage
      - run: flutter test integration_test
```

---

## 문서 이력
| 버전 | 날짜 | 작성자 | 변경 내용 |
|------|------|--------|-----------|
| 1.0 | 2025-10-29 | Claude | 초안 작성 |
| 1.1 | 2025-10-29 | Claude | TDD 방법론 및 테스트 전략 추가 |

---

**승인:**
- 제품 기획: [ ]
- 개발팀: [ ]
- 디자인팀: [ ]
- QA팀: [ ]