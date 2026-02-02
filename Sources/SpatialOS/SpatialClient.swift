import Foundation

/// Spatial OS Swift SDK
/// Main client for connecting to Spatial OS backend
@available(iOS 16.0, macOS 13.0, visionOS 1.0, *)
public class SpatialOS: ObservableObject {
    
    private let baseURL: String
    private var token: String?
    private var webSocketTask: URLSessionWebSocketTask?
    private let session: URLSession
    
    @Published public var isAuthenticated: Bool = false
    @Published public var currentUser: User?
    @Published public var connectedSpaceId: String?
    
    public var onEvent: ((RealtimeEvent) -> Void)?
    
    public init(baseURL: String) {
        self.baseURL = baseURL
        self.session = URLSession.shared
        Task { await restoreToken() }
    }
    
    // MARK: - Authentication
    
    public func login(email: String, password: String) async throws -> AuthResult {
        let body: [String: Any] = ["email": email, "password": password]
        let result: AuthResult = try await post("/auth/login", body: body)
        
        if let token = result.token {
            await saveToken(token)
            self.token = token
            await MainActor.run { self.isAuthenticated = true }
        }
        return result
    }
    
    public func register(email: String, password: String, displayName: String? = nil) async throws -> AuthResult {
        var body: [String: Any] = ["email": email, "password": password]
        if let displayName = displayName {
            body["display_name"] = displayName
        }
        return try await post("/auth/register", body: body)
    }
    
    public func me() async throws -> User {
        let user: User = try await get("/auth/me")
        await MainActor.run { self.currentUser = user }
        return user
    }
    
    public func logout() async {
        token = nil
        UserDefaults.standard.removeObject(forKey: "spatial_os_token")
        disconnect()
        await MainActor.run {
            self.isAuthenticated = false
            self.currentUser = nil
        }
    }
    
    // MARK: - Anchors
    
    public func listAnchors(spaceId: String? = nil) async throws -> [Anchor] {
        let path = spaceId != nil ? "/spatial/anchors?space_id=\(spaceId!)" : "/spatial/anchors"
        let response: AnchorsResponse = try await get(path)
        return response.anchors
    }
    
    public func getAnchor(id: String) async throws -> Anchor {
        return try await get("/spatial/anchor/\(id)")
    }
    
    public func createAnchor(_ request: CreateAnchorRequest) async throws -> CreateAnchorResponse {
        return try await post("/spatial/anchor", body: request.dictionary)
    }
    
    public func updateAnchor(id: String, data: UpdateAnchorRequest) async throws -> Anchor {
        return try await patch("/spatial/anchor/\(id)", body: data.dictionary)
    }
    
    public func deleteAnchor(id: String) async throws {
        try await delete("/spatial/anchor/\(id)")
    }
    
    public func nearbyAnchors(lat: Double, lon: Double, radius: Int? = nil) async throws -> [Anchor] {
        var path = "/spatial/nearby?lat=\(lat)&lon=\(lon)"
        if let radius = radius { path += "&radius=\(radius)" }
        let response: AnchorsResponse = try await get(path)
        return response.anchors
    }
    
    // MARK: - Spaces
    
    public func listSpaces() async throws -> [Space] {
        let response: SpacesResponse = try await get("/spatial/spaces")
        return response.spaces
    }
    
    public func getSpace(id: String) async throws -> Space {
        return try await get("/spatial/space/\(id)")
    }
    
    public func createSpace(_ request: CreateSpaceRequest) async throws -> CreateSpaceResponse {
        return try await post("/spatial/space", body: request.dictionary)
    }
    
    public func updateSpace(id: String, data: UpdateSpaceRequest) async throws -> Space {
        return try await patch("/spatial/space/\(id)", body: data.dictionary)
    }
    
    public func deleteSpace(id: String) async throws {
        try await delete("/spatial/space/\(id)")
    }
    
    public func getHierarchy(spaceId: String) async throws -> SpaceHierarchy {
        return try await get("/spatial/hierarchy/\(spaceId)")
    }
    
    // MARK: - Realtime
    
