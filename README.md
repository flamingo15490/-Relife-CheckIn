# Relife-CheckIn

A gamified life habit tracker — turn daily routines into an RPG adventure with XP leveling, achievement badges, and point-based rewards.

## Features

- **4 Dimensions** — Research / Study / Exercise / Expression, fully customizable with icon & color pickers
- **XP & Level System** — 100 × level^1.5 progression curve, streak bonuses up to 3x (7+ days)
- **Points Shop** — Earn points from check-ins, redeem for custom rewards with level gating
- **Statistics** — 7-day XP trend chart, weekly heatmap, streak tracking
- **Achievement Badges** — 7 achievements: first check-in, 3/7-day streak, 100 XP, level 5, all-dim check-in, first redemption
- **Daily Reminder** — Scheduled notification with customizable time
- **Undo Check-in** — Revert mistakes within a 5-minute window
- **Home Screen Widget** — Android widget showing level, total XP, today's XP, and streak
- **Onboarding** — Story-driven introduction on first launch

## Tech Stack

| Category | Technology |
|----------|------------|
| Framework | Flutter 3.x / Dart 3.x |
| State Management | Provider (ChangeNotifier) |
| Database | sqflite (SQLite) |
| Charts | fl_chart |
| Notifications | flutter_local_notifications |
| Widget | home_widget + Jetpack Glance (Kotlin) |
| Platform | Android |

## Getting Started

```bash
# Install dependencies
cd visualized_life && flutter pub get

# Run tests
flutter test

# Static analysis
flutter analyze

# Run on device
flutter run

# Build APK
flutter build apk --debug
flutter build apk --release
flutter build apk --split-per-abi
```

## Project Structure

```
visualized_life/
├── lib/
│   ├── main.dart                      # Entry point
│   ├── app.dart                       # MultiProvider + 5-tab shell
│   ├── core/
│   │   ├── database/
│   │   │   ├── database_helper.dart   # Singleton, lazy init, seed data
│   │   │   └── tables.dart            # 9 CREATE TABLE statements
│   │   ├── engine/
│   │   │   └── xp_engine.dart         # Pure static XP/level/streak math
│   │   ├── services/
│   │   │   ├── notification_service.dart  # Daily reminder singleton
│   │   │   └── widget_updater.dart        # Home widget data bridge
│   │   └── theme/
│   │       └── app_theme.dart         # Material 3 theme
│   ├── models/
│   │   ├── dimension.dart             # Dimension (20 icons + 12 colors)
│   │   ├── task.dart                  # Task
│   │   ├── checkin.dart               # Check-in record
│   │   ├── user_stats.dart            # User stats
│   │   ├── shop_item.dart             # Shop item
│   │   ├── redemption.dart            # Redemption record
│   │   └── achievement.dart           # Achievement + UserAchievement
│   ├── providers/
│   │   ├── dimension_provider.dart    # Dimension CRUD
│   │   ├── task_provider.dart         # Task CRUD
│   │   ├── checkin_provider.dart      # Check-in + undo + streak calc
│   │   ├── user_provider.dart         # XP/points management
│   │   ├── shop_provider.dart         # Redemption + level check
│   │   └── achievement_provider.dart  # Achievement loading + awarding
│   ├── widgets/
│   │   ├── level_progress_bar.dart    # Level progress bar
│   │   ├── dimension_card.dart        # Dimension card
│   │   ├── task_tile.dart             # Task row
│   │   ├── shop_item_card.dart        # Shop item card
│   │   ├── stat_card.dart             # Statistics card
│   │   ├── achievement_badge.dart     # Achievement badge
│   │   ├── checkin_heatmap.dart       # Weekly heatmap
│   │   ├── xp_trend_chart.dart        # 7-day XP line chart
│   │   ├── icon_picker.dart           # Icon picker (20 icons)
│   │   ├── color_picker.dart          # Color picker (12 colors)
│   │   └── onboarding_screen.dart     # Story-driven onboarding
│   └── screens/
│       ├── home/home_screen.dart      # Home (level, dims, badges)
│       ├── checkin/checkin_screen.dart # Daily check-in
│       ├── dimensions/dimensions_screen.dart  # Manage dimensions
│       ├── shop/shop_screen.dart      # Points shop
│       ├── stats/stats_screen.dart    # Statistics
│       └── settings/settings_screen.dart  # Settings (reminder)
├── android/app/src/main/kotlin/.../
│   └── VisualizedLifeWidget.kt       # Jetpack Glance widget
├── test/
│   └── engine/xp_engine_test.dart    # 15 XP engine tests
└── pubspec.yaml
```

## Database

Local SQLite, 9 tables:

| Table | Purpose |
|-------|---------|
| dimensions | Dimension definitions (name, icon, color, sort order) |
| tasks | Tasks (dimension FK, XP/point rewards) |
| checkins | Check-in log (date, XP, points, streak bonus) |
| user_stats | User state (total XP, level, points) |
| shop_items | Redeemable items (point cost, level requirement) |
| redemptions | Redemption history |
| achievements | Achievement definitions |
| user_achievements | Earned achievements |
| settings | Key-value settings (reminder toggle, time) |

## Architecture

- **Client-only** — No network, no sync, no auth
- **Immutable check-in log** — Never modify past entries; undo only within 5 minutes
- **Provider writes through to SQLite** — State changes are persisted immediately
- **Pure engine layer** — `XpEngine` has zero Flutter or database dependencies

## License

MIT
