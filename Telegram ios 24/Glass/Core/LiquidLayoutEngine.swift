import UIKit

/// Calculates the frame and path for the Liquid Glass lens, applying physics-based
/// "squash and stretch" deformations based on velocity and displacement.
final class LiquidLayoutEngine {

    // MARK: - Configuration

    struct Configuration {
        /// The resting size of the lens (usually the diameter of the circle).
        var baseSize: CGSize = CGSize(width: 60, height: 60)
        
        /// Maximum amount of stretch applied (multiplier of width).
        var maxStretchFactor: CGFloat = 1.3
        
        /// Maximum amount of squash applied (multiplier of height).
        var maxSquashFactor: CGFloat = 0.85
        
        /// How much the velocity impacts deformation. Higher = more jelly-like.
        var velocitySensitivity: CGFloat = 0.005
        
        /// Peak height of the "jump" arc when switching tabs.
        var jumpHeight: CGFloat = 15.0
    }

    let config: Configuration
    
    // MARK: - Init
    
    init(configuration: Configuration = Configuration()) {
        self.config = configuration
    }

    // MARK: - Calculation

    /// Computes the deformed frame and rounded rect path for the lens.
    /// - Parameters:
    ///   - center: The current center point of the lens.
    ///   - velocity: The current horizontal velocity of the lens.
    ///   - verticalSquash: A manual override for vertical squash (e.g., on touch down).
    /// - Returns: A tuple containing the deformed frame and the bezier path.
    func calculateLayout(center: CGPoint, velocity: CGFloat, verticalSquash: CGFloat = 1.0) -> (frame: CGRect, path: UIBezierPath) {
        // 1. Calculate deformation based on velocity
        let speed = abs(velocity)
        
        // Stretch width based on speed
        let stretch: CGFloat = 1.0 + min((speed * config.velocitySensitivity), config.maxStretchFactor - 1.0)
        
        // Conservation of volume: if we stretch width, we must squash height
        // Approximation: scaleY = 1 / scaleX
        let naturalSquash = 1.0 / stretch
        
        // Apply manual override (e.g. user pressing down)
        let totalSquashY = naturalSquash * verticalSquash
        
        // 2. Determine dimensions
        let width = config.baseSize.width * stretch
        let height = config.baseSize.height * totalSquashY
        
        // 3. Create centered frame
        let originX = center.x - (width / 2.0)
        let originY = center.y - (height / 2.0)
        let frame = CGRect(x: originX, y: originY, width: width, height: height)
        
        // 4. Create Path (Continuous Curvature)
        // Using a logical rounded rectangle effectively creates a squashed circle/oval
        let loopPath = UIBezierPath(roundedRect: CGRect(origin: .zero, size: frame.size), cornerRadius: min(width, height) / 2.0)
        
        return (frame, loopPath)
    }
    
    /// Calculates the vertical offset (jump) based on travel progress.
    /// - Parameter progress: 0.0 (start) to 1.0 (end).
    /// - Returns: Negative Y offset (upward) relative to baseline.
    func calculateJumpOffset(progress: CGFloat) -> CGFloat {
        // Parabola: y = 4 * h * x * (1 - x)
        // Maps 0->0, 0.5->h, 1->0
        let clampedProgress = min(max(progress, 0.0), 1.0)
        return -config.jumpHeight * 4 * clampedProgress * (1 - clampedProgress)
    }
}
