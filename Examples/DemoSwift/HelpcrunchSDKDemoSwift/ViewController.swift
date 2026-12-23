import UIKit
import HelpCrunchSDK

class ViewController: UIViewController {

    @IBOutlet weak var launchButton: UIButton!
    @IBOutlet weak var logoutButton: UIButton!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var sdkStateLabel: UILabel!

    private let actions = ["Sign in the test user", "Track an event", "Make the widget orange"]

    // MARK: - View methods

    override func viewDidLoad() {
        super.viewDidLoad()

        NotificationCenter.default.addObserver(self,
                                               selector: #selector(unreadChatsChanged),
                                               name: .HCNewUnreadChat,
                                               object: nil)
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(updateState),
                                               name: .HCStateChanged,
                                               object: nil)

        updateState()
    }

    // MARK: - HelpCrunch events

    @objc private func unreadChatsChanged(_ notification: Notification) {
        let unread = notification.userInfo?[HelpCrunch.unreadChatsKey] as? Int ?? 0

        launchButton.setTitle(unread > 0 ? "Launch chat (\(unread) unread)" : "Launch chat", for: .normal)
    }

    @objc private func updateState() {
        switch HelpCrunch.state {
        case .idle:
            sdkStateLabel.text = "Idle"
        case .loading:
            sdkStateLabel.text = "Loading"
        case .ready:
            sdkStateLabel.text = "Ready"
        case .error:
            // InvalidConfiguration: the organization or the app ID in AppDelegate is empty
            sdkStateLabel.text = HelpCrunch.lastError?.code.rawValue ?? "Error"
        case .contactBlocked:
            sdkStateLabel.text = "Contact is blocked"
        @unknown default:
            sdkStateLabel.text = "Unknown"
        }
    }

    // MARK: - IBActions

    @IBAction func buttonLaunchTouched(_ sender: UIButton) {
        Task {
            // No need to wait for the Ready state: the chat screen waits for the widget itself
            await HelpCrunch.openChat(from: self)
        }
    }

    @IBAction func buttonLogoutTouched(_ sender: UIButton) {
        sender.isEnabled = false

        run {
            defer { sender.isEnabled = true }

            try await HelpCrunch.logout()
        }
    }

    // MARK: - Actions

    private func signIn() {
        run { try await HelpCrunch.userAuth(AppDelegate.testUser) }
    }

    private func trackEvent() {
        run { try await HelpCrunch.trackEvent("demo_event", data: ["screen": "main", "items": [1, 2]]) }
    }

    private func setWidgetColor() {
        HelpCrunch.setWidgetColor(UIColor(red: 0.90, green: 0.51, blue: 0.15, alpha: 1.0))
    }

    /// Runs an SDK call and shows why it failed.
    private func run(_ call: @escaping @MainActor () async throws -> Void) {
        Task { @MainActor in
            do {
                try await call()
            } catch {
                let alert = UIAlertController(title: "HelpCrunch",
                                              message: error.localizedDescription,
                                              preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: "OK", style: .default))
                present(alert, animated: true)
            }
        }
    }
}

extension ViewController: UITableViewDelegate, UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return actions.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let identifier = "actionCell"
        let cell = tableView.dequeueReusableCell(withIdentifier: identifier)
            ?? UITableViewCell(style: .default, reuseIdentifier: identifier)

        cell.textLabel?.text = actions[indexPath.row]

        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)

        switch indexPath.row {
        case 0:
            signIn()
        case 1:
            trackEvent()
        default:
            setWidgetColor()
        }
    }
}
