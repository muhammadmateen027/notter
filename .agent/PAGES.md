# Feature Layer (`lib/pages/`)

## Purpose
The `pages` folder is where the UI and state management for each feature reside. It follows a **Feature-First** structure, meaning each directory contains everything needed for that specific slice of the app.

## Structure

```
lib/pages/
├── [feature_name]/
│   ├── bloc/                 # State management (Events, States, BLoC)
│   ├── view/                 # Screen widgets
│   └── widgets/              # Feature-specific components
```

## Key Components

### 1. BLoC (Business Logic Component)
- **State**: What the UI looks like (e.g., `Loading`, `Success`, `Error`).
- **Event**: User actions or lifecycle events (e.g., `SubmitButtonPressed`, `PageOpened`).
- **BLoC**: Maps events to states by calling Use Cases from the domain layer.

### 2. Views
- The actual screens of the application.
- Uses `BlocBuilder` and `BlocListener` to react to state changes.
- Generally kept stateless, delegating all logic to the BLoC.

### 3. Feature Widgets
- Components that are reused within this feature but aren't generic enough for the `core` layer.

## Best Practices
- **Extract Large Widgets**: If a build method or a file exceeds 300 lines, extract sub-widgets into the `widgets/` folder.
- **Provider at the Route Level**: Provide BLoCs inside the `GoRouter` builder if they are specific to a single screen.
- **Don't Share BLoCs**: Avoid using the same BLoC instance across different features to prevent state pollution.
