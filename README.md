# Countries App

A cleanly architected Flutter application for exploring global countries, tracking key statistics, and managing personal favorites. 

## Features

- **Country Exploration**: Browse all countries using the [RestCountries API](https://restcountries.com/).
- **Real-time Search**: Debouncer-optimized network search that prevents race conditions and spamming the API.
- **Offline Favorites**: Persist your favorite countries offline, complete with cached flag images.
- **Detailed Analytics**: View in-depth statistics including area, population, region, sub-region, and timezones.
- **Theme Support**: Seamlessly toggle between Light and Dark mode.
- **Refined UX**: Shimmer loading states, standardized error/empty states, and optimistic UI updates for favoriting.

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Version 3.10.0 or higher recommended)
- A compatible IDE such as VS Code or Android Studio
- An emulator, simulator, or a connected physical device

### Installation & Running Locally

1. **Clone the repository:**
   ```bash
   git clone https://github.com/your-username/countries.git
   cd countries
   ```

2. **Fetch dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run the app:**
   ```bash
   flutter run
   ```

## Environment Variables

**None required.** 

This project uses the publicly available RestCountries API (`https://restcountries.com/v3.1`), which does not require an API key, authentication tokens, or any `.env` configuration. You can pull the code and run it immediately!

## Technology & Architectural Choices

### Folder Structure
We utilize a **Layer-based (Type-based)** architecture (`models/`, `screens/`, `state/`, `services/`, `widgets/`). This flat structure was explicitly chosen to keep navigation extremely simple and avoid unnecessary nesting while separating business logic, external services, and UI components.

### State Management: `flutter_bloc`
We use `flutter_bloc` (via `Cubit`) primarily for managing the "Favorites" ecosystem. 
- **Separation of Concerns:** It neatly isolates complex logical steps (such as intercepting HTTP byte streams for offline flag caching, communicating with local storage, and issuing optimistic UI updates) away from the view layer.
- **Predictability:** State transitions (Loading → Success or Error) always map identically to the UI hierarchy.

### Local Storage: `hive`
To persist favorited countries locally, we picked `Hive`.
- **Performance:** Hive is a purely Dart-based, NoSQL key-value store that is incredibly fast.
- **Synchronous reads:** Once a Hive box is open, reads are synchronous, matching beautifully with Flutter's UI build cycles and bypassing async "loading" blanks on the Favorites page.
- **Binary caching:** It effortlessly serializes our custom `CountryDetails` models alongside raw `Uint8List` image bytes, establishing full offline parity for our saved countries.

### Additional Libraries
- **`http`**: Used for executing REST calls and manually fetching flag `bodyBytes` to avoid relying entirely on third-party caching networks.
- **`shimmer`**: Employed strictly to provide users with engaging and immediate skeleton loaders during asynchronous data acquisition.
- **`equatable`**: Streamlines value comparisons within Bloc states and data models.
