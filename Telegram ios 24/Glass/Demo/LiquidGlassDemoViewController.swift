import UIKit

final class LiquidGlassDemoViewController: UIViewController {
    
    // MARK: - Components
    
    private let tabBar = LiquidGlassTabBar()
    private let containerView = UIView()
    
    // Child View Controllers
    private let chatListVC = ChatListViewController()
    private let chatDetailVC = ChatDetailViewController()
    private let contactsVC = ContactsViewController()
    private let settingsVC = SettingsViewController()
    
    private var activeViewController: UIViewController?
    
    // Snapshotting
    private lazy var snapshotProvider = GlassSnapshotProvider(targetView: containerView)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupTabs()
        
        // Initial Tab
        switchTab(to: chatListVC)
        
        // Pass snapshot provider to list so it can optimize if needed
        chatListVC.snapshotProvider = snapshotProvider
    }
    
    private func setupUI() {
        view.backgroundColor = .black
        
        // 1. Container View
        containerView.frame = view.bounds
        containerView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(containerView)
        
        // 2. Tab Bar
        view.addSubview(tabBar)
        
        // Layout Tab Bar
        let height: CGFloat = 80
        tabBar.frame = CGRect(x: 20, y: view.bounds.height - height - 40, width: view.bounds.width - 40, height: height)
        tabBar.autoresizingMask = [.flexibleTopMargin, .flexibleWidth]
        tabBar.delegate = self
        
        // Force layout before setting items
        tabBar.layoutIfNeeded()
    }
    
    private func setupTabs() {
        // Configure child VCs - backgrounds now set in their own classes
        
        let items: [UITabBarItem] = [
            UITabBarItem(tabBarSystemItem: .recents, tag: 0), // Chat List
            UITabBarItem(tabBarSystemItem: .contacts, tag: 1),
            UITabBarItem(tabBarSystemItem: .bookmarks, tag: 2), // Chat Detail (Mock)
            UITabBarItem(tabBarSystemItem: .more, tag: 3) // Settings
        ]
        tabBar.setItems(items)
    }
    
    private func switchTab(to viewController: UIViewController) {
        // Skip if already showing this VC
        if activeViewController == viewController { return }
        
        let previousVC = activeViewController
        
        // Add new VC
        addChild(viewController)
        viewController.view.frame = containerView.bounds
        viewController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        viewController.view.alpha = 0 // Start invisible
        containerView.addSubview(viewController.view)
        viewController.didMove(toParent: self)
        
        // Smooth cross-fade animation
        UIView.animate(withDuration: 0.3, delay: 0, options: [.curveEaseInOut], animations: {
            viewController.view.alpha = 1.0
            previousVC?.view.alpha = 0.0
        }, completion: { _ in
            // Remove previous VC
            previousVC?.willMove(toParent: nil)
            previousVC?.view.removeFromSuperview()
            previousVC?.removeFromParent()
        })
        
        activeViewController = viewController
        
        // Update Snapshot immediately after switch
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            self.updateGlassBackground()
        }
    }
    
    private func updateGlassBackground() {
        // Optimization: Don't snapshot if inactive or hidden
        guard view.window != nil else { return }
        
        // REMOVED: User requested to remove image behind tab bar
        // This makes the tab bar cleaner without background content blur
        /*
        // Hide tab bar for clean snapshot
        tabBar.isHidden = true
        let snapshot = snapshotProvider.snapshot()
        tabBar.isHidden = false
        
        tabBar.setBackdropImage(snapshot)
        */
    }
}

extension LiquidGlassDemoViewController: LiquidGlassTabBarDelegate {
    func liquidTabBar(_ tabBar: LiquidGlassTabBar, didSelectTabAt index: Int) {
        let targetVC: UIViewController
        switch index {
        case 0: targetVC = chatListVC
        case 1: targetVC = contactsVC
        case 2: targetVC = chatDetailVC
        default: targetVC = settingsVC
        }
        
        if activeViewController != targetVC {
            switchTab(to: targetVC)
        }
    }
}
