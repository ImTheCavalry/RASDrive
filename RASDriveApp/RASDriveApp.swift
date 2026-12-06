import SwiftUI

@main struct RASDriveApp: App {
  @StateObject private var config = Configuration()
  var body: some Scene { WindowGroup { DashboardView().environmentObject(config) } }
}

struct DashboardView: View {
  @EnvironmentObject var config: Configuration
  @State private var summary: Summary?
  @State private var error: String?
  @State private var loading = false
  var body: some View {
    NavigationStack {
      ScrollView {
        VStack(alignment: .leading, spacing: 18) {
          HStack {
            VStack(alignment: .leading) { Text("RAS DRIVE").font(.caption.weight(.bold)).tracking(3).foregroundStyle(Color.red); Text(summary?.farm ?? "VAR").font(.system(size: 40, weight: .bold, design: .rounded)) }
            Spacer(); StatusBadge(summary: summary)
          }
          if let summary {
            MetricsCard(summary: summary)
            Text("Agents principaux").font(.title2.bold())
            ForEach((summary.agents ?? []).filter(\.primary)) { AgentRow(agent: $0) }
          }
          if let error { Label(error, systemImage: "exclamationmark.triangle.fill").foregroundStyle(.orange).font(.footnote) }
          VStack(alignment: .leading, spacing: 10) {
            Text("Endpoint").font(.headline)
            TextField("http://…", text: $config.endpoint).textFieldStyle(.roundedBorder)
            Button { Task { await refresh() } } label: { Label(loading ? "Actualisation…" : "Actualiser", systemImage: "arrow.clockwise") }.buttonStyle(.borderedProminent).tint(Color.red)
          }
        }.padding()
      }.background(Color.black.ignoresSafeArea()).foregroundStyle(.white).navigationTitle("Overview").task { await refresh() }
    }
  }
  func refresh() async { loading = true; defer { loading = false }; do { summary = try await GatewayClient(config: config).summary(); error = nil } catch let caught { self.error = caught.localizedDescription } }
}

struct StatusBadge: View { let summary: Summary?; var body: some View { Text(summary?.farmHealth?.uppercased() ?? "DEMO").font(.caption.bold()).padding(.horizontal, 12).padding(.vertical, 7).background((summary?.farmHealth == "warning" ? Color.orange : Color.green).opacity(0.18)).foregroundStyle(summary?.farmHealth == "warning" ? .orange : .green).clipShape(Capsule()) } }
struct MetricsCard: View { let summary: Summary; var body: some View { HStack { Metric(label: "AGENTS", value: "\(summary.agentCounts?.ok ?? 0)/\(summary.agentCounts?.total ?? 0)"); Metric(label: "SESSIONS", value: "\(summary.sessions?.total ?? 0)"); Metric(label: "ALERTS", value: "\(summary.alerts?.warning ?? 0)") }.padding().background(Color(red: 0.08, green: 0.09, blue: 0.11)).clipShape(RoundedRectangle(cornerRadius: 18)) } }
struct Metric: View { let label: String; let value: String; var body: some View { VStack(alignment: .leading) { Text(label).font(.caption2).foregroundStyle(.gray); Text(value).font(.title.bold()) }.frame(maxWidth: .infinity, alignment: .leading) } }
struct AgentRow: View { let agent: Agent; var body: some View { HStack { Circle().fill(agent.status == "ok" ? Color.green : Color.orange).frame(width: 9, height: 9); VStack(alignment: .leading) { Text(agent.name).font(.headline); Text(agent.type + " · " + (agent.version ?? "Version inconnue")).font(.caption).foregroundStyle(.gray) }; Spacer(); if let cpu = agent.cpu { Text("CPU \(cpu, specifier: "%.0f")%").font(.caption.monospaced()) } }.padding(.vertical, 5) } }
