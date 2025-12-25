import UIKit

/// Protocol for a view that can provide a snapshot of itself or its content.
protocol GlassSnapshotTarget {
    func captureSnapshot() -> UIImage?
}

/// Manages capturing and caching snapshots of the view hierarchy behind the glass.
final class GlassSnapshotProvider {
    
    // MARK: - Properties
    
    private weak var targetView: UIView?
    private var cachedSnapshot: UIImage?
    private var isDirty: Bool = true
    
    // MARK: - Init
    
    init(targetView: UIView) {
        self.targetView = targetView
    }
    
    // MARK: - Public API
    
    /// Invalidates the cache, forcing a new snapshot on the next request.
    func invalidate() {
        isDirty = true
    }
    
    /// updates the target view to snapshot
    func updateTarget(_ view: UIView) {
        self.targetView = view
        invalidate()
    }
    
    /// Returns the current snapshot, regenerating it if necessary.
    func snapshot() -> UIImage? {
        if let cached = cachedSnapshot, !isDirty {
            return cached
        }
        
        guard let view = targetView else { return nil }
        
        // Render snapshot
        let renderer = UIGraphicsImageRenderer(bounds: view.bounds)
        let image = renderer.image { context in
            // Basic drawing. For complex hierarchies, might need drawHierarchy
            view.layer.render(in: context.cgContext)
        }
        
        cachedSnapshot = image
        isDirty = false
        
        return image
    }
    
    /// Captures a specific rect from the target view
    func snapshot(rect: CGRect) -> UIImage? {
        // If we have a cached full snapshot, we can crop it which is faster than re-rendering
        if let fullImage = snapshot(), let cgImage = fullImage.cgImage {
            let scale = fullImage.scale
            let scaledRect = CGRect(x: rect.origin.x * scale, 
                                    y: rect.origin.y * scale, 
                                    width: rect.size.width * scale, 
                                    height: rect.size.height * scale)
            
            if let cropped = cgImage.cropping(to: scaledRect) {
                return UIImage(cgImage: cropped, scale: scale, orientation: .up)
            }
        }
        
        // Fallback to rendering just that rect if needed (rare case if caching works)
        return nil
    }
}
