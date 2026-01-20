# HN Reader

A beautiful HackerNews reader app for iOS and macOS with AI-powered article summarization.

![Swift](https://img.shields.io/badge/Swift-6.0-orange)
![Platform](https://img.shields.io/badge/Platform-iOS%2018%20%7C%20macOS%2015-blue)
![License](https://img.shields.io/badge/License-MIT-green)

## Features

- **Top 30 Stories**: Fetches the latest top stories from HackerNews
- **AI Summaries**: Uses Apple's on-device Foundation Models for privacy-preserving summarization
- **Beautiful UI**: Card-based design with smooth animations and dark mode support
- **Universal App**: Single codebase for iPhone, iPad, and Mac
- **Easy Browser Access**: Tap to read full articles in-app Safari or external browser
- **Offline Caching**: SwiftData-powered caching for offline access to summaries
- **HN Comments**: Quick access to HackerNews discussion threads

## Screenshots

| iPhone | iPad | Mac |
|--------|------|-----|
| Feed View | Split View | Native macOS |

## Requirements

- **iOS 18.0+** / **macOS 15.0+**
- **Xcode 16.0+**
- **Swift 6.0+**
- For AI Summarization: Device with Apple Intelligence support (iOS 26+ / macOS 26+ for full Foundation Models)

## Installation

1. **Clone or download** this repository

2. **Open in Xcode**:
   ```bash
   cd HNReader
   open HNReader.xcodeproj
   ```

3. **Wait for Swift Package Manager** to resolve dependencies (SwiftSoup)

4. **Select your target**:
   - iPhone/iPad: Select iOS Simulator or your device
   - Mac: Select "My Mac"

5. **Build and Run** (Cmd+R)

## Project Structure

```
HNReader/
├── HNReaderApp.swift          # App entry point
├── ContentView.swift          # Adaptive navigation (iPhone vs iPad/Mac)
│
├── Models/
│   ├── HNStory.swift          # HackerNews story model
│   ├── Article.swift          # Extracted article content
│   └── CachedSummary.swift    # SwiftData cache model
│
├── Services/
│   ├── HackerNewsService.swift     # HN API client
│   ├── ArticleExtractor.swift      # HTML parsing with SwiftSoup
│   ├── SummarizationService.swift  # Apple Foundation Models integration
│   └── CacheManager.swift          # SwiftData persistence
│
├── ViewModels/
│   ├── FeedViewModel.swift         # Main feed state
│   └── ArticleViewModel.swift      # Article detail state
│
├── Views/
│   ├── FeedView.swift              # Story list
│   ├── StoryCardView.swift         # Card component
│   ├── ArticleDetailView.swift     # Summary + actions
│   ├── SummaryView.swift           # AI summary display
│   └── Components/
│       ├── SafariView.swift        # In-app browser
│       ├── LoadingCardView.swift   # Skeleton loading
│       └── ErrorView.swift         # Error states
│
└── Utilities/
    ├── Constants.swift             # Config & colors
    └── Extensions.swift            # Helper extensions
```

## Usage

### Reading Stories
1. Launch the app to see the top 30 HackerNews stories
2. **Tap a card** to see the AI-generated summary
3. **Tap "Read"** to open the article in the in-app browser
4. **Long-press** a card for more options (Open in Safari, Copy Link, Share)

### Summary Features
- Summaries are generated on-device using Apple's Foundation Models
- Key points are extracted automatically
- Tap "Regenerate Summary" to get a new summary
- Summaries are cached for 24 hours

### Navigation
- **iPhone**: Stack-based navigation with cards
- **iPad/Mac**: Split view with sidebar and detail panel

## Customization

### Change Story Count
Edit `Constants.swift`:
```swift
enum API {
    static let defaultStoryCount = 30 // Change this
}
```

### Modify Summary Prompt
Edit `Constants.swift`:
```swift
enum Summarization {
    static let systemPrompt = """
    Your custom prompt here...
    """
}
```

### Theme Colors
Edit `Constants.swift`:
```swift
enum Colors {
    static let hnOrange = Color(hex: "FF6600") // HackerNews orange
}
```

## Architecture

- **MVVM Pattern**: Clean separation of Views, ViewModels, and Services
- **Swift Concurrency**: Modern async/await for all network operations
- **SwiftUI**: Declarative UI with previews for all components
- **SwiftData**: Efficient local caching with automatic persistence
- **Universal Design**: Single codebase adapts to all Apple platforms

## Dependencies

- [SwiftSoup](https://github.com/scinfu/SwiftSoup) - HTML parsing for article extraction

## API

Uses the official [HackerNews Firebase API](https://github.com/HackerNews/API):
- `GET /v0/topstories.json` - Top story IDs
- `GET /v0/item/{id}.json` - Story details

## Fallback Behavior

If Apple Foundation Models is not available (older devices or iOS versions < 26):
- App displays "Basic" label on summaries
- Falls back to extracting first 3 sentences from article
- All other features work normally

## License

MIT License - feel free to use and modify!

## Contributing

Contributions welcome! Please open an issue or PR.

---

Built with SwiftUI and Apple Foundation Models
