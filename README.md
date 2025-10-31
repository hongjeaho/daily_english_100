# Daily English 100

**기초 영어단어 100** - 한국인을 위한 필수 영어 단어 학습 앱

TDD (Test-Driven Development) 방식으로 개발되는 Flutter 앱으로, 100개의 가장 중요한 영어 단어를 체계적으로 학습할 수 있습니다.

## 🎯 프로젝트 개요

- **목표**: 한국인을 위한 100개 필수 영어 단어 학습
- **개발 방식**: TDD (Test-Driven Development)
- **기술 스택**: Flutter, Provider, SharedPreferences, JSON
- **플랫폼**: Android, iOS

## 🚀 주요 기능

### Phase 1: MVP (기본 기능)
- [x] 100개 영어 단어 목록
- [x] 단어 상세 정보 (발음, 품사, 예문)
- [x] 암기 상태 추적
- [x] 검색 기능 (영어/한글)
- [x] 진도율 표시

### Phase 2: 학습 강화 (예정)
- [ ] 카테고리별 필터링
- [ ] 즐겨찾기 기능
- [ ] 플래시카드 학습 모드
- [ ] 하단 네비게이션

### Phase 3: 게이미피케이션 (예정)
- [ ] 퀴즈 모드
- [ ] 학습 통계 및 차트
- [ ] 성취 시스템
- [ ] 학습 스트릭 추적

## 🛠 개발 환경 설정

### 사전 요구사항
- Flutter SDK (3.6.1+)
- Dart SDK
- Android Studio / VS Code
- Git

### 설치 방법

1. **프로젝트 클론**
   ```bash
   git clone <repository-url>
   cd daily_english_100
   ```

2. **의존성 설치**
   ```bash
   flutter pub get
   ```

3. **코드 생성**
   ```bash
   flutter pub run build_runner build
   ```

4. **Flutter Doctor 확인**
   ```bash
   flutter doctor
   ```

### 실행 방법

```bash
# 개발 모드 실행
flutter run

# 특정 기기에서 실행
flutter run -d android
flutter run -d chrome
```

## 🧪 테스트

### 테스트 실행
```bash
# 전체 테스트 실행
flutter test

# 테스트 커버리지 생성
flutter test --coverage

# 커버리지 리포트 확인
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html
```

### 테스트 구조
```
test/
├── models/           # 데이터 모델 테스트
├── services/         # 비즈니스 로직 테스트
├── repositories/     # 데이터 접근 테스트
├── providers/        # 상태 관리 테스트
├── widgets/          # UI 컴포넌트 테스트
├── screens/          # 화면 테스트
└── integration_test/ # 통합 테스트
```

## 📁 프로젝트 구조

```
daily_english_100/
├── lib/
│   ├── models/           # Word, Example, UserProgress
│   ├── repositories/     # WordRepository
│   ├── services/         # ProgressService, SearchService
│   ├── providers/        # WordProvider
│   ├── screens/          # WordListScreen, WordDetailScreen
│   ├── widgets/          # WordListItem, ProgressIndicator
│   └── main.dart         # 앱 진입점
├── test/                  # 테스트 파일
├── assets/data/          # JSON 데이터 파일
└── docs/                 # 문서
```

## 🎨 기술 스택

### 핵심 패키지
- `provider: ^6.1.1` - 상태 관리
- `shared_preferences: ^2.2.2` - 로컬 데이터 저장
- `json_annotation: ^4.8.1` - JSON 직렬화
- `google_fonts: ^6.1.0` - 폰트

### 개발 도구
- `json_serializable: ^6.7.1` - 코드 생성
- `build_runner: ^2.4.7` - 빌드 도구
- `mockito: ^5.4.4` - 테스트 Mock
- `test: ^1.24.9` - 단위 테스트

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

**개발 진행률**: Phase 1 (0/35 tasks) | **마지막 업데이트**: 2025-10-31