# Contributing to Spatial OS Swift SDK

Thank you for considering contributing to Spatial OS! It's people like you that make Spatial OS such a great tool for the community.

## Code of Conduct

This project and everyone participating in it is governed by the [Spatial OS Code of Conduct](CODE_OF_CONDUCT.md). By participating, you are expected to uphold this code.

## How Can I Contribute?

### Reporting Bugs

Bugs are tracked as GitHub issues. When creating a bug report, please include:

- A clear description of the issue
- Steps to reproduce the bug
- Any relevant logs or screenshots
- Your environment details (iOS version, Xcode version, Swift version)

### Suggesting Enhancements

Enhancements are also tracked as GitHub issues. Please provide:

- A clear title and description
- The use case for the enhancement
- Any technical implementation ideas

### Pull Requests

1. Fork the repo and create your branch from `main`
2. If you've added code that should be tested, add tests
3. If you've changed APIs, update the documentation
4. Ensure all tests pass (`swift test`)
5. Issue that pull request!

## Development Setup

```bash
# Clone the repo
git clone https://github.com/spatial-os/spatial-os-swift.git
cd spatial-os-swift

# Open in Xcode
open Package.swift

# Build
swift build

# Run tests
swift test
```

### Project Structure

```
Sources/SpatialOS/
├── SpatialClient.swift       # Main API client
├── Models/                   # Data models (Anchor, Space, etc.)
├── Services/                 # API services
└── Calibration/              # ARKit calibration utilities

Tests/SpatialOSTests/         # Unit tests
```

## Style Guide

- Follow the [Swift API Design Guidelines](https://swift.org/documentation/api-design-guidelines/)
- Use SwiftLint for code linting
- Write documentation comments for public APIs
- Use Swift's modern concurrency (async/await)

## License

By contributing to Spatial OS, you agree that your contributions will be licensed under its [MIT License](LICENSE).
