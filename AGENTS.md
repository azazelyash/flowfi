# AGENTS.md - Repository Rules & Guidelines for AI Agents

This repository contains strict instructions and constraints for all AI coding assistants (including Antigravity, Gemini, Claude, ChatGPT, Cursor, and related LLM agents). All agents working in this repository MUST comply with these rules.

---

## 1. Plan Enforcement & Architectural Integrity

- **Single Source of Truth**: The project architecture and implementation steps are defined in [`EXPENSE_TRACKER_PLAN.md`](file:///Volumes/D-Drive/Apps/expense_tracker/EXPENSE_TRACKER_PLAN.md) and the active [`implementation_plan.md`](file:///Users/azazel/.gemini/antigravity-ide/brain/4f1ef399-66a0-4532-a3bb-66022cf6b7c3/implementation_plan.md).
- **Strict Plan Adherence**: Do NOT deviate from the finalized plan, add unapproved features, or change the architecture without explicit user instruction.
- **Architecture Constraints**:
  - **Pattern**: MVC + Riverpod (`flutter_riverpod`).
  - **Offline First**: All data MUST be persisted locally using the Repository Pattern (`LocalDataSource` -> `Repository` -> `Controller` -> `View`).
  - **Firebase Readiness**: Data sources MUST be decoupled via interfaces (`ITransactionRepository`) to ensure seamless future Remote DataSource / Firebase Firestore integration without refactoring UI or controllers.
  - **No Direct DB Calls in UI**: UI widgets MUST NOT access storage layers or databases directly. They interact strictly with Riverpod controllers/providers.

---

## 2. Token Conservation & Efficiency Rules

To minimize token usage and keep context windows focused and efficient:

1. **Concise Communication**:
   - Keep chat responses brief, direct, and action-oriented.
   - Omit conversational filler, elaborate greetings, and repetitive summaries.
2. **Zero Re-Summarization**:
   - **DO NOT** repeat or summarize code, plans, or file contents in text responses after writing or editing a file.
   - Simply reference the file with a markdown link (e.g. [`EXPENSE_TRACKER_PLAN.md`](file:///Volumes/D-Drive/Apps/expense_tracker/EXPENSE_TRACKER_PLAN.md)).
3. **Surgical Code Edits**:
   - ALWAYS use targeted block replacement (`replace_file_content` / `multi_replace_file_content`) specifying precise line ranges.
   - **NEVER** overwrite entire large files with `write_to_file` when only making minor updates or additions.
4. **No Redundant Reading or Polling**:
   - Do NOT view files that have already been read or haven't changed.
   - Use exact line slices (`StartLine`/`EndLine`) when viewing large files instead of loading entire contents.
   - Do NOT poll commands or loop status calls unnecessarily.

---

## 3. Code Quality & Engineering Standards

- **Immutability & Code Generation**:
  - Domain models MUST be immutable (utilizing `freezed` or pure `const` Dart models).
  - Use `riverpod_annotation` and code generation where applicable for type-safe state management.
- **Component-Based Widget Architecture with Flutter Hooks**:
  - **NEVER** use helper builder methods (e.g. `Widget _buildHeader()`, `Widget _buildItemCard()`) inside screens or parent widgets.
  - **ALWAYS** extract UI elements into standalone `StatelessWidget`, `HookWidget`, or `HookConsumerWidget` classes inside `lib/views/widgets/`.
  - **Use `flutter_hooks` for Local Widget Lifecycle**: Use Flutter Hooks (`useTextEditingController`, `useAnimationController`, `useFocusNode`) for widget-bound state to eliminate `StatefulWidget` boilerplate and manual disposal.
  - **Maximize `const` Constructors**: ALWAYS add `const` constructors to widgets, parameters, and immutable objects wherever possible to eliminate unnecessary widget re-renders.
- **Dart Isolates for Heavy Computations**:
  - Perform heavy data processing, JSON backup encoding/decoding, file parsing, and historical analytics calculations on background Dart isolates (`Isolate.run()` / `compute()`) to guarantee main UI thread stays at 60/120fps without jank or crashes.
- **No Unit/Automated Testing**:
  - AI agents MUST NOT write unit tests, integration tests, or test scripts unless explicitly requested by the user.
  - All application testing will be conducted manually by the user.
- **Minimal Code Comments**:
  - Do NOT add redundant comments or docstrings throughout standard Flutter UI or model files.
  - ONLY add clear, concise comments when documenting complex algorithms or non-obvious business logic.
- **Static Quality & Build Checks**:
  - Run `flutter analyze` or `flutter pub run build_runner build` to verify code syntax and type correctness when needed.
  - Fix underlying root causes; never mask errors by swallowing exceptions or using dummy fallbacks.
