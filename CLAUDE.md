# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**Daily English 100** is a Flutter mobile application for learning 100 essential English words through Korean translations. This is a TDD (Test-Driven Development) project designed to help Korean speakers master frequently used English vocabulary.

**Project Status**: New project with comprehensive planning documents (PRD and task management) but no implementation yet.

## Development Commands

## 🛠️ FVM (Flutter Version Management)

이 프로젝트는 FVM으로 Flutter 버전을 관리합니다. 모든 Flutter 명령어는 `fvm flutter ...` 형식으로 실행하세요.

### Essential Flutter Commands (FVM 사용)
```bash
# Install dependencies
fvm flutter pub get

# Run the app in development
fvm flutter run

# Run on specific device
fvm flutter run -d chrome
fvm flutter run -d android
fvm flutter run -d ios

# Build for production
fvm flutter build apk
fvm flutter build ios

# Run tests
fvm flutter test

# Run tests with coverage
fvm flutter test --coverage

# Generate code (for JSON serialization, mocks)
fvm flutter pub run build_runner build
fvm flutter pub run build_runner watch

# Analyze code
fvm flutter analyze

# Clean build artifacts
fvm flutter clean
```

### Testing Commands
```bash
# Run all tests
fvm flutter test

# Run specific test file
fvm flutter test test/models/word_test.dart

# Run integration tests
fvm flutter test integration_test/

# Generate coverage report
fvm flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
```

## Architecture & Project Structure

### High-Level Architecture
This project follows a **layered architecture with TDD principles**:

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

### State Management
- **Provider** pattern for state management
- **ChangeNotifier** for reactive UI updates
- **SharedPreferences** for local data persistence

### Data Flow
1. **JSON Assets** → WordRepository → WordProvider → UI
2. **User Actions** → Provider → Service → SharedPreferences
3. **TDD Workflow**: Test → Implementation → Refactor

### Key Components (Planned)
- **Models**: `Word`, `Example`, `UserProgress`, `QuizResult`
- **Services**: `ProgressService`, `SearchService`, `QuizService`
- **Providers**: `WordProvider`, `QuizProvider`
- **Screens**: `WordListScreen`, `WordDetailScreen`, `FlashcardScreen`, `QuizScreen`
- **Widgets**: `WordListItem`, `ProgressIndicator`, `FlashcardWidget`

## Development Guidelines

### TDD Requirements
- **Write tests BEFORE implementation** (Red → Green → Refactor)
- **Target coverage**: 90%+ for unit tests, 70%+ for widget tests
- **Test structure**: Arrange → Act → Assert pattern
- **Mock dependencies** using Mockito for all external dependencies

### Code Organization
```
lib/
├── models/           # Data models with JSON serialization
├── repositories/     # Data access layer
├── services/         # Business logic and utilities
├── providers/        # State management (ChangeNotifier)
├── screens/          # Main UI screens
├── widgets/          # Reusable UI components
└── main.dart         # App entry point

test/
├── models/           # Model unit tests
├── repositories/     # Repository tests
├── services/         # Service unit tests
├── providers/        # Provider tests
├── widgets/          # Widget tests
├── screens/          # Screen tests
└── integration_test/ # End-to-end tests
```

### Key Dependencies
- `provider: ^6.1.1` - State management
- `shared_preferences: ^2.2.2` - Local storage
- `json_annotation: ^4.8.1` - JSON serialization
- `google_fonts: ^6.1.0` - Typography
- `mockito: ^5.4.4` - Testing mocks
- `build_runner: ^2.4.7` - Code generation

## Development Workflow

### Starting a New Feature
1. **Read the task.md** for specific requirements
2. **Write failing tests** first (TDD Red phase)
3. **Implement minimal code** to pass tests (Green phase)
4. **Refactor and improve** while keeping tests green
5. **Run full test suite** to ensure no regressions

### Task Status Management Rules
**IMPORTANT**: After completing any task, you MUST update dependent tasks:

