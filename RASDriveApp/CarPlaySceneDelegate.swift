import CarPlay

final class CarPlaySceneDelegate: UIResponder, CPTemplateApplicationSceneDelegate {
  private weak var interfaceController: CPInterfaceController?

  func templateApplicationScene(_ templateApplicationScene: CPTemplateApplicationScene, didConnect interfaceController: CPInterfaceController) {
    self.interfaceController = interfaceController
    interfaceController.setRootTemplate(loadingPage(), animated: false)
    Task { @MainActor in
      do {
        let summary = try await GatewayClient(config: Configuration()).summary()
        try? await interfaceController.setRootTemplate(overviewPage(summary: summary, controller: interfaceController), animated: true)
      } catch {
        try? await interfaceController.setRootTemplate(errorPage(), animated: true)
      }
    }
  }

  func templateApplicationScene(_ templateApplicationScene: CPTemplateApplicationScene, didDisconnectInterfaceController interfaceController: CPInterfaceController) { self.interfaceController = nil }
  private func loadingPage() -> CPListTemplate { CPListTemplate(title: "RAS DRIVE", sections: [CPListSection(items: [CPListItem(text: "Connexion…", detailText: "Lecture du gateway")])]) }
  private func errorPage() -> CPListTemplate { CPListTemplate(title: "RAS DRIVE", sections: [CPListSection(items: [CPListItem(text: "Gateway inaccessible", detailText: "Vérifier le réseau et le NAT")])]) }
  private func overviewPage(summary: Summary, controller: CPInterfaceController) -> CPListTemplate {
    let items = [
      navigationItem("Farm Health", "\(summary.farm) · \((summary.farmHealth ?? "unknown").uppercased())", healthPage(summary), controller),
      navigationItem("Sessions", "\(summary.sessions?.total ?? 0) total · \(summary.sessions?.disconnected ?? 0) disconnected", sessionsPage(summary), controller),
      navigationItem("Infrastructure", "Brokers \(summary.brokers?.ok ?? 0)/\(summary.brokers?.total ?? 0) · Gateways \(summary.gateways?.ok ?? 0)/\(summary.gateways?.total ?? 0)", infrastructurePage(summary), controller),
      navigationItem("Alerts", "\(summary.alerts?.warning ?? 0) warning · \(summary.alerts?.critical ?? 0) critical", alertsPage(summary), controller),
      navigationItem("Agents", "\(summary.agentCounts?.ok ?? 0) OK · \(summary.agentCounts?.warning ?? 0) warning", agentsPage(summary), controller)
    ]
    return CPListTemplate(title: "RAS DRIVE", sections: [CPListSection(items: items)])
  }
  private func navigationItem(_ title: String, _ detail: String, _ template: CPTemplate, _ controller: CPInterfaceController) -> CPListItem { let item = CPListItem(text: title, detailText: detail); item.handler = { _, completion in Task { @MainActor in try? await controller.pushTemplate(template, animated: true); completion() } }; return item }
  private func healthPage(_ summary: Summary) -> CPListTemplate { CPListTemplate(title: "FARM HEALTH", sections: [CPListSection(items: [CPListItem(text: summary.farm, detailText: (summary.farmHealth ?? "unknown").uppercased()), CPListItem(text: "Agents OK", detailText: "\(summary.agentCounts?.ok ?? 0) / \(summary.agentCounts?.total ?? 0)"), CPListItem(text: "Warning", detailText: "\(summary.agentCounts?.warning ?? 0)"), CPListItem(text: "Disabled", detailText: "\(summary.agentCounts?.disabled ?? 0)")])]) }
  private func sessionsPage(_ summary: Summary) -> CPListTemplate { CPListTemplate(title: "SESSIONS", sections: [CPListSection(items: [CPListItem(text: "Total", detailText: "\(summary.sessions?.total ?? 0)"), CPListItem(text: "Active", detailText: "\(summary.sessions?.active ?? 0)"), CPListItem(text: "Disconnected", detailText: "\(summary.sessions?.disconnected ?? 0)")])]) }
  private func infrastructurePage(_ summary: Summary) -> CPListTemplate { CPListTemplate(title: "INFRASTRUCTURE", sections: [CPListSection(items: [CPListItem(text: "Brokers", detailText: "\(summary.brokers?.ok ?? 0) / \(summary.brokers?.total ?? 0) OK"), CPListItem(text: "Gateways", detailText: "\(summary.gateways?.ok ?? 0) / \(summary.gateways?.total ?? 0) OK"), CPListItem(text: "RDSH hosts", detailText: "\(summary.hosts?.rdsh ?? 0)"), CPListItem(text: "AVD", detailText: summary.avdFeature ?? "unknown")])]) }
  private func alertsPage(_ summary: Summary) -> CPListTemplate { CPListTemplate(title: "ALERTS", sections: [CPListSection(items: [CPListItem(text: "Warning", detailText: "\(summary.alerts?.warning ?? 0)"), CPListItem(text: "Critical", detailText: "\(summary.alerts?.critical ?? 0)"), CPListItem(text: "Unknown", detailText: "\(summary.alerts?.unknown ?? 0)")])]) }
  private func agentsPage(_ summary: Summary) -> CPListTemplate { let items = (summary.agents ?? []).filter(\.primary).map { agent in CPListItem(text: agent.name, detailText: "\(agent.type) · \(agent.status ?? "unknown")" + (agent.cpu.map { " · CPU \(Int($0))%" } ?? "")) }; return CPListTemplate(title: "AGENTS", sections: [CPListSection(items: items.isEmpty ? [CPListItem(text: "No primary agents", detailText: "No data")] : items)]) }
}
