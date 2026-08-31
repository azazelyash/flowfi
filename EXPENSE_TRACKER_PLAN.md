# Expense Tracker - Comprehensive Project Plan

An offline-first, highly animated, intuitive Flutter application to track monthly income, expenses, net savings, and category breakdowns. Built with MVC + Riverpod, with a repository pattern designed for future Firebase cloud integration.

---

## 1. Project Vision & Goals

- **Primary Purpose**: Enable users to effortlessly track how much they earn, spend, and save each month with categorized breakdown.
- **Offline First**: All data is stored locally on the device (using Hive / Isar / SQLite) ensuring instant performance, zero latency, and 100% privacy without requiring internet access or account creation.
- **Future-Proof Architecture**: Clean Repository Pattern separating local data access from high-level business logic, allowing Firebase Cloud Sync & Remote Auth to be plugged in seamlessly later without refactoring UI or controllers.
- **Engaging & Intuitive UX**: Fluid Material 3 design, dynamic animations, rolling numbers, interactive charts (`fl_chart`), and subtle haptics.

---

## 2. Technical Architecture

### Architecture Pattern: MVC + Riverpod
```
+-----------------------------------------------------------------------+
|                               VIEWS                                   |
| (Flutter Screens, Animated Widgets, Modals, Category Chips, Charts)   |
+-----------------------------------+-----------------------------------+
                                    |
                        Observes State & Triggers Events
                                    v
+-----------------------------------------------------------------------+
|                            CONTROLLERS                                |
|  (Riverpod Notifiers: TransactionController, SummaryController, etc.) |
+-----------------------------------+-----------------------------------+
                                    |
                           Invokes Data Layer
                                    v
+-----------------------------------------------------------------------+
|                          REPOSITORIES                                 |
|  (ITransactionRepository, ICategoryRepository, IBudgetRepository)     |
+-------------------+-------------------------------+-------------------+
                    |                               |
          (Current Active Engine)            (Future Extension)
                    v                               v
+---------------------------------------+ +-----------------------------+
|          LOCAL DATA SOURCE            | |     REMOTE DATA SOURCE      |
|    (Hive / Isar / Local SQLite)       | | (Firebase Firestore & Auth) |
+---------------------------------------+ +-----------------------------+
```

### Key Architectural Layers:
1. **Models (`lib/data/models/`)**: Pure immutable Dart classes (`Transaction`, `Category`, `BudgetGoal`, `SavingsTarget`, `MonthlySummary`).
2. **Data Layer (`lib/data/`)**:
   - `LocalDataSource`: Reads & writes objects to high-performance offline store (Hive/Isar).
   - `RemoteDataSource`: Stubbed interface for future Firebase Firestore integration.
   - `Repository`: Unified abstraction layer exposing clean async methods to controllers.
3. **Controllers (`lib/controllers/`)**:
   - `TransactionController`: Manages active month transactions buffer, category filtering, search, and CRUD.
   - `SummaryController`: Computes monthly total Earnings, Spendings, and Net Savings (`Income - Expense`).
   - `CategoryController`: Manages default and custom user categories (colors, icons, budget caps).
   - `BudgetController`: Monitors category spending vs monthly limits and raises warning alerts.
   - `SavingsController`: Tracks specific savings goals (Emergency Fund, Vacation, etc.).
   - `SecurityController`: Manages native biometric & passcode lock settings.
4. **Views (`lib/views/`)**:
   - Screens, widgets, micro-animations (`flutter_animate`), bottom sheets, and charts (`fl_chart`).

### Performance & Architectural Optimization Strategies
- **Lazy Monthly Data Caching**: `TransactionController` buffers only the active selected month's transactions in memory, querying local database boundaries (`startDate` to `endDate`) on demand when switching months.
- **Dart Isolates (`Isolate.run()` / `compute()`)**: Heavy computational operations—including full JSON backup serialization/deserialization, CSV processing, data encryption, and multi-month trend calculations—run off the main thread on dedicated background Dart Isolates to prevent UI jank and app crashes.
- **Component-Based Widget Architecture**: Zero helper builder methods (`_buildCard()`) inside screens. Every UI element is extracted into a standalone `StatelessWidget`, `StatefulWidget`, or `ConsumerWidget` in `lib/views/widgets/`.
- **`const` Constructor Enforcement**: Extensive use of `const` constructors across all widgets and immutable parameters to eliminate redundant widget rebuilds.

---

