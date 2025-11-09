# Daily English 100

**기초 영어단어 100** - 한국인을 위한 필수 영어 단어 학습 앱

TDD (Test-Driven Development) 방식으로 개발되는 Flutter 앱으로, 100개의 가장 중요한 영어 단어를 체계적으로 학습할 수 있습니다.

## 🎯 프로젝트 개요

- **목표**: 한국인을 위한 100개 필수 영어 단어 학습
- **개발 방식**: TDD (Test-Driven Development)
- **기술 스택**: Flutter, Provider, SharedPreferences, SQLite, Google Fonts
- **플랫폼**: Android, iOS
- **현재 진행률**: 65.6% (59/90 작업 완료)
- **개발 상태**: Phase 1 완료, Phase 2 진행 중, Phase 3 일부 완료

## 🚀 주요 기능

### Phase 1: MVP (✅ 완료)
- [x] **100개 영어 단어 목록** - 일상생활, 비즈니스 등 6개 카테고리
- [x] **단어 상세 정보** - 발음 기호, 품사, 의미, 예문, 동의어/반의어
- [x] **암기 상태 추적** - 학습 진도율 시각적 표시
- [x] **검색 기능** - 영어/한글 실시간 검색
- [x] **반응형 UI** - Material Design 3, 접근성 준수

### Phase 2: 학습 강화 (🟡 진행 중)
- [x] **카테고리별 필터링** - 6개 학습 카테고리 (일상생활, 비즈니스, 여행 등)
- [x] **즐겨찾기 기능** - 중요 단어 별도 보관
- [x] **플래시카드 학습 모드** - 앞/뒤 넘기기, 자동 재생, 셔플
- [x] **하단 네비게이션** - 4개 메인 탭 (단어, 플래시카드, 퀴즈, 통계)
- [x] **퀴즈 모드** - 객관식 4지선다, 난이도 조절, 한국어 보기

### Phase 3: 게이미피케이션 (🟡 진행 중)
- [x] **학습 통계 및 차트** - 주간/월간 학습 추이, 카테고리별 통계
- [x] **퀴즈 결과 분석** - 정확률, 소요 시간, 성능 레벨
- [ ] 성취 시스템 (예정)
- [ ] 학습 스트릭 추적 (예정)

## 🛠 개발 환경 설정

### 사전 요구사항
- **FVM** (Flutter Version Management) - 이 프로젝트는 FVM으로 Flutter 버전을 관리합니다
- Flutter SDK (3.6.1+)
- Dart SDK
- Android Studio / VS Code
- Git

### FVM 설치 (선택 권장)
```bash
# FVM 설치
dart pub global activate fvm

# Flutter 버전 설치
fvm install 3.24.5  # 프로젝트에서 사용하는 버전
```

### 설치 방법

1. **프로젝트 클론**
   ```bash
   git clone <repository-url>
   cd daily_english_100
   ```

2. **의존성 설치 (FVM 사용)**
   ```bash
   # FVM으로 Flutter 명령 실행
   fvm flutter pub get

   # 또는 일반 Flutter 명령 (로컬에 Flutter가 설치된 경우)
   flutter pub get
   ```

3. **코드 생성**
   ```bash
   # FVM 사용
   fvm flutter pub run build_runner build

   # 또는 일반 Flutter 명령
   flutter pub run build_runner build
   ```

4. **Flutter Doctor 확인**
   ```bash
   # FVM 사용
   fvm flutter doctor

   # 또는 일반 Flutter 명령
   flutter doctor
   ```

### 실행 방법

```bash
# FVM으로 개발 모드 실행
fvm flutter run

# 특정 기기에서 실행
fvm flutter run -d android
fvm flutter run -d ios
fvm flutter run -d chrome

# 또는 일반 Flutter 명령
flutter run
flutter run -d android
```

### 개발 명령어 (FVM)

```bash
# 테스트 실행
fvm flutter test

# 테스트 커버리지
fvm flutter test --coverage

# 앱 빌드
fvm flutter build apk
fvm flutter build ios

# 코드 분석
fvm flutter analyze

# 클린
fvm flutter clean

# 코드 생성 (실시간 모드)
fvm flutter pub run build_runner watch
```

## 🧪 테스트

### 테스트 실행
```bash
# FVM으로 전체 테스트 실행
fvm flutter test

# 테스트 커버리지 생성
fvm flutter test --coverage

# 커버리지 리포트 확인
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html

# 특정 테스트 파일 실행
fvm flutter test test/widgets/word_list_item_test.dart
```

### 테스트 구조
```
test/
├── models/           # 데이터 모델 테스트 (Word, QuizResult 등)
├── services/         # 비즈니스 로직 테스트 (ProgressService, QuizService 등)
├── repositories/     # 데이터 접근 테스트 (WordRepository)
├── providers/        # 상태 관리 테스트 (WordProvider, QuizProvider 등)
├── widgets/          # UI 컴포넌트 테스트 (WordListItem, FlashcardWidget 등)
├── screens/          # 화면 테스트 (WordListScreen, QuizScreen 등)
└── integration_test/ # 통합 테스트 (quiz_flow_test 등)
```

## 📁 프로젝트 구조

