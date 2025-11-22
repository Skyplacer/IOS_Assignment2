# LocalEventFinderTV

tvOS 17+ application for discovering local events with focus-based navigation and rich media content.

## Features

- 🎭 Adaptive grid layout with parallax effect
- 🔍 Search and filter events
- ❤️ Save favorite events
- 📱 Siri Remote and VoiceOver support
- 🎬 Video previews and rich media content
- 🗺️ Map integration with directions
- 🧪 Unit and UI tests

## Requirements

- Xcode 15.0+
- tvOS 17.0+
- Swift 5.9+

## Getting Started

1. Clone the repository:
   ```bash
   git clone https://github.com/yourusername/LocalEventFinderTV.git
   cd LocalEventFinderTV
   ```

2. Open the project in Xcode:
   ```bash
   open LocalEventFinderTV.xcodeproj
   ```

3. Build and run the project (⌘R) in the tvOS simulator or on a physical device.

## Project Structure

- **Models/**: Core Data models and data management
- **ViewModels/**: Business logic and data preparation for views
- **Views/**: SwiftUI views and UI components
- **Resources/**: Assets, sample data, and preview content
- **Extensions/**: Swift extensions and utilities

## Running Tests

1. To run unit tests: `⌘U` or use the Test navigator in Xcode
2. To run UI tests: Select the UI test target and press `⌘U`

## Building for Distribution

1. Update the bundle identifier in project settings
2. Select a development team for code signing
3. Update version and build numbers
4. Archive the project: `Product > Archive`
5. Distribute through App Store Connect

## CI/CD

GitHub Actions workflow (`.github/workflows/ci.yml`) is configured to:
- Build and test on pull requests
- Run SwiftLint for code style
- Generate test coverage reports

## Dependencies

- Core Data for local storage
- MapKit for location services
- AVKit for video playback
- Combine for reactive programming

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