## 3. Detailed Screen & Feature Specifications

### Screen 0: First-Time Onboarding & Permissions Setup
- **Interactive Onboarding Carousel**: Smooth animated introduction cards highlighting app capabilities and 100% offline privacy guarantee.
- **Transparent Permission Request Flow**:
  - **Notifications Permission (`POST_NOTIFICATIONS`)**: Clear explanation that notifications are required for End-of-Day expense reminders and instant bank SMS transaction alerts.
  - **Auto-SMS Reading Permission (`READ_SMS` / `RECEIVE_SMS` on Android)**: Explains 100% offline local parsing of bank messages so expenses log automatically without typing.
  - **Biometrics / Native Lock Permission (`local_auth`)**: Explains WhatsApp-style device lock to secure financial data.
  - **Clear Context Cards**: Shows *Why this permission is required*, *Why it is essential for the feature*, and *Privacy Guarantee (Zero internet transfers)* before opening system permission dialogs.

### Auto-Parsed SMS Draft & Approval Workflow
- **Draft Transaction Status**: All expenses or income auto-parsed from bank SMS messages are initially created in a `Draft` state (`TransactionStatus.draft`) and kept separate from final balance totals until approved.
- **Pending Drafts Review Sheet**: A top dashboard banner/modal allowing users to quickly review, edit category/note, and **Approve** or **Discard** draft transactions in one tap.

### Smart End-of-Day (EOD) Expense & Draft Reminders
- **Daily Scheduled Local Notification**: Automatically scheduled local notification at 9:00 PM / 21:00 (`flutter_local_notifications`).
- **Dual Smart Condition Check**:
  - **Zero-Expense Check**: If 0 confirmed transactions logged today -> *"Haven't logged any expenses today? Tap to record today's spending!"*
  - **Pending Drafts Check**: If pending unapproved draft transactions exist by EOD -> *"You have N auto-tracked transactions pending review! Tap to approve or discard."*
  - If all expenses logged and zero pending drafts -> Suppress/cancel notification automatically.

### Screen 1: Dashboard (Home)
- **Monthly Overview Card**:
  - Displays **Income**, **Expenses**, and **Net Savings** for the active month.
  - Animated balance counter (rolling digit ticker when values change).
  - Quick status badge: "On Track", "Near Budget Cap", "Over Spent".
- **Spending Breakdown Donut Chart**:
  - Interactive `fl_chart` pie/donut chart showing percentage by category.
  - Tapping a slice highlights category details and total spend.
- **Quick Action Bar**:
  - Buttons for "+ Expense", "+ Income", "Transfer to Savings".
- **Recent Activity Feed**:
  - Grouped by date (Today, Yesterday, earlier this month).
  - Category icon with custom background color.
  - Swipe-to-delete with haptic feedback.

### Screen 2: Analytics & Reports
- **Month / Year Picker Header**: Easily cycle backwards and forwards across past months.
- **Cash Flow Comparison Chart**: Dual bar / area chart comparing Income vs Expense over time.
- **Category Deep Dive List**: Detailed breakdown showing total spent per category, % of monthly income, and transaction counts.
- **Data Export Button**: Export monthly summary as CSV or JSON file.

### Screen 3: Add / Edit Transaction Modal
- **Segmented Type Switcher**: Expense (Red accent), Income (Green accent), Savings Deposit (Blue accent).
- **Custom Animated Keypad / Amount Field**: Big, clear numeric entry with live currency symbol formatting.
- **Category Selector Grid**: Color-coded category chips with micro-bounce animations when selected.
- **Metadata Fields**: Date & time picker, optional note/memo, receipt image attachment stored locally.

### Screen 4: Categories & Budget Management
- **Category Customizer**: Add new custom categories with custom icons and hex color pickers.
- **Monthly Category Spending Caps**: Set budget limits per category (e.g. $400/month for Groceries).
- **Visual Budget Progress Bars**: Animated meters (Green < 75%, Yellow 75%-90%, Red > 90%).

### Screen 5: Savings Goals Tracker
- **Goal Cards**: Visual rings for individual savings targets (e.g., Car Down Payment, New Phone).
- **Deposit Action**: Easily allocate remaining monthly savings to specific goal buckets with celebratory milestone animations.

