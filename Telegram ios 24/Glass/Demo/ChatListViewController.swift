import UIKit

final class ChatListViewController: UIViewController {
    
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    var snapshotProvider: GlassSnapshotProvider? 
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupContent()
    }
    
    private func setupUI() {
        // Telegram Light Mode Background: standard light gray/white
        view.backgroundColor = .secondarySystemBackground 
        
        scrollView.frame = view.bounds
        scrollView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        
        // Add top padding so content is centered and not blocked by tab bar
        scrollView.contentInset = UIEdgeInsets(top: 60, left: 0, bottom: 120, right: 0)
        scrollView.scrollIndicatorInsets = scrollView.contentInset
        
        view.addSubview(scrollView)
        
        scrollView.addSubview(contentView)
    }
    
    private func setupContent() {
        let chats: [TelegramChatCell.Data] = [
            .init(name: "Pavel Durov", message: "Amazing work on the liquid physics! 🌊", time: "2:41 PM", color: .systemBlue, badgeCount: 3),
            .init(name: "Telegram Contest", message: "Final Stage: Liquid Glass Implementation", time: "1:05 PM", color: .systemCyan, badgeCount: 0),
            .init(name: "Daria (Designer)", message: "Attach: concept_v2_final.fig", time: "11:45 AM", color: .systemPink, badgeCount: 1),
            .init(name: "iOS Talk", message: "Sergey: Is this using Metal or plain CA?", time: "10:20 AM", color: .systemOrange, badgeCount: 128),
            .init(name: "Saved Messages", message: "Todo: Polish spring animation damping", time: "Yesterday", color: .systemIndigo, badgeCount: 0),
            .init(name: "Contest Bot", message: "Your submission has been received.", time: "Fri", color: .systemTeal, badgeCount: 0),
            .init(name: "Swift UI Group", message: "Anyone tried the new glass modifier?", time: "Fri", color: .systemGreen, badgeCount: 5),
            .init(name: "Apple News", message: "iOS 26 Concept leaks.", time: "Thu", color: .systemRed, badgeCount: 0)
        ]
        
        var y: CGFloat = 0
        let itemHeight: CGFloat = 76
        
        for data in chats {
            // Glassmorphism Cell Container
            // "Professional & Crystal Clear": High transparency, no muddy gradients.
            let cellContainer = UIView(frame: CGRect(x: 10, y: y + 4, width: view.bounds.width - 20, height: itemHeight - 8))
            cellContainer.backgroundColor = .clear // No background color at all
            cellContainer.layer.cornerRadius = 18
            cellContainer.layer.cornerCurve = .continuous
            cellContainer.clipsToBounds = false // Allow shadow to show
            
            // 1. Crystal Blur (Adaptive Ultra Thin)
            // .systemUltraThinMaterial adapts to light/dark automatically.
            let blurEffect = UIBlurEffect(style: .systemUltraThinMaterial) 
            let blurView = UIVisualEffectView(effect: blurEffect)
            blurView.frame = cellContainer.bounds
            blurView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            blurView.alpha = 0.4 // More transparent (was 0.6)
            blurView.layer.cornerRadius = 18
            blurView.clipsToBounds = true
            cellContainer.addSubview(blurView)
            
            // 2. Subtle Border (Adaptive)
            cellContainer.layer.borderColor = UIColor.separator.cgColor
            cellContainer.layer.borderWidth = 0.5
            
            // 3. 3D Glass Effect (Light code, battery efficient)
            // Layered shadows for depth
            cellContainer.layer.shadowColor = UIColor.black.cgColor
            cellContainer.layer.shadowOpacity = 0.08
            cellContainer.layer.shadowOffset = CGSize(width: 0, height: 2)
            cellContainer.layer.shadowRadius = 6
            
            // Subtle inner shadow effect via gradient (optional, very light)
            let innerShadow = CAGradientLayer()
            innerShadow.frame = cellContainer.bounds
            innerShadow.colors = [
                UIColor.black.withAlphaComponent(0.02).cgColor,
                UIColor.clear.cgColor
            ]
            innerShadow.locations = [0.0, 0.05]
            innerShadow.cornerRadius = 18
            blurView.layer.addSublayer(innerShadow)
            
            contentView.addSubview(cellContainer)
            
            let cell = TelegramChatCell(frame: CGRect(x: 0, y: 0, width: cellContainer.bounds.width, height: cellContainer.bounds.height))
            cell.configure(with: data)
            cellContainer.addSubview(cell)
            
            y += itemHeight
        }
        
        y += 150 // Bottom padding
        
        contentView.frame = CGRect(x: 0, y: 0, width: view.bounds.width, height: y)
        scrollView.contentSize = contentView.frame.size
    }
}
