import UIKit

/// A slider where the track is simple, but the knob is a liquid glass bead.
final class GlassSlider: UIControl {
    
    // MARK: - UI Components
    
    private let trackView = UIView()
    private let progressView = UIView()
    
    /// The "Glass" knob with enhanced aesthetics
    private let knobView: UIView = {
        let view = UIView()
        
        // Blur with refined transparency
        let blur = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterial))
        blur.frame = .zero
        blur.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        blur.alpha = 0.7 // Slightly more visible for premium feel
        blur.isUserInteractionEnabled = false
        blur.clipsToBounds = true
        view.addSubview(blur)
        
        // Inner glow effect (simulates light passing through glass)
        let innerGlow = CAGradientLayer()
        innerGlow.colors = [
            UIColor.white.withAlphaComponent(0.4).cgColor,
            UIColor.white.withAlphaComponent(0.1).cgColor,
            UIColor.clear.cgColor
        ]
        innerGlow.type = .radial
        innerGlow.startPoint = CGPoint(x: 0.5, y: 0.5)
        innerGlow.endPoint = CGPoint(x: 1.0, y: 1.0)
        view.layer.addSublayer(innerGlow)
        innerGlow.name = "innerGlow"
        
        // Specular highlight (top-left gloss)
        let specular = CAGradientLayer()
        specular.colors = [
            UIColor.white.withAlphaComponent(0.9).cgColor,
            UIColor.white.withAlphaComponent(0.2).cgColor,
            UIColor.clear.cgColor
        ]
        specular.type = .radial
        specular.startPoint = CGPoint(x: 0.25, y: 0.25)
        specular.endPoint = CGPoint(x: 0.75, y: 0.75)
        view.layer.addSublayer(specular)
        specular.name = "specular"
        
        // Multi-layer shadow for depth
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.2
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.shadowRadius = 4
        
        // Subtle border
        view.layer.borderColor = UIColor.white.withAlphaComponent(0.2).cgColor
        view.layer.borderWidth = 1.0
        view.layer.masksToBounds = false
        
        return view
    }()
    
    // MARK: - State
    
    var value: Float = 0.5 {
        didSet {
            value = min(max(value, 0.0), 1.0)
            setNeedsLayout()
        }
    }
    
    private let feedbackGenerator = UISelectionFeedbackGenerator()
    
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
        // Track (background)
        trackView.backgroundColor = UIColor.tertiarySystemFill.withAlphaComponent(0.6)
        trackView.layer.cornerRadius = 3
        trackView.isUserInteractionEnabled = false
        addSubview(trackView)
        
        // Progress (gradient for premium feel)
        progressView.layer.cornerRadius = 3
        progressView.isUserInteractionEnabled = false
        
        // Add gradient to progress
        let gradient = CAGradientLayer()
        gradient.colors = [
            UIColor.systemBlue.cgColor,
            UIColor.systemCyan.cgColor
        ]
        gradient.startPoint = CGPoint(x: 0, y: 0.5)
        gradient.endPoint = CGPoint(x: 1, y: 0.5)
        progressView.layer.addSublayer(gradient)
        gradient.name = "progressGradient"
        
        addSubview(progressView)
        
        // Knob
        addSubview(knobView)
        
        // Gestures
        let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        addGestureRecognizer(pan)
        
        feedbackGenerator.prepare()
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        let trackHeight: CGFloat = 6 // Back to original slim track
        trackView.frame = CGRect(x: 0, y: (bounds.height - trackHeight)/2, width: bounds.width, height: trackHeight)
        
        let knobSize: CGFloat = 32 // Back to original size
        let availableWidth = bounds.width
        let knobX = (availableWidth * CGFloat(value)) - (knobSize / 2.0)
        
        knobView.frame = CGRect(x: knobX, y: (bounds.height - knobSize)/2, width: knobSize, height: knobSize)
        knobView.layer.cornerRadius = knobSize / 2.0
        
        // Update all sublayers
        if let layers = knobView.layer.sublayers {
            for layer in layers {
                if layer.name == "glow" || layer.name == "specular" {
                    layer.frame = knobView.bounds
                    layer.cornerRadius = knobSize / 2.0
                }
            }
        }
        
        // Update blur view corner radius
        if let blur = knobView.subviews.first as? UIVisualEffectView {
            blur.frame = knobView.bounds
            blur.layer.cornerRadius = knobSize / 2.0
        }
        
        // Progress bar with rounded end cap
        let progressWidth = max(knobView.center.x, trackHeight / 2)
        progressView.frame = CGRect(x: 0, y: trackView.frame.minY, width: progressWidth, height: trackHeight)
        
        // Update progress gradient
        if let layers = progressView.layer.sublayers {
            for layer in layers where layer.name == "progressGradient" {
                layer.frame = progressView.bounds
            }
        }
    }
    
    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        let location = gesture.location(in: self)
        let newPercent = location.x / bounds.width
        let newValue = Float(newPercent)
        
        // Haptic feedback on significant value change
        if abs(newValue - value) > 0.05 {
            feedbackGenerator.selectionChanged()
        }
        
        value = newValue
        sendActions(for: .valueChanged)
        
        if gesture.state == .began {
            animateKnobScale(active: true)
            feedbackGenerator.prepare()
        } else if gesture.state == .ended || gesture.state == .cancelled {
            animateKnobScale(active: false)
        }
    }
    
    private func animateKnobScale(active: Bool) {
        let scale: CGFloat = active ? 1.35 : 1.0
        let shadowOpacity: Float = active ? 0.3 : 0.2
        
        UIView.animate(withDuration: 0.4, delay: 0, usingSpringWithDamping: 0.55, initialSpringVelocity: 0.6, options: [.allowUserInteraction], animations: {
            self.knobView.transform = CGAffineTransform(scaleX: scale, y: scale)
            self.knobView.layer.shadowOpacity = shadowOpacity
        }, completion: nil)
    }
}