### Screen 6: Settings & Data Control
- **Currency & Formatting**: Select active currency ($, €, £, ₹, ¥, etc.).
- **Full Data Backup & Export (JSON & CSV)**:
  - **JSON Full Snapshot**: One-click export of complete app data (all transactions, custom categories, budget caps, savings targets) into a structured `expense_tracker_backup.json` file.
  - **CSV Export**: Export filtered transaction logs (date range, category, type) to CSV format for external reporting.
- **Data Restore & Migration Engine**:
  - **Offline JSON Restore**: Import previous backup JSON files to restore all transactions and settings instantly.
  - **Future Firebase Account Migration Pipeline**: Built-in data importer designed to seamlessly upload local offline JSON data directly into Firebase Firestore (`users/{userId}/...`) when a login system is introduced, ensuring zero data loss during cloud onboarding.
- **Native App Lock (WhatsApp-Style Privacy)**:
  - **Device Passcode & Biometrics Integration**: Uses device native Fingerprint, Face ID, PIN, or Pattern via `local_auth` package to protect app access.
  - **Settings Toggle**: `CupertinoSwitch` in Settings to enable/disable App Lock at any time.
  - **Background Lock & Timeout**: Instant lock upon minimizing or returning to app from background after a customizable timeout.
- **Privacy-First Auto SMS Bank Expense Detector (Android)**:
  - **100% Offline Parsing**: On-device Regex & keyword parser checks bank SMS messages (`debited`, `spent`, `VPA`, `card ending in`) locally. Zero data leaves the device or is shared with any third party.
  - **Local Push Notifications (`flutter_local_notifications`)**: Fires immediate local notifications when an expense is auto-detected (*"Expense Tracked: $24.50 at Grocery Mart. Tap to categorize!"*).
  - **Settings Toggle**: `CupertinoSwitch` in Settings to enable/disable SMS reading and auto-notifications at any time.
- **User Profile Management (100% Optional)**:
  - **Customizable Details**: Option for users to input custom Name, Email, and select a preferred Avatar from 24 vector avatars (`assets/avatars/avatar_1.svg` to `avatar_24.svg`).
  - **Automatic Random Generation**: On first launch, if details are omitted, a fun random username (e.g., "CashflowMaster_7", "CyberSaver_99") and a random SVG avatar are automatically assigned.
- **Sound Effects & Audio Feedback**:
  - **Expense Chime (`assets/audio/expense_added.mp3`)**: Plays a pleasant completion sound (`audioplayers`) whenever an expense is successfully logged.
  - **Settings Toggle**: `CupertinoSwitch` under Settings to enable or disable audio effects at any time.
- **App Version & Developer Attribution Footer**:
  - **Dynamic Version Header**: Displays live version string (`package_info_plus` e.g., `v1.0.0` - version string only, no build number).
  - **Developer Credit**: Styled footer text *"Made with ❤️ by Yash Vishwakarma"*.
- **Cloud Sync (Firebase Placeholder)**: Toggle UI showing connection status and future sync readiness.

---

## 4. Design System, Theme Engine & Premium Aesthetics

### Theme Architecture: Dynamic Tokens (Discord-style Theme Switching)
- **Dark-Only for v1**: The app will launch with a default dark theme for maximum visual impact and OLED energy savings, but all color definitions will be decoupled into dynamic tokens (`AppThemeTokens`).
- **Dynamic Token Structure (`ThemeExtension<AppThemeColors>`)**:
  - UI components will never reference hardcoded hex colors directly. Instead, they reference semantic tokens (e.g., `theme.colorScheme.surface`, `theme.colors.incomeGreen`, `theme.colors.expenseRed`, `theme.colors.cardBorder`).
  - This allows future expansion to multiple theme presets (e.g., **Discord Dark**, **Obsidian OLED**, **Cyberpunk Neon**, **Nordic Slate**, **Emerald Forest**) by simply plugging in a new Token Map.

### Selected Primary Palette: **Cyber Mint & Sunset Coral (Dribbble Modern Fintech)**
- **Background**: `#0B0F19` (Deep Midnight Ink)
- **Surface & Cards**: `#151D2A` (Elevated Charcoal Slate with `#222E42` borders)
- **Primary / Income Accent**: `#00F5A0` (Electric Cyber Mint - modern high-tech financial growth)
- **Expense Accent**: `#FF7A59` (Warm Sunset Coral/Orange - soft, distinct, & premium visual urgency)
- **Transfer / Savings Accent**: `#6366F1` (Neon Indigo / Electric Violet - modern fintech signature)
- **Neutral Text**: High-contrast Crisp White `#F8FAFC` & Muted Slate `#94A3B8`

