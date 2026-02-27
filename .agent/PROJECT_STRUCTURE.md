# ProConnect Architecture Snapshot

This folder contains a complete snapshot of the ProConnect project architecture, designed to be used as a blueprint for future Flutter projects.

## Project Philosophy
ProConnect follows a **Feature-First Clean Architecture** pattern. This ensures:
- **Scalability**: New features can be added without bloating existing ones.
- **Maintainability**: Clear separation of concerns makes it easy to find and fix bugs.
- **Reusability**: Core components and domain logic are decoupled from UI.

## High-Level Folder Structure

```
lib/
├── app/          # Application configuration, routing, and entry point
├── core/         # Shared utilities, widgets, theme, and services
├── data/         # Data layer (repositories implementation, data sources)
├── domain/       # Domain layer (entities, repository interfaces, use cases)
├── l10n/         # Localization (English/Spanish support)
└── pages/        # Feature modules (UI, BLoCs, feature-specific widgets)
```

## Documentation Modules

- [**App Layer (app/)**](file:///Users/muhammadmateen/apps/proconnect/architecture_snapshot/APP.md): Deep dive into app-level configuration and routing.
- [**Core Layer (core/)**](file:///Users/muhammadmateen/apps/proconnect/architecture_snapshot/CORE.md): Shared components and centralized styling.
- [**Data Layer (data/)**](file:///Users/muhammadmateen/apps/proconnect/architecture_snapshot/DATA.md): Repository implementations and data sources.
- [**Domain Layer (domain/)**](file:///Users/muhammadmateen/apps/proconnect/architecture_snapshot/DOMAIN.md): Business logic and entities.
- [**Feature Layer (pages/)**](file:///Users/muhammadmateen/apps/proconnect/architecture_snapshot/PAGES.md): UI and state management organization.
- [**Basic Learnings**](file:///Users/muhammadmateen/apps/proconnect/architecture_snapshot/LEARNINGS.md): Key takeaways and basic concepts learned during development.

## Key Technologies
- **Flutter SDK**
- **BLoC**: State management.
- **GoRouter**: Declarative routing.
- **Freezed**: Code generation for models.
- **Kiwi**: Dependency injection.
- **Firebase**: Backend and storage.
