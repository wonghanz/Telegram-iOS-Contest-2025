import UIKit

/// Popup attach menu with glass buttons
final class AttachMenuView: UIView {
    
    private let containerView = UIView()
    private let buttonsStackView = UIStackView()
    
    var onDismiss: (() -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    private func setupUI() {
        backgroundColor = UIColor.black.withAlphaComponent(0)
        
        // Backdrop blur
        let backdrop = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))
        backdrop.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        backdrop.frame = bounds
        backdrop.alpha = 0
        addSubview(backdrop)
        
        // Tap to dismiss
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissMenu))
        backdrop.addGestureRecognizer(tapGesture)
        
        // Container
        containerView.backgroundColor = .clear
        addSubview(containerView)
        
        // Stack view for buttons
        buttonsStackView.axis = .vertical
        buttonsStackView.spacing = 12
        buttonsStackView.alignment = .center
        containerView.addSubview(buttonsStackView)
        
        // Create buttons
        let buttonConfigs: [(String, String)] = [
            ("photo", "Photo or Video"),
            ("doc", "File"),
            ("location", "Location"),
            ("person.crop.circle", "Contact"),
            ("chart.bar", "Poll")
        ]
        
        for (icon, title) in buttonConfigs {
            let button = createAttachButton(icon: icon, title: title)
            buttonsStackView.addArrangedSubview(button)
        }
        
        // Animate in
        UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseOut) {
            backdrop.alpha = 1.0
        }
    }
    
    private func createAttachButton(icon: String, title: String) -> UIView {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        
        // Glass button
        let button = GlassButton(icon: UIImage(systemName: icon))
        button.frame = CGRect(x: 0, y: 0, width: 56, height: 56)
        button.addTarget(self, action: #selector(buttonTapped(_:)), for: .touchUpInside)
        container.addSubview(button)
        
        // Label
        let label = UILabel()
        label.text = title
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.textColor = .white
        label.textAlignment = .center
        label.frame = CGRect(x: -20, y: 60, width: 96, height: 20)
        container.addSubview(label)
        
        container.widthAnchor.constraint(equalToConstant: 96).isActive = true
        container.heightAnchor.constraint(equalToConstant: 85).isActive = true
        
        return container
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        let containerHeight: CGFloat = 400
        containerView.frame = CGRect(
            x: 0,
            y: bounds.height - containerHeight,
            width: bounds.width,
            height: containerHeight
        )
        
        buttonsStackView.frame = CGRect(
            x: 20,
            y: 40,
            width: containerView.bounds.width - 40,
            height: containerHeight - 80
        )
    }
    
    @objc private func buttonTapped(_ sender: GlassButton) {
        print("Attach button tapped")
        dismissMenu()
    }
    
    @objc private func dismissMenu() {
        UIView.animate(withDuration: 0.25, animations: {
            self.alpha = 0
        }) { _ in
            self.removeFromSuperview()
            self.onDismiss?()
        }
    }
    
    func show(in view: UIView) {
        frame = view.bounds
        autoresizingMask = [.flexibleWidth, .flexibleHeight]
        alpha = 0
        view.addSubview(self)
        
        UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseOut) {
            self.alpha = 1.0
        }
    }
}
