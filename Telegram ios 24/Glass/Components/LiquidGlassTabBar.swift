import UIKit

protocol LiquidGlassTabBarDelegate: AnyObject {
    func liquidTabBar(_ tabBar: LiquidGlassTabBar, didSelectTabAt index: Int)
}

final class LiquidGlassTabBar: UIView {
    
    weak var delegate: LiquidGlassTabBarDelegate?
    
    // MARK: - Components
    
    private let lensView = GlassLensView()
    private let layoutEngine = LiquidLayoutEngine()
    
    private var items: [UITabBarItem] = []
    private var itemViews: [UIImageView] = []
    
    // MARK: - State
    
    private var selectedIndex: Int = 0
    private var displayLink: CADisplayLink?
    
    // Physics State
    private var currentLensCenter: CGPoint = .zero
    private var targetLensCenter: CGPoint = .zero
    private var velocity: CGFloat = 0.0
    
    // Configuration
    private let springResponse: CGFloat = 0.5 // Lower is tighter/faster
    private let springDamping: CGFloat = 0.7  // Lower is bouncier
    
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
        // Lighter, brighter blue background for tab bar
        backgroundColor = UIColor(red: 0.4, green: 0.7, blue: 1.0, alpha: 0.85) // Bright sky blue
        layer.cornerRadius = 40
        layer.cornerCurve = .continuous
        
        // Subtle shadow for depth (light code)
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.1
        layer.shadowOffset = CGSize(width: 0, height: 4)
        layer.shadowRadius = 8
        
        // Add lens view
        addSubview(lensView)
        