### Native & Custom Animated Splash Screen
- **Themed Native Splash Screen (`flutter_native_splash`)**: Configured matching `#0B0F19` Obsidian Ink dark background on Android and iOS launch screens to prevent white screen flashes.
- **Animated Flutter In-App Splash Screen**: Smooth scale, pulse, and fade entrance animation (`flutter_animate`) while initializing Hive database boxes, Riverpod states, and biometrics.

### Advanced UX Controls: Universal Lazy Loading & Animated Pull-to-Refresh
- **Universal Lazy Loading**: All transaction lists, category grids, historical charts, and receipt image attachments use lazy building (`SliverList`, `ListView.builder`) with viewport item recycling to guarantee zero scroll lag.
- **Custom Animated Elastic Pull-to-Refresh**: Replaces standard Material `RefreshIndicator` with a custom springy, animated elastic pull-to-refresh control featuring Cyber Mint spinner animations and haptic feedback.

### Component Design & Cupertino Micro-Interactions
- **Cupertino Components**: Integration of polished iOS/Cupertino elements where they excel over Material 3 defaults (e.g., `CupertinoSwitch` for settings toggles, `CupertinoSlidingSegmentedControl` for Income/Expense tabs, `CupertinoContextMenu` / `CupertinoActionSheet` for quick options).
- **Glassmorphism & Frosted Surfaces**: Top navigation headers and modal bottom sheets utilize subtle blur effects (`BackdropFilter` + acrylic opacity).
- **Typography & Elevation**: Clean geometric sans-serif fonts (e.g., Inter / Outfit) with subtle card shadows and gradient borders.

---

## 5. AI Recommendations & UX Enhancements

1. **Daily Safe Spend Indicator**: Show a dynamic widget telling the user how much they can safely spend per day for the rest of the month without exceeding their target savings.
2. **Micro-Animations & Tactile Haptics**: Staggered list animations using `flutter_animate`, smooth modal slide-ups, and subtle haptics (`HapticFeedback.lightImpact()`).
3. **Smart Category Presets**: Pre-seed the database with popular categories (Food & Dining, Rent & Utilities, Transport, Shopping, Entertainment, Salary, Freelance, Investment).
4. **Offline JSON Export/Import**: Full local control over user data with zero vendor lock-in.

---

## 5. Technology Stack & Dependencies

- **Framework**: Flutter (Dart SDK ^3.11.0)
- **State Management & Hooks Architecture**: `flutter_riverpod` (^2.6.1), `hooks_riverpod` (^2.6.1), and `flutter_hooks` (^0.20.5) with `HookConsumerWidget` for clean widget lifecycle management.
- **Responsive Layout & Adaptability**: `flutter_screenutil` (^5.9.3) with `.w`, `.h`, `.sp`, `.r` extensions ensuring responsive UI across all screen sizes and orientations.
- **Type-Safe Asset Code Generation**: `flutter_gen` & `flutter_gen_runner` (^5.9.0) for strongly-typed vector asset access (`Assets.svg.flowfi.svg`).
- **Models & Serialization**: `freezed` (^2.5.2), `freezed_annotation` (^2.4.4), `json_annotation` (^4.9.0), `json_serializable` (^6.8.0).
- **Local Persistence**: `hive` (^2.2.3), `hive_flutter` (^1.1.0).
- **Charts, Visuals & Vectors**: `fl_chart` (^1.2.0), `flutter_animate` (^4.5.2), `flutter_svg` (^2.3.0).
- **Localization & Multi-Language (i18n / l10n)**: `flutter_localizations` & `intl` (^0.20.2) with ARB files (`lib/l10n/app_en.arb`) and `AppLocalizations` code generation. Zero hardcoded UI strings to support adding new languages seamlessly.
- **Audio Feedback**: `audioplayers` (^6.7.1) playing `assets/audio/expense_added.mp3` on successful expense entry (toggleable in Settings).
- **Security & Biometrics**: `local_auth` (^3.0.2) for WhatsApp-style FaceID/Fingerprint/PIN native lock screen overlay.
- **Utilities & Storage**: `intl` (^0.20.2), `uuid` (^4.6.0), `path_provider` (^2.1.6), `file_picker` (^12.1.2), `share_plus` (^13.3.0), `flutter_local_notifications` (^22.3.0), `flutter_native_splash` (^2.4.7).

---

