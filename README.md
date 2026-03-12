# Darwix AI

A Flutter AI Chat Application that integrates with Google Gemini API and supports real-time streaming responses.

## Features

- Chat UI with user and AI message bubbles
- Real-time streaming responses from Gemini API
- Typing/loading indicator during AI response generation
- Auto-scroll to latest message
- Clear chat option with confirmation dialog
- Markdown rendering for AI responses
- Copy message to clipboard
- Retry failed messages
- Dark mode toggle
- Stop streaming button
- Token usage display (prompt and completion tokens)
- Local storage of chat history using Hive
- Error handling for network, timeout, and API errors

## Architecture

The project follows Clean Architecture with three layers:

- **Domain**: Entities, enums, and repository contracts
- **Data**: Datasources (Gemini API, Hive local storage) and repository implementation
- **Presentation**: BLoC state management, pages, and widgets

### Project Structure

```
lib/
  core/
    constants/      API and app constants
    error/          Exception and failure classes
    network/        Network connectivity checker
    theme/          Light and dark theme definitions
  features/
    chat/
      data/
        datasources/    Gemini API and local storage datasources
        repositories/   Repository implementation
      domain/
        entities/       Message entity
        enums/          MessageRole, MessageStatus
        repositories/   Abstract repository contract
      presentation/
        bloc/           ChatBloc, events, and states
        pages/          ChatPage
        widgets/        MessageBubble, ChatInputBar, StreamingBubble, etc.
    theme/
      presentation/
        bloc/           ThemeBloc for dark mode management
  app.dart              MaterialApp configuration
  main.dart             Entry point and dependency setup
```

### State Management

BLoC pattern is used with the following event flow:

- `SendMessageEvent` -> saves user message, starts Gemini stream
- `StreamChunkReceived` -> appends each chunk to the streaming response
- `StreamCompleted` -> finalizes assistant message, saves to local storage
- `StopGenerationEvent` -> cancels the active stream, saves partial response
- `RetryMessageEvent` -> re-sends the user message that preceded a failed response
- `ClearChatEvent` -> deletes all messages from state and local storage

## Prerequisites

- Flutter SDK 3.9.2 or higher
- A Google Gemini API key (free tier)

## Setup

1. Clone the repository:

```bash
git clone https://github.com/your-username/darwix.git
cd darwix
```

2. Create a `.env` file in the project root:

```
GEMINI_API_KEY=your_gemini_api_key_here
```

To get a free Gemini API key, visit https://aistudio.google.com/apikey

3. Install dependencies:

```bash
flutter pub get
```

4. Run the app:

```bash
flutter run
```

## Supported Platforms

- Android
- iOS
- Web
- Windows
- macOS
- Linux

## Dependencies

| Package | Purpose |
|---|---|
| flutter_bloc | State management (BLoC pattern) |
| equatable | Value equality for BLoC states and events |
| google_generative_ai | Google Gemini API SDK |
| hive / hive_flutter | Local storage for chat history |
| flutter_markdown | Markdown rendering in AI responses |
| connectivity_plus | Network connectivity detection |
| uuid | Unique ID generation for messages |
| intl | Date/time formatting |
| flutter_dotenv | Environment variable management |

## Error Handling

The app handles the following error scenarios:

- **No internet**: Detected via connectivity_plus before API calls. Shows an error message with retry option.
- **API errors**: Gemini SDK exceptions are caught and displayed. Invalid API key, rate limits, and server errors are handled.
- **Timeout**: Request timeout errors are caught and displayed with retry option.
- **Cache errors**: Local storage failures are handled gracefully without crashing the app.

## API Model

The app uses `gemini-1.5-flash` by default. This can be changed in `lib/core/constants/api_constants.dart`.
