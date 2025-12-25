import UIKit

/// A view that renders the "Liquid Glass" effect.
/// It displays a blurred/refracted background within a dynamic shape defined by a path.
final class GlassLensView: UIView {
    
    // MARK: - Sublayers
    
    /// The masking layer that defines the liquid shape.
    private let shapeMaskLayer = CAShapeLayer()
    
    /// The layer acting as the lens surface (specular highlights).
    private let specularLayer = CAGradientLayer()
    
    /// The view containing the blurred background content.
    /// We use a dedicated view for this to easily apply transforms (refraction).
    private let backgroundContainerView = UIView()
    private let backgroundImageView = UIImageView()
    
    /// A visual effect view to create the blur if we are not manually blurring the image.
    /// For "iOS 26" liquid look, manual blur + masking is often cleaner, but UIVisualEffectView is lighter.
    /// We will use a hybrid approach: masking a UIVisualEffectView.
    private let blurView: UIVisualEffectView = {
        let effect = UIBlurEffect(style: .systemUltraThinMaterialLight)
        return UIVisualEffectView(effect: effect)
    }()
    
    // MARK: - Visual Config
    
    var refractionScale: CGFloat = 1.15 // Magnification factor
    
    // MARK: - Init
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupLayers()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupLayers()
    }
    
    private func setupLayers() {
        // 1. Setup Background Container
        // This view will be masked to the bead shape.
        addSubview(backgroundContainerView)
        // Add image view for refraction (snapshot)
        backgroundImageView.contentMode = .scaleAspectFill
        backgroundContainerView.addSubview(backgroundImageView)
        // Overlay blur view (optional, if snapshot isn't already blurred)
        // For liquid look, we might want the snapshot to be clear but magnified, THEN blurry?
        // Usually: Backdrop -> Blur -> Mask -> Specular
        blurView.alpha = 0.6 // More transparent
        backgroundContainerView.addSubview(blurView)
        
        // 2. Setup Masking
        backgroundContainerView.layer.mask = shapeMaskLayer
        
        // 3. Setup Specular Highlight
        specularLayer.colors = [
            UIColor.white.withAlphaComponent(0.70).cgColor,
            UIColor.white.withAlphaComponent(0.2).cgColor,
            UIColor.white.withAlphaComponent(0.02).cgColor
        ]
        specularLayer.locations = [0.0, 0.45, 1.0]
        specularLayer.startPoint = CGPoint(x: 0.15, y: 0.15)
        specularLayer.endPoint = CGPoint(x: 0.85, y: 0.85)
        specularLayer.type = .radial
        layer.addSublayer(specularLayer)
        
        // 4. Edges & Shadows (Critical for Light Mode)
        // A pure white gloss on white background is invisible. We need a subtle shadow.
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.15
        layer.shadowOffset = CGSize(width: 0, height: 2)
        layer.shadowRadius = 4
        
        // Border: Adaptive. Darker in light mode to define edge.
        // We can't easily detect traitCollection changes in a purely layer-based setup without layoutSubviews ticks,
        // but .separator is a good proxy if we use a view-level border.
        // However, this view has a complex shape. simple layer.borderColor works on rects. 
        // We rely on the mask? No, the mask masks the layer.
        // Let's rely on a sublayer stroke if needed, or just a darkening rim.
        
        // For now, let's just make the border color slightly darker to pop on white.
        // UIColor(white: 0.5, alpha: 0.1) works on both.
        layer.borderColor = UIColor(white: 0.5, alpha: 0.15).cgColor
        layer.borderWidth = 0.5
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        backgroundContainerView.frame = bounds
        backgroundImageView.frame = bounds
        blurView.frame = bounds
        specularLayer.frame = bounds
    }
    
    // MARK: - Data
    
    func setBackdropImage(_ image: UIImage?) {
        backgroundImageView.image = image
        // If we have a snapshot, we might want to hide the blur view if the snapshot is already processed,
        // OR keep it to blur the snapshot.
        // For refraction, we usually want the CLEAR image, and we toggle the blur view or mask it.
        // Let's assume the snapshot is the raw backing view.
        // If we want refraction, we should scale the image view.
        
        if let _ = image {
            // Apply refraction scale
            backgroundImageView.transform = CGAffineTransform(scaleX: refractionScale, y: refractionScale)
        }
    }
    
    // MARK: - Liquification API
    
    /// Updates the shape of the glass lens.
    /// - Parameter path: The squashed/stretched path.
    func updateShape(path: UIBezierPath) {
        // 1. Update Mask
        // We need to translate the path to be relative to this view's bounds if it isn't already.
        // Assuming 'path' is in this view's coordinate space (0,0 origin).
        shapeMaskLayer.path = path.cgPath
        
        // 2. Update Specular Layer Mask if needed, or just let it sit on top.
        // If we want the highlight to clip strictly:
        let highlightMask = CAShapeLayer()
        highlightMask.path = path.cgPath
        specularLayer.mask = highlightMask
        
        // 3. Simulated Refraction (Optional)
        // Shift the blur view slightly opposite to motion to simulate refraction? 
        // Or just fixed magnification:
        // center the blur view then scale it
        blurView.transform = CGAffineTransform(scaleX: refractionScale, y: refractionScale)
    }
}
