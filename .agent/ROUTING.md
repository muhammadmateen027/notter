# Routing & Navigation Guide

This guide covers the routing patterns and implementation details used in ProConnect, powered by **GoRouter**.

## Architecture Overview

### 1. Route Definitions (`lib/app/app_routes.dart`)
All route paths are defined as static constants.

```dart
class AppRoutes {
  static const String home = '/';
  static const String login = '/login';
  static const String condoManagement = '/condo_management';
  // ... more routes
}
```

### 2. Router Configuration (`lib/app/router.dart`)
The `GoRouter` instance is configured here, including:
- **`refreshListenable`**: Listens to `AuthBloc` state changes to trigger redirects.
- **`redirect`**: Handles authentication-guarded routes.

## Common Navigation Patterns

### Navigation with Complex Data
To pass a domain model to a new screen, use the `extra` parameter:

```dart
context.push(
  AppRoutes.editCondo,
  extra: condo, // The Condo object
);
```

### Returning Results
When a screen (like a "Create" page) needs to signal success back to the caller:

```dart
// In the source page
final result = await context.push(AppRoutes.createCondo);
if (result == true) {
  _refreshList();
}

// In the destination page
context.pop(true); // Signal success
```

### Providing BLoCs
Always provide a fresh instance of a feature's BLoC in the route builder to ensure a clean state:

```dart
GoRoute(
  path: AppRoutes.condoManagement,
  builder: (context, state) => BlocProvider(
    create: (context) => DependencyInjector.instance.resolve<CondoManagementBloc>(),
    child: const CondoManagementPage(),
  ),
),
```

## Best Practices
- **Check `mounted`**: Before calling `context.pop()` after an async operation, always check `if (mounted)`.
- **Use `AppRoutes` constants**: Avoid hardcoding strings like `'/login'` in your widgets.
- **Deep Linking**: GoRouter supports deep linking out of the box. Ensure your paths are structured logically for URL representation.