    public func connect(spaceId: String) {
        disconnect()
        
        let wsURL = baseURL.replacingOccurrences(of: "http", with: "ws")
        guard let url = URL(string: "\(wsURL)/realtime/\(spaceId)") else { return }
        
        webSocketTask = session.webSocketTask(with: url)
        webSocketTask?.resume()
        
        Task { await MainActor.run { self.connectedSpaceId = spaceId } }
        
        // Send auth
        if let token = token {
            let authMessage = ["type": "auth", "token": token]
            if let data = try? JSONSerialization.data(withJSONObject: authMessage) {
                webSocketTask?.send(.string(String(data: data, encoding: .utf8)!)) { _ in }
            }
        }
        
        listenForMessages()
        onEvent?(.connected(spaceId: spaceId))
    }
    
    public func disconnect() {
        webSocketTask?.cancel(with: .goingAway, reason: nil)
        webSocketTask = nil
        Task { await MainActor.run { self.connectedSpaceId = nil } }
        onEvent?(.disconnected)
    }
    
    public func broadcastPosition(x: Double, y: Double, z: Double) {
        let message: [String: Any] = [
            "type": "position_update",
            "data": ["x": x, "y": y, "z": z, "timestamp": ISO8601DateFormatter().string(from: Date())]
        ]
        send(message)
    }
    
    private func send(_ message: [String: Any]) {
        guard let data = try? JSONSerialization.data(withJSONObject: message),
              let string = String(data: data, encoding: .utf8) else { return }
        webSocketTask?.send(.string(string)) { _ in }
    }
    
    private func listenForMessages() {
        webSocketTask?.receive { [weak self] result in
            switch result {
            case .success(let message):
                if case .string(let text) = message,
                   let data = text.data(using: .utf8),
                   let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                    self?.handleMessage(json)
                }
                self?.listenForMessages()
            case .failure:
                self?.onEvent?(.disconnected)
            }
        }
    }
    
    private func handleMessage(_ json: [String: Any]) {
        guard let type = json["type"] as? String else { return }
        
        switch type {
        case "anchor_created":
            if let data = json["data"] as? [String: Any],
               let anchor = try? Anchor(from: data) {
                onEvent?(.anchorCreated(anchor))
            }
        case "anchor_updated":
            if let data = json["data"] as? [String: Any],
               let anchor = try? Anchor(from: data) {
                onEvent?(.anchorUpdated(anchor))
            }
        case "anchor_deleted":
            if let data = json["data"] as? [String: Any],
               let anchorId = data["anchor_id"] as? String {
                onEvent?(.anchorDeleted(anchorId))
            }
        case "user_joined":
            if let userId = json["user_id"] as? String {
                onEvent?(.userJoined(userId))
            }
        case "user_left":
            if let userId = json["user_id"] as? String {
                onEvent?(.userLeft(userId))
            }
        default:
            break
        }
    }
    
    // MARK: - HTTP Helpers
    
    private func get<T: Decodable>(_ path: String) async throws -> T {
        var request = URLRequest(url: URL(string: "\(baseURL)\(path)")!)
        request.httpMethod = "GET"
        addHeaders(&request)
        
        let (data, _) = try await session.data(for: request)
        return try JSONDecoder().decode(T.self, from: data)
    }
    
    private func post<T: Decodable>(_ path: String, body: [String: Any]) async throws -> T {
        var request = URLRequest(url: URL(string: "\(baseURL)\(path)")!)
        request.httpMethod = "POST"
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        addHeaders(&request)
        
        let (data, _) = try await session.data(for: request)
        return try JSONDecoder().decode(T.self, from: data)
    }
    
    private func patch<T: Decodable>(_ path: String, body: [String: Any]) async throws -> T {
        var request = URLRequest(url: URL(string: "\(baseURL)\(path)")!)
        request.httpMethod = "PATCH"
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        addHeaders(&request)
        
        let (data, _) = try await session.data(for: request)
        return try JSONDecoder().decode(T.self, from: data)
    }
    
    private func delete(_ path: String) async throws {
        var request = URLRequest(url: URL(string: "\(baseURL)\(path)")!)
        request.httpMethod = "DELETE"
        addHeaders(&request)
        
        _ = try await session.data(for: request)
    }
    
    private func addHeaders(_ request: inout URLRequest) {
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token = token {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
    }
    
    // MARK: - Token Storage
    
    private func saveToken(_ token: String) async {
        self.token = token
        UserDefaults.standard.set(token, forKey: "spatial_os_token")
    }
    
    private func restoreToken() async {
        if let token = UserDefaults.standard.string(forKey: "spatial_os_token") {
            self.token = token
            await MainActor.run { self.isAuthenticated = true }
        }
    }
}
