import Foundation

// MARK: - User

public struct User: Codable, Identifiable {
    public let id: String
    public let email: String?
    public let displayName: String?
    public let role: String?
    
    enum CodingKeys: String, CodingKey {
        case id = "principal_id"
        case email
        case displayName = "display_name"
        case role
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decodeIfPresent(String.self, forKey: .id) ?? 
                  (try? container.decode(String.self, forKey: .id)) ?? ""
        self.email = try container.decodeIfPresent(String.self, forKey: .email)
        self.displayName = try container.decodeIfPresent(String.self, forKey: .displayName)
        self.role = try container.decodeIfPresent(String.self, forKey: .role)
    }
}

public struct AuthResult: Codable {
    public let token: String?
    public let role: String?
    public let principalId: String?
    public let message: String?
    
    enum CodingKeys: String, CodingKey {
        case token, role, message
        case principalId = "principal_id"
    }
}

// MARK: - Anchor

public struct Anchor: Codable, Identifiable {
    public let id: String
    public let spaceId: String
    public let type: String
    public let position: SIMD3<Float>
    public let rotation: simd_quatf
    public let payload: [String: AnyCodable]?
    public let h3Index: String?
    public let version: Int?
    
    enum CodingKeys: String, CodingKey {
        case id = "anchor_id"
        case spaceId = "space_id"
        case type
        case px, py, pz, qx, qy, qz, qw
        case payload
        case h3Index = "h3_index"
        case version
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.spaceId = try container.decode(String.self, forKey: .spaceId)
        self.type = try container.decode(String.self, forKey: .type)
        
        let px = try container.decodeIfPresent(Float.self, forKey: .px) ?? 0
        let py = try container.decodeIfPresent(Float.self, forKey: .py) ?? 0
        let pz = try container.decodeIfPresent(Float.self, forKey: .pz) ?? 0
        self.position = SIMD3(px, py, pz)
        
        let qx = try container.decodeIfPresent(Float.self, forKey: .qx) ?? 0
        let qy = try container.decodeIfPresent(Float.self, forKey: .qy) ?? 0
        let qz = try container.decodeIfPresent(Float.self, forKey: .qz) ?? 0
        let qw = try container.decodeIfPresent(Float.self, forKey: .qw) ?? 1
        self.rotation = simd_quatf(ix: qx, iy: qy, iz: qz, r: qw)
        
        self.payload = try container.decodeIfPresent([String: AnyCodable].self, forKey: .payload)
        self.h3Index = try container.decodeIfPresent(String.self, forKey: .h3Index)
        self.version = try container.decodeIfPresent(Int.self, forKey: .version)
    }
    
    public init(from dict: [String: Any]) throws {
        guard let id = dict["anchor_id"] as? String,
              let spaceId = dict["space_id"] as? String,
              let type = dict["type"] as? String else {
            throw NSError(domain: "SpatialOS", code: 1, userInfo: [NSLocalizedDescriptionKey: "Invalid anchor data"])
        }
        
        self.id = id
        self.spaceId = spaceId
        self.type = type
        
        let px = (dict["px"] as? NSNumber)?.floatValue ?? 0
        let py = (dict["py"] as? NSNumber)?.floatValue ?? 0
        let pz = (dict["pz"] as? NSNumber)?.floatValue ?? 0
        self.position = SIMD3(px, py, pz)
        
        let qx = (dict["qx"] as? NSNumber)?.floatValue ?? 0
        let qy = (dict["qy"] as? NSNumber)?.floatValue ?? 0
        let qz = (dict["qz"] as? NSNumber)?.floatValue ?? 0
        let qw = (dict["qw"] as? NSNumber)?.floatValue ?? 1
        self.rotation = simd_quatf(ix: qx, iy: qy, iz: qz, r: qw)
        
        self.payload = nil
        self.h3Index = dict["h3_index"] as? String
        self.version = dict["version"] as? Int
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(spaceId, forKey: .spaceId)
        try container.encode(type, forKey: .type)
        try container.encode(position.x, forKey: .px)
        try container.encode(position.y, forKey: .py)
        try container.encode(position.z, forKey: .pz)
        try container.encode(rotation.imag.x, forKey: .qx)
        try container.encode(rotation.imag.y, forKey: .qy)
        try container.encode(rotation.imag.z, forKey: .qz)
        try container.encode(rotation.real, forKey: .qw)
    }
}

public struct AnchorsResponse: Codable {
    public let anchors: [Anchor]
}