```
daily_english_100/
├── lib/
│   ├── models/           # 데이터 모델
│   │   ├── word.dart           # 단어 모델
│   │   ├── quiz_result.dart    # 퀴즈 결과 모델
│   │   └── user_progress.dart  # 학습 진도 모델
│   ├── repositories/     # 데이터 접근 계층
│   │   └── word_repository.dart
│   ├── services/         # 비즈니스 로직
│   │   ├── progress_service.dart      # 진도 관리
│   │   ├── search_service.dart        # 검색 기능
│   │   ├── category_service.dart     # 카테고리 관리
│   │   ├── flashcard_service.dart    # 플래시카드
│   │   ├── quiz_service.dart          # 퀴즈 생성
│   │   └── statistics_service.dart   # 통계 계산
│   ├── providers/        # 상태 관리
│   │   ├── word_provider.dart           # 단어 상태
│   │   ├── flashcard_provider.dart     # 플래시카드 상태
│   │   ├── quiz_provider.dart           # 퀴즈 상태
│   │   └── tab_provider.dart            # 탭 관리
│   ├── screens/          # 메인 화면
│   │   ├── word_list_screen.dart        # 단어 목록
│   │   ├── word_detail_screen.dart      # 단어 상세
│   │   ├── flashcard_screen.dart        # 플래시카드
│   │   ├── quiz_setting_screen.dart     # 퀴즈 설정
│   │   ├── quiz_question_screen.dart    # 퀴즈 문제
│   │   ├── quiz_result_screen.dart      # 퀴즈 결과
│   │   └── statistics_screen.dart       # 통계 화면
│   ├── widgets/          # 재사용 UI 컴포넌트
│   │   ├── word_list_item.dart          # 단어 리스트 아이템
│   │   ├── flashcard_widget.dart        # 플래시카드 위젯
│   │   └── category_tab.dart            # 카테고리 탭
│   ├── app_theme.dart     # 앱 테마 설정
│   └── main.dart          # 앱 진입점
├── test/                  # 테스트 파일
├── assets/data/           # JSON 데이터 파일 (words.json)
├── integration_test/      # 통합 테스트
├── task.md               # 작업 관리 문서
└── CLAUDE.md             # Claude Code 개발 가이드
```

## 🎨 기술 스택

### 핵심 프레임워크
- **Flutter 3.24.5** - UI 프레임워크 (FVM으로 버전 관리)
- **Dart** - 프로그래밍 언어

### 상태 관리 및 아키텍처
- `provider: ^6.1.1` - 상태 관리 패턴
- **TDD 아키텍처** - 레이어드 아키텍처 (Presentation → Business → Data)

### 데이터 저장
- `shared_preferences: ^2.2.2` - 사용자 설정 및 진도 저장
- `sqflite: ^2.3.3+2` - 퀴즈 이력 및 통계 데이터 (SQLite)
- `json_annotation: ^4.8.1` - JSON 직렬화 (단어 데이터)

### UI/UX
- `google_fonts: ^6.1.0` - Google Fonts (Noto Sans KR)
- **Material Design 3** - 모던한 디자인 시스템
- **반응형 UI** - 접근성 준수 (WCAG 2.1 레벨)

### 개발 도구
- `json_serializable: ^6.7.1` - 코드 생성
- `build_runner: ^2.4.7` - 빌드 도구
- `fvm` - Flutter 버전 관리

### 테스팅
- `mockito: ^5.4.4` - 테스트 Mock 객체
- `test: ^1.24.9` - 단위 테스트 프레임워크
- `integration_test` - 통합 테스트

## 📋 개발 가이드

### TDD 워크플로우
1. **Red**: 실패하는 테스트 작성
2. **Green**: 최소한의 코드로 테스트 통과
3. **Refactor**: 코드 개선 및 리팩토링

### 코드 스타일
- Dart/Flutter 공식 스타일 가이드 준수
- Immutable 객체 사용
- 의존성 주입 패턴
- 명확한 함수/변수 명명

## 🤝 기여 방법

1. Fork 프로젝트
2. 기능 브랜치 생성 (`git checkout -b feature/AmazingFeature`)
3. 변경사항 커밋 (`git commit -m 'Add some AmazingFeature'`)
4. 브랜치 푸시 (`git push origin feature/AmazingFeature`)
5. Pull Request 생성

## 📄 라이선스

이 프로젝트는 MIT 라이선스 하에 운영됩니다. 자세한 내용은 [LICENSE](LICENSE) 파일을 참고하세요.

## 📞 연락처

프로젝트 관련 문의사항은 Issues 탭을 통해 제거주시기 바랍니다.

---

**개발 진행률**: 65.6% (59/90 작업 완료) | **마지막 업데이트**: 2025-11-09

### 🎯 현재 개발 상태
- ✅ **Phase 1**: MVP 기능 완료 (100%)
- 🟡 **Phase 2**: 학습 강화 기능 진행 중 (64%)
- 🟡 **Phase 3**: 게이미피케이션 기능 진행 중 (27%)

### 📱 앱 스크린샷 (예정)
- 단어 목록 및 검색 화면
- 플래시카드 학습 모드
- 퀴즈 문제 및 결과 화면
- 학습 통계 및 차트