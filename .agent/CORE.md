# Core Layer (`lib/core/`)

## Purpose
The `core` folder is for framework-agnostic, reusable code that can be shared across the entire application and even between different projects. It houses the design system, utility functions, and app-wide services.

## Structure

```
lib/core/
├── config/                   # Global configuration (timeouts, app name)
├── services/                 # Dependency injection and app services
├── theme/                    # Design system (colors, spacing, text styles)
├── utils/                    # Validators, formatters, and helpers
└── widgets/                  # Highly reusable UI components
```

## Key Components

### 1. Theme Configuration
- **`app_colors.dart`**: Centralized color palette using `ColorScheme`.
- **`app_spacing.dart`**: Unified padding, margin, and gap values (e.g., `AppSpacing.p16`).
- **`app_text_styles.dart`**: predefined text styles to ensure consistent typography.
- **`app_theme.dart`**: Compilation of all the above into a `ThemeData` object.

### 2. Reusable Widgets
- **`AppButton`**: A universal button component that handles loading states, icons, and different types (primary, outlined).
- **`CustomTextField`**: A standardized text input that integrates with the core theme and validators.
- **`UnitCard` / `CondoCard`**: Common card layouts used in lists across different features.

### 3. Utilities & Services
- **`Validators`**: Centralized regex patterns and Boolean functions for form validation.
- **`DependencyInjector`**: Uses **Kiwi** to register and resolve dependencies (DataSources, Repositories, BLoCs).

## Best Practices
- **No Feature Logic**: If a widget requires a specific feature's BLoC, it doesn't belong in `core`.
- **Atomic Design**: Keep core widgets simple and configurable via parameters.
- **Avoid Magic Numbers**: Use the constants defined in `app_spacing.dart` for all layout dimensions.
