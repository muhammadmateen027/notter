# Notter Architecture Snapshot

This folder contains a complete snapshot of the Notter project architecture, designed to be used as a blueprint for future Flutter projects.

## Project Philosophy
Notter follows a **Feature-First Clean Architecture** pattern. This ensures:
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

- [**App Layer (app/)**]: Deep dive into app-level configuration and routing.
- [**Core Layer (core/)**](./CORE.md): Shared components and centralized styling.
- [**Data Layer (data/)**](./DATA.md): Repository implementations and data sources.
- [**Domain Layer (domain/)**](./DOMAIN.md): Business logic and entities.
- [**Feature Layer (pages/)**](./PAGES.md): UI and state management organization.
- [**Basic Learnings**](./LEARNINGS.md): Key takeaways and basic concepts learned during development.

## Key Technologies
- **Flutter SDK**
- **BLoC**: State management.
- **GoRouter**: Declarative routing.
- **Freezed**: Code generation for models.
- **Kiwi**: Dependency injection.
- **Firebase**: Backend and storage.
