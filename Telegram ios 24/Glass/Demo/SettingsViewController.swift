import UIKit

final class SettingsViewController: UIViewController {
    
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupSettings()
    }
    
    private func setupUI() {
        view.backgroundColor = .secondarySystemBackground
        
        scrollView.frame = view.bounds
        scrollView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        scrollView.contentInset = UIEdgeInsets(top: 60, left: 0, bottom: 120, right: 0)
        scrollView.scrollIndicatorInsets = scrollView.contentInset
        view.addSubview(scrollView)
        
        scrollView.addSubview(contentView)
    }
    
    private func setupSettings() {
        let settings: [(String, String, Bool)] = [
            ("Notifications", "Receive push notifications", true),
            ("Auto-Download Media", "Download photos automatically", false),
            ("Save to Gallery", "Save received media to gallery", true),
            ("Read Receipts", "Send read receipts", true),
            ("Typing Indicator", "Show typing status", true),
            ("Dark Mode", "Use dark theme", false),
            ("High Quality Media", "Upload in high quality", true),
            ("Data Saver", "Reduce data usage", false),
            ("Secret Chat Alerts", "Alert on secret chat", true),
            ("Location Sharing", "Share live location", false)
        ]
        
        var y: CGFloat = 20
        
        let headerLabel = UILabel(frame: CGRect(x: 20, y: y, width: view.bounds.width - 40, height: 40))
        headerLabel.text = "Settings"
        headerLabel.font = .systemFont(ofSize: 28, weight: .bold)
        headerLabel.textColor = .label
        contentView.addSubview(headerLabel)
        y += 60
        
        for (title, subtitle, defaultValue) in settings {
            let settingCell = createSettingCell(title: title, subtitle: subtitle, isOn: defaultValue, y: y)
            contentView.addSubview(settingCell)
            y += 80
        }
        
        y += 50
        contentView.frame = CGRect(x: 0, y: 0, width: view.bounds.width, height: y)
        scrollView.contentSize = contentView.frame.size
    }
    
    private func createSettingCell(title: String, subtitle: String, isOn: Bool, y: CGFloat) -> UIView {
        let cell = UIView(frame: CGRect(x: 10, y: y, width: view.bounds.width - 20, height: 70))
        cell.backgroundColor = .clear
        cell.layer.cornerRadius = 16
        cell.layer.cornerCurve = .continuous
        cell.clipsToBounds = false
        
        // Glass blur
        let blurEffect = UIBlurEffect(style: .systemUltraThinMaterial)
        let blurView = UIVisualEffectView(effect: blurEffect)
        blurView.frame = cell.bounds
        blurView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        blurView.alpha = 0.4
        blurView.layer.cornerRadius = 16
        blurView.clipsToBounds = true
        cell.addSubview(blurView)
        
        // Border
        cell.layer.borderColor = UIColor.separator.cgColor
        cell.layer.borderWidth = 0.5
        
        // 3D Glass Effect
        cell.layer.shadowColor = UIColor.black.cgColor
        cell.layer.shadowOpacity = 0.08
        cell.layer.shadowOffset = CGSize(width: 0, height: 2)
        cell.layer.shadowRadius = 6
        
        // Labels
        let titleLabel = UILabel(frame: CGRect(x: 15, y: 10, width: cell.bounds.width - 100, height: 24))
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        titleLabel.textColor = .label
        cell.addSubview(titleLabel)
        
        let subtitleLabel = UILabel(frame: CGRect(x: 15, y: 36, width: cell.bounds.width - 100, height: 18))
        subtitleLabel.text = subtitle
        subtitleLabel.font = .systemFont(ofSize: 14, weight: .regular)
        subtitleLabel.textColor = .secondaryLabel
        cell.addSubview(subtitleLabel)
        
        // Glass Switch
        let glassSwitch = GlassSwitch()
        glassSwitch.frame = CGRect(x: cell.bounds.width - 65, y: 20, width: 50, height: 30)
        glassSwitch.autoresizingMask = .flexibleLeftMargin
        glassSwitch.isOn = isOn
        glassSwitch.addTarget(self, action: #selector(switchValueChanged(_:)), for: .valueChanged)
        cell.addSubview(glassSwitch)
        
        return cell
    }
    
    @objc private func switchValueChanged(_ sender: GlassSwitch) {
        print("Switch toggled: \(sender.isOn)")
    }
}
