import UIKit

/// A button with a liquid glass appearance.
/// Features:
/// - Background blur only within the button shape.
/// - Scale and bounce animations on touch.
/// - Specular highlight.
final class GlassButton: UIControl {
    
    // MARK: - Visual Components
    
    private let containerView = UIView()
    private let blurView: UIVisualEffectView = {
        let effect = UIBlurEffect(style: .systemUltraThinMaterialLight)
        return UIVisualEffectView(effect: effect)
    }()
    
    private let specularLayer = CAGradientLayer()
    private let iconImageView = UIImageView()
    
    // Tap highlight layer
    private let highlightLayer = CALayer()
    
    // MARK: - Properties
    
    override var isHighlighted: Bool {
        didSet {
            animateSelection(isHighlighted)
            if isHighlighted {
                showTapHighlight()
            }
        }
    }
    
    // MARK: - Init
    
    init(icon: UIImage?) {
        super.init(frame: .zero)
        setupUI()
        iconImageView.image = icon?.withRenderingMode(.alwaysTemplate)
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    private func setupUI() {
        backgroundColor = .clear
        
        // 1. Container for blur and shape
        containerView.isUserInteractionEnabled = false // Pass touches to control
        containerView.clipsToBounds = true
        containerView.layer.cornerCurve = .continuous
        addSubview(containerView)
        
        // 2. Blur
        blurView.alpha = 0.5 // More transparent
        containerView.addSubview(blurView)
        
        // 3. Specular Layer
        specularLayer.colors = [
            UIColor.white.withAlphaComponent(0.8).cgColor,
            UIColor.white.withAlphaComponent(0.1).cgColor,
            UIColor.clear.cgColor
        ]
        specularLayer.locations = [0.0, 0.4, 1.0]
        specularLayer.startPoint = CGPoint(x: 0.2, y: 0.0)
        specularLayer.endPoint = CGPoint(x: 0.8, y: 0.8)
        specularLayer.type = .radial
        containerView.layer.addSublayer(specularLayer)
        
        // 4. Border
        containerView.layer.borderColor = UIColor(white: 0.5, alpha: 0.15).cgColor
        containerView.layer.borderWidth = 0.5
        
        // Shadow for light mode visibility
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.1
        layer.shadowOffset = CGSize(width: 0, height: 2)
        layer.shadowRadius = 3
        
        // 5. Tap Highlight Layer
        highlightLayer.backgroundColor = UIColor.white.cgColor
        highlightLayer.opacity = 0
        highlightLayer.cornerCurve = .continuous
        containerView.layer.addSublayer(highlightLayer)
        
        // 6. Icon
        iconImageView.contentMode = .scaleAspectFit
        iconImageView.tintColor = .label // Adaptive Black/White
        addSubview(iconImageView)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        let shapeFrame = bounds.insetBy(dx: 4, dy: 4) // Slight inset for "floating" feel or just full bounds
        containerView.frame = bounds
        containerView.layer.cornerRadius = bounds.height / 2.0
        
        blurView.frame = containerView.bounds
        specularLayer.frame = containerView.bounds
        highlightLayer.frame = containerView.bounds
        highlightLayer.cornerRadius = bounds.height / 2.0
        
        let iconSize = bounds.height * 0.5
        iconImageView.frame = CGRect(x: (bounds.width - iconSize)/2, y: (bounds.height - iconSize)/2, width: iconSize, height: iconSize)
    }
    
    // MARK: - Animation
    
    private func animateSelection(_ selected: Bool) {
        let scale: CGFloat = selected ? 0.9 : 1.0
        let alpha: CGFloat = selected ? 0.8 : 1.0
        
        UIView.animate(withDuration: 0.4, delay: 0, usingSpringWithDamping: 0.5, initialSpringVelocity: 0.5, options: [.allowUserInteraction], animations: {
            self.transform = CGAffineTransform(scaleX: scale, y: scale)
            self.containerView.alpha = alpha
        }, completion: nil)
    }
    
    private func showTapHighlight() {
        // Flash white highlight on tap (contest requirement)
        highlightLayer.opacity = 0.4
        
        let animation = CABasicAnimation(keyPath: "opacity")
        animation.fromValue = 0.4
        animation.toValue = 0.0
        animation.duration = 0.3
        animation.timingFunction = CAMediaTimingFunction(name: .easeOut)
        animation.fillMode = .forwards
        animation.isRemovedOnCompletion = false
        
        highlightLayer.add(animation, forKey: "tapHighlight")
        
        // Reset after animation
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.highlightLayer.opacity = 0
            self.highlightLayer.removeAllAnimations()
        }
    }
}
