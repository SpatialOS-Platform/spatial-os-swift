# 🍎 Spatial OS Swift SDK

[![License](https://img.shields.io/badge/License-MIT-green.svg)](https://opensource.org/licenses/MIT)
[![SPM](https://img.shields.io/badge/SPM-compatible-brightgreen.svg)](https://swift.org/package-manager/)

**Swift SDK for Spatial OS** - Build iOS AR applications with persistent spatial anchors.

## Features

- 📍 **Spatial Anchors** - Create and resolve world-locked content
- 🔄 **ARKit Integration** - Native iOS AR support
- 👥 **Real-time Presence** - Track users in shared spaces
- 🚀 **Swift Concurrency** - Modern async/await API

## Installation

### Swift Package Manager

Add to `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/spatial-os/spatial-os-swift.git", from: "1.0.0")
]
```

### CocoaPods

```ruby
pod 'SpatialOS', '~> 1.0'
```

## Quick Start

```swift
import SpatialOS
import ARKit

class ViewController: UIViewController, ARSessionDelegate {
    let client = SpatialClient(apiKey: "YOUR_API_KEY")
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        Task {
            try await client.login(email: "user@example.com", password: "password")
        }
    }
    
    func createAnchor(at transform: simd_float4x4) async throws {
        let position = Vector3(
            x: transform.columns.3.x,
            y: transform.columns.3.y,
            z: transform.columns.3.z
        )
        
        let anchor = try await client.createAnchor(
            spaceId: "my-space",
            anchorType: .gps,
            position: position,
            payload: "my-content"
        )
        print("Created anchor: \(anchor.anchorId)")
    }
}
```

## Classes

| Class | Description |
|-------|-------------|
| `SpatialClient` | Main API client |
| `SpatialAnchor` | Anchor data model |
| `SpatialPresence` | Real-time presence |
| `SpatialCalibrator` | ARKit calibration |

## Requirements

- iOS 15.0+
- Swift 5.7+
- Xcode 14+

## Support

If you find Spatial OS useful, consider supporting the project:

[![Ko-fi](https://img.shields.io/badge/Ko--fi-Support%20Us-ff5e5b?logo=ko-fi&logoColor=white)](https://ko-fi.com/nirmalbrj7)
[![GitHub Sponsors](https://img.shields.io/badge/GitHub-Sponsor-ea4aaa?logo=github&logoColor=white)](https://github.com/sponsors/nirmalbrj7)

## License

MIT License - see [LICENSE](LICENSE)