        // Gesture
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
        addGestureRecognizer(tap)
    }
    
    // MARK: - Public API
    
    func setItems(_ items: [UITabBarItem]) {
        self.items = items
        layoutItems()
    }
    
    private func layoutItems() {
        guard !items.isEmpty, bounds.width > 0 else { return }
        
        // Clear existing views
        itemViews.forEach { $0.removeFromSuperview() }
        itemViews.removeAll()
        
        let itemWidth = bounds.width / CGFloat(items.count)
        
        for (index, item) in items.enumerated() {
            let x = itemWidth * CGFloat(index)
            let itemView = UIImageView(frame: CGRect(x: x + itemWidth/2 - 15, y: bounds.height/2 - 15, width: 30, height: 30))
            itemView.image = item.image?.withRenderingMode(.alwaysTemplate) // Retain rendering mode
            itemView.tintColor = index == selectedIndex ? .white : UIColor.white.withAlphaComponent(0.6)
            itemView.contentMode = .scaleAspectFit
            itemView.tag = index // Retain tag
            itemView.isUserInteractionEnabled = false // Retain interaction setting
            
            // 3D effect: subtle shadow on icons (light code)
            itemView.layer.shadowColor = UIColor.black.cgColor
            itemView.layer.shadowOpacity = 0.3
            itemView.layer.shadowOffset = CGSize(width: 0, height: 1)
            itemView.layer.shadowRadius = 2
            
            addSubview(itemView)
            itemViews.append(itemView)
        }
        
        // Position lens immediately without animation for initial setup
        let targetX = itemWidth * CGFloat(selectedIndex) + itemWidth / 2
        targetLensCenter = CGPoint(x: targetX, y: bounds.height / 2)
        currentLensCenter = targetLensCenter // Set immediately, no animation on first load
        velocity = 0 // No initial velocity
        
        lensView.frame = CGRect(
            x: currentLensCenter.x - lensView.bounds.width / 2,
            y: currentLensCenter.y - lensView.bounds.height / 2,
            width: lensView.bounds.width,
            height: lensView.bounds.height
        )
        // Ensure the shape is also updated for the initial position
        updateLensVisuals()
    }
    
    // MARK: - Layout
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        // Only re-layout if items exist and bounds changed
        if !items.isEmpty && !itemViews.isEmpty {
            let itemWidth = bounds.width / CGFloat(items.count)
            
            // Update positions of existing item views
            for (index, itemView) in itemViews.enumerated() {
                let x = itemWidth * CGFloat(index)
                itemView.frame = CGRect(x: x + (itemWidth - 30)/2, y: (bounds.height - 30)/2, width: 30, height: 30)
            }
            
            // Update lens position
            if displayLink == nil {
                targetLensCenter = CGPoint(x: itemWidth * CGFloat(selectedIndex) + itemWidth / 2, y: bounds.height / 2)
                currentLensCenter = targetLensCenter
                updateLensVisuals()
            }
        }
    }
    
    // MARK: - Interaction
    
    @objc private func handleTap(_ gesture: UITapGestureRecognizer) {
        let location = gesture.location(in: self)
        
        guard !items.isEmpty, bounds.width > 0 else { return }
        
        let itemWidth = bounds.width / CGFloat(items.count)
        let index = Int(location.x / itemWidth)
        
        if index >= 0 && index < items.count {
            selectTab(at: index)
        }
    }
    
    func selectTab(at index: Int) {
        guard index >= 0 && index < items.count else { return }
        
        let previousIndex = selectedIndex
        selectedIndex = index
        delegate?.liquidTabBar(self, didSelectTabAt: index)
        
        // Update Icons Color (animate tint change)
        UIView.animate(withDuration: 0.3) {
            if previousIndex < self.itemViews.count {
                self.itemViews[previousIndex].tintColor = UIColor.white.withAlphaComponent(0.6)
            }
            if index < self.itemViews.count {
                self.itemViews[index].tintColor = .white
            }
        }
        
        // Start Physics Animation
        let itemWidth = bounds.width / CGFloat(items.count)
        targetLensCenter = CGPoint(x: itemWidth * CGFloat(index) + itemWidth / 2, y: bounds.height / 2)
        startAnimation()
    }
    
    func setBackdropImage(_ image: UIImage?) {
        lensView.setBackdropImage(image)
    }
    
    // MARK: - Physics Loop
    
    private func startAnimation() {
        if displayLink == nil {
            displayLink = CADisplayLink(target: self, selector: #selector(tick))
            displayLink?.add(to: .main, forMode: .common)
            displayLink?.preferredFrameRateRange = CAFrameRateRange(minimum: 80, maximum: 120, preferred: 120)
        }
    }
    
    private func stopAnimation() {
        displayLink?.invalidate()
        displayLink = nil
        velocity = 0
    }
    
    @objc private func tick(displayLink: CADisplayLink) {
        let dt = CGFloat(displayLink.targetTimestamp - displayLink.timestamp)
        
        // Spring Physics: F = -k*x - c*v
        let displacement = currentLensCenter.x - targetLensCenter.x
        
        // Heuristic constants for snappy feel
        let stiffness: CGFloat = 150.0 
        let damping: CGFloat = 12.0
        
        let force = -stiffness * displacement - damping * velocity
        let acceleration = force // mass = 1
        
        velocity += acceleration * dt
        currentLensCenter.x += velocity * dt
        
        // Jump Logic (Parabolic Arc)
        // 1. Calculate progress based on distance to target vs total distance?
        // Simpler: Use displacement ratio if we knew start point.
        // Alternative: Start jump when selection starts, track 'jumpProgress' 0->1.
        // BUT, since we use spring physics, we don't have a linear 0-1 progress.
        // Heuristic: Map velocity/displacement to height? 
        // Better: Map displacement to a "normalized" center deviation.
        // Let's rely on LayoutEngine for the OFFSET, but we need to feed it something.
        // LayoutEngine.calculateJumpOffset(progress:) needs 0..1.
        
        // Let's deduce "jumpiness" from velocity speed? 
        // No, jump needs to be positional.
        
        // If we want a true jump, we need to know the Total Distance of the current transition.
        
        // Fallback for "Jumping":
        // Just Use velocity to dip/raise?
        // User requested "Parabolic arc".
        // Let's approximate: 
        // Since we are moving from A to B, we can just say y = base - abs(displacement * factor)?
        // No, that makes it dip at edges.
        // We want it highest in the MIDDLE of A and B.
        // Since we don't track "Middle" in a stateless spring, we can key off velocity.
        // High velocity = High Jump.
        
        let speed = abs(velocity)
        let jumpOffset = max(0, speed * 0.015) // Scale factor
        // layoutEngine.jumpHeight is configured, but let's dynamic it.
        // Actually, let's use the explicit LayoutEngine method if we can track progress.
        
        // Simplified "Jump" based on Speed for statelessness (robust):
        // Higher speed = Higher Y (negative offset).
        let verticalOffset = -min(jumpOffset, 20.0)
        
        currentLensCenter.y = (bounds.height / 2.0) + verticalOffset
        
        // Update Visuals
        updateLensVisuals()
        
        // Stop condition
        if abs(displacement) < 0.5 && abs(velocity) < 1.0 {
            currentLensCenter = targetLensCenter
            currentLensCenter.y = bounds.height / 2.0 // Reset height
            updateLensVisuals() // Snap to exact
            stopAnimation()
            
            triggerArrivalFeedback()
        }
    }
    
    private func updateLensVisuals() {
        // Calculate deformation
        // Pass verticalSquash of 1.0 for now, or modulate it on landing
        let (frame, path) = layoutEngine.calculateLayout(center: currentLensCenter, velocity: velocity)
        
        lensView.frame = frame
        lensView.updateShape(path: path)
    }
    
    // Add pop effect on arrival
    private func triggerArrivalFeedback() {
         let generator = UIImpactFeedbackGenerator(style: .light)
         generator.impactOccurred()
         
         // Visual Pop
         UIView.animate(withDuration: 0.2, animations: {
             self.lensView.transform = CGAffineTransform(scaleX: 1.1, y: 1.1)
         }) { _ in
             UIView.animate(withDuration: 0.2) {
                 self.lensView.transform = .identity
             }
         }
    }
}
