# Notter 🎙️

Notter is a modern, high-performance Flutter application designed for seamless audio recording and intelligent AI-powered transcription/analysis. Built with a focus on visual excellence and user experience, Notter leverages Google's Gemini AI to transform your voice into actionable insights.

## Features

- **Crystal Clear Recording**: High-quality audio capture with background service support.
- **Gemini AI Integration**: Multi-modal analysis providing:
  - Verbatim Transcripts
  - Concise Meeting Notes & Todos
  - Actionable Task lists
- **Premium Design**: Sleek, glassmorphic UI with smooth animations and dynamic themes (Light/Dark/System).
- **History Management**: Keep track of all your past recordings and their AI analyses locally.
- **Multilingual Support**: Fully localized in English and Spanish.

## Getting Started

### Prerequisites

- Flutter SDK (latest stable version recommended)
- Android Studio / VS Code / Xcode
- A Google Gemini API Key

### Installation

1. **Clone the repository**:
   ```bash
   git clone https://github.com/yourusername/notter.git
   cd notter
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Configure Environment**:
   Create a `.env` file in the root directory and add your Gemini API key:
   ```env
   GEMINI_API_KEY=your_api_key_here
   ```

4. **Generate Localization and Code**:
   ```bash
   flutter gen-l10n
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

## Running the App

To run the app in development mode:
```bash
flutter run --flavor development -t lib/main_development.dart
```

## Technologies Used

- **Flutter**: UI Framework
- **Bloc/Cubit**: State Management
- **Drift (Moor)**: Local Persistence (SQLite)
- **Google Generative AI**: Gemini Flash for transcription/analysis
- **Audioplayers & Record**: Audio handling
- **Intl**: Localization

---
Built with ❤️ by [Muhammad Mateen](https://github.com/muhammadmateen)
