import UIKit

/// A switch where only the moving pill applies glass blur effect.
/// Binary on/off state with smooth sliding animation.
final class GlassSwitch: UIControl {
    
    // MARK: - State
    
    var isOn: Bool = false {
        didSet {
            updatePillPosition(animated: true)
            sendActions(for: .valueChanged)
        }
    }
    
    // MARK: - UI Components
    
    private let trackView = UIView()
    private let pillView: UIView = {
        let view = UIView()
        
        // Blur effect
        let blur = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterial))
        blur.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        blur.alpha = 0.7
        blur.clipsToBounds = true
        view.addSubview(blur)
        
        // Inner glow
        let glow = CAGradientLayer()
        glow.colors = [
            UIColor.white.withAlphaComponent(0.5).cgColor,
            UIColor.white.withAlphaComponent(0.1).cgColor,
            UIColor.clear.cgColor
        ]
        glow.type = .radial
        glow.startPoint = CGPoint(x: 0.5, y: 0.5)
        glow.endPoint = CGPoint(x: 1.0, y: 1.0)
        view.layer.addSublayer(glow)
        glow.name = "glow"
        
        // Specular
        let specular = CAGradientLayer()
        specular.colors = [
            UIColor.white.withAlphaComponent(0.8).cgColor,
            UIColor.clear.cgColor
        ]
        specular.type = .radial
        specular.startPoint = CGPoint(x: 0.3, y: 0.3)
        specular.endPoint = CGPoint(x: 1.0, y: 1.0)
        view.layer.addSublayer(specular)
        specular.name = "specular"
        
        // Shadow
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.2
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.shadowRadius = 4
        
        // Border
        view.layer.borderColor = UIColor.white.withAlphaComponent(0.3).cgColor
        view.layer.borderWidth = 1.0
        view.layer.masksToBounds = false
        
        return view
    }()
    
    private let feedbackGenerator = UIImpactFeedbackGenerator(style: .light)
    
    // MARK: - Init
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    private func setupUI() {
        // Track
        trackView.backgroundColor = UIColor.tertiarySystemFill.withAlphaComponent(0.6)
        trackView.isUserInteractionEnabled = false
        addSubview(trackView)
        
        // Pill
        addSubview(pillView)
        
        // Gestures
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap))
        addGestureRecognizer(tap)
        
        feedbackGenerator.prepare()
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        let trackHeight = bounds.height
        trackView.frame = bounds
        trackView.layer.cornerRadius = trackHeight / 2
        
        let pillSize = trackHeight - 4
        pillView.frame = CGRect(x: 2, y: 2, width: pillSize, height: pillSize)
        pillView.layer.cornerRadius = pillSize / 2
        
        // Update sublayers
        if let layers = pillView.layer.sublayers {
            for layer in layers {
                if layer.name == "glow" || layer.name == "specular" {
                    layer.frame = pillView.bounds
                    layer.cornerRadius = pillSize / 2
                }
            }
        }
        
        if let blur = pillView.subviews.first as? UIVisualEffectView {
            blur.frame = pillView.bounds
            blur.layer.cornerRadius = pillSize / 2
        }
        
        updatePillPosition(animated: false)
        updateTrackColor(animated: false)
    }
    
    @objc private func handleTap() {
        isOn.toggle()
        feedbackGenerator.impactOccurred()
        
        // Bounce animation
        UIView.animate(withDuration: 0.1, animations: {
            self.pillView.transform = CGAffineTransform(scaleX: 1.1, y: 0.9)
        }) { _ in
            UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.6, initialSpringVelocity: 0.5) {
                self.pillView.transform = .identity
            }
        }
    }
    
    private func updatePillPosition(animated: Bool) {
        let pillSize = bounds.height - 4
        let targetX: CGFloat = isOn ? (bounds.width - pillSize - 2) : 2
        
        let animations = {
            self.pillView.frame.origin.x = targetX
        }
        
        if animated {
            UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5, options: [.curveEaseInOut]) {
                animations()
            }
        } else {
            animations()
        }
        
        updateTrackColor(animated: animated)
    }
    
    private func updateTrackColor(animated: Bool) {
        let targetColor = isOn
            ? UIColor.systemBlue.withAlphaComponent(0.6)
            : UIColor.tertiarySystemFill.withAlphaComponent(0.6)
        
        if animated {
            UIView.animate(withDuration: 0.3) {
                self.trackView.backgroundColor = targetColor
            }
        } else {
            trackView.backgroundColor = targetColor
        }
    }
}
