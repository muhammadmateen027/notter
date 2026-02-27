# Data Layer (`lib/data/`)

## Purpose
The `data` layer is responsible for interacting with external data sources like Firebase, REST APIs, or local databases. It implements the interfaces (repositories) defined in the domain layer and handles data serialization/deserialization.

## Structure

```
lib/data/
├── [feature_name]/
│   ├── datasource/           # Direct external API interactions
│   └── repository/           # Implementation of domain interfaces
└── common/                   # Shared data models or helpers
```

## Key Components

### 1. Data Sources
- This is where the actual network calls happen.
- For ProConnect, this is where **Firestore** and **Firebase Auth** code lives.
- It returns either raw JSON or Data Transfer Objects (DTOs).

### 2. Repository Implementations
- Implements the abstract classes defined in `lib/domain`.
- Acts as a bridge between the Data Source and the Domain Layer.
- **Responsibility**: Converts Data Sources' specific models (like `DocumentSnapshot`) into clean Domain Entities.

## Best Practices
- **Hide the Data Source**: The rest of the app should only know about the `Repository` interface, not the specific implementation (Firebase, etc.).
- **Error Handling**: Catch external exceptions (like `FirebaseAuthException`) and convert them into domain-specific failures.
- **No Business Logic**: This layer should only focus on fetching and persisting data.
