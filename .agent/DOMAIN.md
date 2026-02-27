# Domain Layer (`lib/domain/`)

## Purpose
The `domain` layer is the most stable and important part of the application. It contains the business rules and logic that are independent of any framework or UI. It is "Pure Dart" and should not import Flutter or external packages like Firebase.

## Structure

```
lib/domain/
├── models/                   # Clean entities (Freezed objects)
├── [feature_name]/
│   ├── repository/           # Abstract repository contracts
│   └── usecase/              # Specific business logic actions
```

## Key Components

### 1. Entities (`models/`)
- Pure data classes that represent the fundamental concepts of the app (e.g., `User`, `Condo`, `Unit`).
- Uses **Freezed** for immutability and easy JSON handling.

### 2. Repository Interfaces
- Abstract classes that define *what* data operations are possible, without specifying *how* they are done.
- Example: `abstract class AuthRepository { Future<void> login(...); }`.

### 3. Use Cases
- Single-purpose classes that orchestrate the flow of data from repositories to perform a specific action.
- Example: `LoginUseCase`, `CreateCondoUseCase`.
- Helps in keeping BLoCs slim and focused on UI logic.

## Best Practices
- **No Flutter Dependencies**: This layer should be testable without starting any widget or device emulator.
- **Inversion of Control**: The domain layer dictates what data it needs, and the data layer fulfills that request.
- **Single Responsibility**: Each use case should do exactly one thing.
