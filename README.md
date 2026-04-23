# tech-support-apple

SwiftUI client application for the Tech Support system on Apple platforms.

The app works with the existing Tech Support backend API and provides authentication, ticket management, ticket conversations, user management for privileged roles, profile editing, settings, and realtime updates through Laravel Reverb.

## Stack

- Swift
- SwiftUI
- Combine
- XCTest
- URLSession
- Keychain
- Laravel Reverb websocket client
- Xcode project

## Supported Platforms

- iOS
- macOS

## Main Features

- Login and registration
- Persistent session with access token storage in Keychain
- User profile screen
- Theme settings
- Ticket creation
- My tickets list
- All tickets list for privileged roles
- Ticket details and conversation
- Ticket status management based on role and permissions
- User directory
- User editing and deletion for privileged roles
- Realtime updates for tickets, users, and forced session invalidation
- Unit tests and UI tests for core flows

## Architecture

The project is organized by feature and shared application layers.

### App

Shared application infrastructure:

- app entry point
- authorized area navigation
- configuration and environment values
- domain models
- networking
- realtime services
- security and token storage
- API services
- session state and invalidation
- UI kit components
- formatting and theme helpers
- testing container and UI testing fixtures

### Features

Feature modules contain presentation logic and screens:

- Auth
- Profile
- Settings
- Tickets
- Users

### Tests

The project includes:

- unit tests for view models, permissions, session logic, formatting, pagination, and filters
- UI tests for auth flows, role access flows, launch scenarios, and guarded screen behavior

## Configuration

The app reads runtime values from build settings and process environment.

Main configuration keys:

- `API_SCHEME`
- `API_HOST`
- `API_PORT`
- `REVERB_SCHEME`
- `REVERB_HOST`
- `REVERB_PORT`
- `REVERB_APP_KEY`
- `KEYCHAIN_SERVICE`
- `DEFAULT_DEVICE_NAME`
- `IS_DEBUG_LOGGING_ENABLED`
- `ALLOW_INSECURE_LOCALHOST_TRUST`

Configuration is resolved through:

- `AppBuildSettings`
- `AppConfigurationValueResolver`
- `AppEnvironment`

## Local Development

Open the project in Xcode:

```bash
open TechSupportApple.xcodeproj
```

Default local setup is expected to work against a local backend with HTTPS and Reverb.

Typical local values:

- API host: `127.0.0.1`
- API scheme: `https`
- Reverb host: `127.0.0.1`
- Reverb scheme: `https`

## Self-Signed Certificate Notes

For local development with a self-signed certificate, the app can allow insecure localhost trust only in debug builds when explicitly enabled.

Set:

```text
ALLOW_INSECURE_LOCALHOST_TRUST=true
```

This should be used only for local development with `localhost` or `127.0.0.1`.

Do not enable it for production builds.

## Running Tests

### macOS

```bash
xcodebuild test -project TechSupportApple.xcodeproj -scheme TechSupportApple -destination 'platform=macOS'
```

### iPhone Simulator

```bash
xcodebuild test -project TechSupportApple.xcodeproj -scheme TechSupportApple -destination 'platform=iOS Simulator,name=iPhone 17'
```

### iPad Simulator

```bash
xcodebuild test -project TechSupportApple.xcodeproj -scheme TechSupportApple -destination 'platform=iOS Simulator,name=iPad Air 11-inch (M4)'
```

## Current Test Coverage Areas

- authentication flow
- session bootstrap and logout
- invalid stored session handling
- role-based section access
- permission rules
- ticket creation
- ticket details logic
- user list search and pagination
- user editing
- phone formatting
- launch and role UI scenarios

## Realtime

Realtime support is implemented through a dedicated Reverb service.

Used for:

- ticket updates
- ticket conversation updates
- user updates
- user deletion events
- forced logout after session invalidation

## Security

- access token is stored through the app token storage abstraction
- production requests use default TLS validation
- insecure localhost trust can be enabled only for debug local development
- forced unauthorized responses invalidate the current app session
