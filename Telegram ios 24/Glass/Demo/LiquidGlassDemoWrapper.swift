import SwiftUI
import UIKit

struct LiquidGlassDemoWrapper: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> LiquidGlassDemoViewController {
        return LiquidGlassDemoViewController()
    }
    
    func updateUIViewController(_ uiViewController: LiquidGlassDemoViewController, context: Context) {
        // No updates needed for now
    }
}