1. **When a task is completed** (status changed to 🟢 완료):
   - Update the completed task in `task.md` with:
     - Change status to 🟢 완료
     - Set actual time and completion date
     - Check all checklist items
     - Add completion notes

   - **Find and update ALL dependent tasks**:
     - Search for "Task X.X 선행 필요" in task.md
     - For each dependent task, check ALL conditions:
       - **Condition 1**: 모든 선행 작업이 완료되었는지 확인
       - **Condition 2**: **이전 시퀀스 번호의 모든 작업이 완료되었는지 확인**
     - If BOTH conditions are met → Change to 🔵 준비
     - If any condition fails → Keep 🔴 블로킹

   - Commit changes with descriptive message

2. **Task State Transitions**:
   - 🔴 블로킹 → 🔵 준비: **다음 두 조건이 모두 충족될 때**
     - 모든 선행 작업이 완료됨
     - **이전 시퀀스 번호의 모든 작업이 완료됨**
   - 🔵 준비 → 🟡 작업중: When starting the task
   - 🟡 작업중 → 🟢 완료: When all DoD criteria are met

3. **Sequential Completion Rule**:
   - **Task X.Y는 Task X.(Y-1)이 완료되어야만 준비 상태가 될 수 있음**
   - **Task 2.1은 Task 1.1-1.10이 모두 완료되어야 준비 상태가 될 수 있음**
   - **Phase 2 작업들은 Phase 1의 모든 작업이 완료되어야 준비 상태가 될 수 있음**

4. **Verification**: Always check `task.md` for:
   - Dependent tasks (explicit prerequisites)
   - Previous sequence numbers (implicit prerequisites)
   - Phase completion requirements
   Before marking any task as complete

### Testing Strategy
- **Unit Tests**: Test all business logic, models, services
- **Widget Tests**: Test UI components and interactions
- **Integration Tests**: Test complete user flows
- **Coverage Goal**: 90%+ overall test coverage

### Code Quality
- Follow **Dart/Flutter style guide**
- Use **immutable objects** where possible
- Implement **proper error handling**
- Write **clear, descriptive test names**
- Use **dependency injection** for testability

## Project Features (Planned)

### Phase 1: MVP
- Word list display (100 English words)
- Word detail view with pronunciation, examples
- Progress tracking (memorized words)
- Search functionality
- Basic UI with Material Design

### Phase 2: Learning Enhancement
- Category filtering (6 categories)
- Flashcard mode with flip animations
- Favorites system
- Bottom navigation

### Phase 3: Gamification
- Quiz mode with multiple choice
- Learning statistics and charts
- Achievement system
- Study streak tracking

## Important Notes

### Data Storage
- **Words data**: Local JSON file in assets
- **User progress**: SharedPreferences
- **Quiz history**: SQLite database (Phase 3)

### Performance Requirements
- **App size**: Under 50MB
- **Loading time**: Under 2 seconds
- **Smooth scrolling**: 60fps for 100-word list
- **Search response**: Under 50ms

### Platform Support
- **Android**: API 21+ (Lollipop)
- **iOS**: 12.0+
- **Offline-first**: No internet required for core features

## Testing Commands Reference

```bash
# Development workflow
flutter pub get                    # Install dependencies
flutter pub run build_runner build # Generate code
flutter test                       # Run tests
flutter test --coverage           # Run with coverage
flutter run                       # Run app
flutter analyze                   # Static analysis

# Specific test scenarios
flutter test test/models/word_test.dart           # Single test file
flutter test --name "should_create_word"          # Tests by name
flutter test integration_test/app_test.dart       # Integration tests
```

## File Naming Conventions

- **Files**: snake_case (e.g., `word_list_item.dart`)
- **Classes**: PascalCase (e.g., `WordListItem`)
- **Variables/Methods**: camelCase (e.g., `toggleMemorized`)
- **Constants**: UPPER_SNAKE_CASE (e.g., `PRIMARY_COLOR`)
- **Test files**: Add `_test.dart` suffix (e.g., `word_test.dart`)

## response
* respond only in korean