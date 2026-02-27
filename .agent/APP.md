# App Layer (`lib/app/`)

## Purpose
The `app` folder is the brain of the application. It contains the root configuration, main entry point, and routing logic. It determines how the app starts and how users move between different features.

## Structure

```
lib/app/
├── app_routes.dart           # Route name constants
├── router.dart               # GoRouter configuration
└── view/
    ├── app.dart              # Root MaterialApp widget
    └── home_screen_wrapper.dart  # Shell/Navigation wrapper
```

## Key Components

### 1. Routing Guide (`router.dart`)
ProConnect uses **GoRouter** for declarative navigation.
- **`AppRoutes`**: A centralized class containing all route path string constants. NEVER hardcode paths in the UI.
- **Redirect Logic**: Used for authentication-aware routing (e.g., redirecting to login if not authenticated).
- **Extra Parameter**: Used to pass complex domain objects (like a `Condo` or `User`) between screens.

### 2. Root App (`app.dart`)
- Initializes the theme.
- Configures localization.
- Sets up the `GoRouter`.
- Wraps the app in global BLoC providers (like `AuthBloc`) if they need to be accessible everywhere.

### 3. Home Screen Wrapper
- Acts as a "Shell" for the main navigation.
- Often contains the BottomNavigationBar or Sidebar.
- Persists across multiple pages to provide a consistent navigation experience.

## Best Practices
- **Never put business logic here**: This layer should only handle navigation and app-wide configuration.
- **Centralize Constants**: Keep all route names in `app_routes.dart` to avoid typos.
- **Use `context.push()`**: Prefer `context.push` or `context.go` over the legacy `Navigator` API.