## 6. Prioritized Development Flow & Feature Roadmap (Flowfi)

```
[Phase 1: Core Data & Theme] ──► [Phase 2: Riverpod Controllers] ──► [Phase 3: Core UI & Modals]
                                                                              │
[Phase 5: Polish & Splash]   ◄── [Phase 4: Privacy, SMS & Security] ◄─────────┘
```

### Phase 1: Core Foundation, Theme & Responsiveness (High Priority)
1. **App Identity & Asset Pipeline**: Configure **Flowfi** title, `flutter_screenutil` (`ScreenUtilInit` with `.w`, `.h`, `.sp`, `.r`), `flutter_gen` for type-safe asset generation (`Assets.svg.flowfi.svg`), and ARB localization setup (`lib/l10n/app_en.arb`).
2. **Hive Offline Storage Setup**: Initialize `HiveBox` adapters and local persistence engine.
3. **Domain Models**: Build immutable domain models (`TransactionModel`, `CategoryModel`, `BudgetModel`, `SavingsGoalModel`, `UserProfileModel`) using `freezed` with status flags (`TransactionStatus.draft` / `confirmed`).
4. **Repository Abstraction Layer**: Implement `ITransactionRepository`, `LocalDataSource`, and stubbed `RemoteDataSource` for Firebase readiness.
5. **Dynamic Theme Engine**: Implement Cyber Mint & Sunset Coral dynamic token engine (`ThemeExtension<AppThemeColors>`) locked to Dark Mode for v1.

### Phase 2: State Controllers & Business Logic (High Priority)
1. **`TransactionController`**: Implement lazy monthly data caching (buffers active month only; on-demand date boundary queries on month switch).
2. **`SummaryController`**: Implement monthly math (Earnings, Spendings, Net Savings) using Dart Isolates (`Isolate.run()`) for heavy calculations.
3. **`CategoryController` & `BudgetController`**: Seed default categories and calculate monthly category spending caps.
4. **`ProfileController`**: Handle optional User Profile settings with automatic random username generator (e.g. "CyberSaver_42") and random SVG avatar assignment from 24 vector avatars (`assets/avatars/avatar_1.svg` to `avatar_24.svg`).
5. **`AudioController`**: Audio feedback manager using `audioplayers` to trigger `assets/audio/expense_added.mp3` on successful expense logging.

### Phase 3: Core Views & Component Architecture (Medium Priority)
1. **Component Library (`lib/views/widgets/`)**: Build modular, reusable `StatelessWidget` / `ConsumerWidget` components with strict `const` constructors (`AnimatedSummaryCard`, `TransactionTile`, `QuickAddFab`, `BudgetProgressBar`, `DraftPendingBanner`).
2. **`MainNavigationScreen`**: Build bottom navigation bar container with fluid page switches.
3. **`DashboardScreen`**: Build overview card, rolling number tickers, `fl_chart` donut graph, pending draft approvals banner, and recent activity list.
4. **`AddTransactionModal`**: Build bottom sheet modal with Expense/Income/Savings segmented toggle, custom numeric keypad, category grid, date picker, notes, and local receipt picture attachment.

### Phase 4: Security, SMS Auto-Tracker & Data Migration (Medium Priority)
1. **`SecurityController` & Native App Lock**: Integrate `local_auth` for WhatsApp-style biometrics/passcode lock overlay with background lock timeout.
2. **On-Device Auto SMS Bank Detector**: Build background SMS listener (`flutter_sms_inbox`) for bank messages, auto-creating draft transactions (`TransactionStatus.draft`).
3. **Draft Approval Review Workflow**: Build 1-tap review sheet to approve, edit category, or discard pending SMS drafts.
4. **Data Import/Export Engine**: JSON full snapshot backup/restore, CSV export, and Firebase Firestore migration pipeline.
5. **`AnalyticsScreen` & `SavingsScreen`**: Cashflow bar/line charts (`fl_chart`) and savings targets progress rings.

### Phase 5: Onboarding, EOD Reminders & Final Polish (Polish Phase)
1. **Splash Screens**: Native splash screen (`flutter_native_splash`) in `#0B0F19` + Animated In-App Splash Screen (`flutter_animate` using `assets/svg/flowfi.svg`).
2. **First-Time Onboarding Flow**: Animated onboarding carousel with permission request cards (Notifications, Auto-SMS, Biometrics) explaining *Why needed* and *100% Offline Privacy Guarantee*.
3. **Smart EOD Reminders**: `flutter_local_notifications` 9:00 PM daily alarm checking zero-expenses logged today and pending SMS draft approvals (using `fi_monochrome.svg` notification icon).
4. **Custom Elastic Pull-to-Refresh**: Animated elastic pull-to-refresh with Cyber Mint spinner & haptic feedback.
5. **Static Quality Check**: Run `flutter analyze` to guarantee zero warnings or code errors.