public struct CreateAnchorRequest {
    public let spaceId: String
    public let type: String
    public let position: SIMD3<Float>
    public let rotation: simd_quatf
    public let payload: [String: Any]?
    
    public init(spaceId: String, type: String, position: SIMD3<Float> = .zero, 
                rotation: simd_quatf = simd_quatf(ix: 0, iy: 0, iz: 0, r: 1),
                payload: [String: Any]? = nil) {
        self.spaceId = spaceId
        self.type = type
        self.position = position
        self.rotation = rotation
        self.payload = payload
    }
    
    var dictionary: [String: Any] {
        var dict: [String: Any] = [
            "space_id": spaceId,
            "type": type,
            "px": position.x, "py": position.y, "pz": position.z,
            "qx": rotation.imag.x, "qy": rotation.imag.y, "qz": rotation.imag.z, "qw": rotation.real
        ]
        if let payload = payload { dict["payload"] = payload }
        return dict
    }
}

public struct UpdateAnchorRequest {
    public var position: SIMD3<Float>?
    public var rotation: simd_quatf?
    public var payload: [String: Any]?
    
    public init() {}
    
    var dictionary: [String: Any] {
        var dict: [String: Any] = [:]
        if let p = position {
            dict["px"] = p.x; dict["py"] = p.y; dict["pz"] = p.z
        }
        if let r = rotation {
            dict["qx"] = r.imag.x; dict["qy"] = r.imag.y; dict["qz"] = r.imag.z; dict["qw"] = r.real
        }
        if let payload = payload { dict["payload"] = payload }
        return dict
    }
}

public struct CreateAnchorResponse: Codable {
    public let anchorId: String
    
    enum CodingKeys: String, CodingKey {
        case anchorId = "anchor_id"
    }
}

// MARK: - Space

public struct Space: Codable, Identifiable {
    public let id: String
    public let name: String
    public let ownerId: String?
    public let parentSpaceId: String?
    public let h3Index: String?
    public let originLat: Double?
    public let originLon: Double?
    
    enum CodingKeys: String, CodingKey {
        case id = "space_id"
        case name
        case ownerId = "owner_id"
        case parentSpaceId = "parent_space_id"
        case h3Index = "h3_index"
        case originLat = "origin_lat"
        case originLon = "origin_lon"
    }
}

public struct SpacesResponse: Codable {
    public let spaces: [Space]
}

public struct CreateSpaceRequest {
    public let name: String
    public let originLat: Double?
    public let originLon: Double?
    public let parentSpaceId: String?
    
    public init(name: String, originLat: Double? = nil, originLon: Double? = nil, parentSpaceId: String? = nil) {
        self.name = name
        self.originLat = originLat
        self.originLon = originLon
        self.parentSpaceId = parentSpaceId
    }
    
    var dictionary: [String: Any] {
        var dict: [String: Any] = ["name": name]
        if let lat = originLat { dict["origin_lat"] = lat }
        if let lon = originLon { dict["origin_lon"] = lon }
        if let parent = parentSpaceId { dict["parent_space_id"] = parent }
        return dict
    }
}

public struct UpdateSpaceRequest {
    public var name: String?
    public var originLat: Double?
    public var originLon: Double?
    
    public init() {}
    
    var dictionary: [String: Any] {
        var dict: [String: Any] = [:]
        if let name = name { dict["name"] = name }
        if let lat = originLat { dict["origin_lat"] = lat }
        if let lon = originLon { dict["origin_lon"] = lon }
        return dict
    }
}

public struct CreateSpaceResponse: Codable {
    public let spaceId: String
    
    enum CodingKeys: String, CodingKey {
        case spaceId = "space_id"
    }
}

public struct SpaceHierarchy: Codable {
    public let space: Space
    public let children: [Space]
    public let anchorCount: Int
    
    enum CodingKeys: String, CodingKey {
        case space, children
        case anchorCount = "anchor_count"
    }
}

// MARK: - AnyCodable Helper

public struct AnyCodable: Codable {
    public let value: Any
    
    public init(_ value: Any) { self.value = value }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let int = try? container.decode(Int.self) { value = int }
        else if let double = try? container.decode(Double.self) { value = double }
        else if let string = try? container.decode(String.self) { value = string }
        else if let bool = try? container.decode(Bool.self) { value = bool }
        else { value = NSNull() }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch value {
        case let int as Int: try container.encode(int)
        case let double as Double: try container.encode(double)
        case let string as String: try container.encode(string)
        case let bool as Bool: try container.encode(bool)
        default: try container.encodeNil()
        }
    }
}
