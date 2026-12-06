import Foundation
import Combine

struct LocalConfig: Codable { var endpoint: String; var apiKey: String }
struct Health: Codable { let schemaVersion: Int; let gatewayVersion: String; let mode: String; let gateway: String; let rasReachable: Bool; let collectionStatus: String; let stale: Bool; let collectedAt: String; let startedAt: String }
struct Counts: Codable { let total: Int?; let ok: Int?; let warning: Int?; let critical: Int?; let disabled: Int?; let unknown: Int? }
struct Pools: Codable { let rdsh: Int?; let vdi: Int?; let avd: Int? }
struct Hosts: Codable { let rdsh: Int?; let vdi: Int?; let avd: Int? }
struct Sessions: Codable { let total: Int?; let active: Int?; let disconnected: Int?; let idle: Int?; let other: Int?; let byState: [String:Int]? }
struct Alerts: Codable { let critical: Int?; let warning: Int?; let unknown: Int? }
struct Agent: Codable, Identifiable { var id: String { name }; let type: String; let name: String; let siteId: Int?; let enabled: Bool?; let agentState: String?; let status: String?; let primary: Bool; let cpu: Double?; let memory: Double?; let version: String?; let uptime: String? }
struct Summary: Codable { let schemaVersion: Int; let mode: String; let collectedAt: String; let farm: String; let rasReachable: Bool; let collectionStatus: String; let farmHealth: String?; let sites: Int?; let pools: Pools?; let hosts: Hosts?; let brokers: Counts?; let gateways: Counts?; let sessions: Sessions?; let alerts: Alerts?; let agentCounts: Counts?; let agents: [Agent]?; let avdFeature: String?; let unavailable: [String]?; let ageSeconds: Int?; let stale: Bool? }
struct HistorySample: Codable, Identifiable { var id: String { timestamp }; let timestamp: String; let total: Int?; let active: Int?; let disconnected: Int? }
struct History: Codable { let schemaVersion: Int; let mode: String; let samples: [HistorySample] }

enum APIError: Error, LocalizedError { case invalidURL, server(Int), decoding(Error), offline
  var errorDescription: String? { switch self { case .invalidURL: return "Endpoint invalide"; case .server(let code): return "Réponse HTTP \(code)"; case .decoding: return "Réponse JSON invalide"; case .offline: return "Gateway inaccessible" } }
}

final class Configuration: ObservableObject {
  @Published var endpoint: String { didSet { UserDefaults.standard.set(endpoint, forKey: "endpoint") } }
  let apiKey: String
  init() { let url = Bundle.main.url(forResource: "Config.local", withExtension: "json"); let local = url.flatMap { try? Data(contentsOf: $0) }.flatMap { try? JSONDecoder().decode(LocalConfig.self, from: $0) }; let stored = UserDefaults.standard.string(forKey: "endpoint"); endpoint = (stored == "http://192.168.1.117:18764" ? nil : stored) ?? local?.endpoint ?? "http://lab.rasinsider.com:18764"; apiKey = local?.apiKey ?? "" }
}

final class GatewayClient {
  private let config: Configuration
  init(config: Configuration) { self.config = config }
  private func get<T: Decodable>(_ path: String, as type: T.Type) async throws -> T {
    guard let url = URL(string: config.endpoint.trimmingCharacters(in: .whitespacesAndNewlines).trimmingCharacters(in: CharacterSet(charactersIn: "/")) + path) else { throw APIError.invalidURL }
    var request = URLRequest(url: url); request.setValue("Bearer \(config.apiKey)", forHTTPHeaderField: "Authorization"); request.timeoutInterval = 8
    do { let (data, response) = try await URLSession.shared.data(for: request); guard let http = response as? HTTPURLResponse else { throw APIError.offline }; guard (200..<300).contains(http.statusCode) else { throw APIError.server(http.statusCode) }; do { return try JSONDecoder().decode(T.self, from: data) } catch { throw APIError.decoding(error) } } catch let e as APIError { throw e } catch { throw APIError.offline }
  }
  func summary() async throws -> Summary { try await get("/api/v1/summary", as: Summary.self) }
  func history() async throws -> History { try await get("/api/v1/history", as: History.self) }
}