---

## 7. Master Feature Checklist (Flowfi)

- [x] Configure **Flowfi** app branding & SVG vector asset pipeline (`assets/svg/flowfi.svg`, `flow.svg`, `fi.svg`, `fi_monochrome.svg`).
- [x] Configure `flutter_screenutil` (`ScreenUtilInit`) with `.w`, `.h`, `.sp`, `.r` extensions to guarantee responsive layouts across all device sizes and orientations.
- [x] Configure `flutter_gen` & `flutter_gen_runner` for strongly-typed, auto-generated asset references (`Assets.svg.flowfi.svg`).
- [x] Configure `flutter_localizations` & `intl` with ARB files (`lib/l10n/app_en.arb`) and zero hardcoded UI strings to support multi-language expansion cleanly.
- [x] Initialize Hive offline storage engine and local persistence repositories.
- [x] Build decoupled `ITransactionRepository` interface for future Firebase Cloud sync.
- [x] Create immutable domain models (`TransactionModel`, `CategoryModel`, `BudgetModel`, `SavingsGoalModel`) with `freezed` & `TransactionStatus.draft`.
- [x] Implement Cyber Mint & Sunset Coral dynamic token theme engine (`ThemeExtension<AppThemeColors>`).
- [x] Implement Lazy Monthly Data Caching engine (single-month in-memory buffer with date boundary queries).
- [x] Implement Dart Isolates background computation (`Isolate.run()` / `compute()`) for heavy JSON/analytics tasks.
- [x] Enforce Component-Based Widget Architecture with Flutter Hooks (`HookConsumerWidget` / `HookWidget` for controllers/animations) and strict `const` constructor usage.
- [x] Enforce Minimal Code Commenting standard (comments strictly on complex logic).
- [x] Build `MainNavigationScreen` container with fluid bottom navigation bar.
- [x] Build `DashboardScreen` (animated summary card, rolling digits, `fl_chart` donut graph, pending drafts banner, recent activity list).
- [x] Build `AddTransactionModal` (Expense/Income/Savings segmented switch, custom numeric keypad, category chips, date picker).
- [x] Build Native Biometric & Passcode App Lock (`SecurityController` + `local_auth` WhatsApp-style privacy).
- [x] Build Privacy-First On-Device Auto SMS Bank Expense Detector (100% offline parsing).
- [x] Build Auto-Parsed SMS Draft & 1-Tap Approval Review Workflow (`TransactionStatus.draft` -> `confirmed`).
- [x] Build Full Data Backup & Export Engine (JSON full snapshot backup/restore & CSV export).
- [x] Build User Profile Manager (optional Name/Email entry with auto-generated random username and random SVG avatar selection from 24 vector avatars in `assets/avatars/`).
- [x] Build Audio Chime Feedback engine (`audioplayers` + `assets/audio/expense_added.mp3`) with Settings toggle.
- [x] Build Dynamic App Version Display (`package_info_plus`) & Developer Credit Footer (*"Made with ❤️ by Yash Vishwakarma"*) in Settings.
- [ ] Build Firebase Firestore Account Migration Importer Pipeline.
- [x] Build `AnalyticsScreen` (historical cashflow trend bar/line graphs).
- [x] Build `CategoriesScreen` & category spending cap budget progress meters.
- [ ] Build `SavingsScreen` & savings target progress rings.
- [ ] Build Themed Native Splash Screen (`flutter_native_splash`) & Animated In-App Splash Screen (`flutter_animate`).
- [ ] Build First-Time Onboarding Flow & transparent permission request cards (Notifications, Auto-SMS, Biometrics).
- [ ] Build Smart End-of-Day (EOD) Expense & Pending Draft Reminder System (`flutter_local_notifications`).
- [x] Implement Universal Viewport Lazy Loading (`ListView.builder`, `SliverList`) across all lists & media.
- [x] Implement Custom Animated Elastic Pull-to-Refresh with Cyber Mint spinner & haptic feedback.
- [x] Perform static code analysis verification (`flutter analyze`).
