import UIKit

final class ChatDetailViewController: UIViewController {
    
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let bottomBar = UIView()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupContent()
        setupBottomBar()
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground // Light mode compatible
        
        scrollView.frame = view.bounds
        scrollView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        
        // Add top padding so messages are centered
        scrollView.contentInset = UIEdgeInsets(top: 80, left: 0, bottom: 200, right: 0)
        scrollView.scrollIndicatorInsets = scrollView.contentInset
        
        view.addSubview(scrollView)
        
        scrollView.addSubview(contentView)
    }
    
    private func setupContent() {
        var y: CGFloat = 20
        let messages = [
            "Hey! Have you seen the new Liquid Glass design?",
            "It looks amazing. The way the tab bubble stretches is satisfying.",
            "I'm working on the physics engine right now. Parabolic jumps!",
            "Make sure to optimize it. 60fps or bust.",
            "Almost done. Just splitting the UI into separate controllers."
        ]
        
        for (i, msg) in messages.enumerated() {
            let isMe = i % 2 != 0
            
            let label = UILabel()
            label.text = msg
            label.numberOfLines = 0
            label.font = .systemFont(ofSize: 16)
            label.textColor = isMe ? .white : .label
            
            let maxWidth = view.bounds.width * 0.7
            let size = label.sizeThatFits(CGSize(width: maxWidth, height: .greatestFiniteMagnitude))
            
            let x = isMe ? view.bounds.width - size.width - 30 : 20
            
            let bubble = UIView(frame: CGRect(x: x - 10, y: y, width: size.width + 20, height: size.height + 16))
            bubble.backgroundColor = isMe ? .systemBlue : .secondarySystemBackground
            bubble.layer.cornerRadius = 16
            // Corner radius tweak to look like bubbles
            if isMe {
                bubble.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner, .layerMinXMaxYCorner]
            } else {
                bubble.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMaxXMaxYCorner, .layerMinXMaxYCorner]
            }
            
            contentView.addSubview(bubble)
            
            label.frame = CGRect(x: 10, y: 8, width: size.width, height: size.height)
            bubble.addSubview(label)
            
            y += bubble.frame.height + 12
        }
        
        y += 200 // Padding for bottom bar + tab bar
        contentView.frame = CGRect(x: 0, y: 0, width: view.bounds.width, height: y)
        scrollView.contentSize = contentView.frame.size
    }
    
    private func setupBottomBar() {
        let height: CGFloat = 60
        // Positioned above where the tab bar would be (approx 100pt from bottom)
        let bottomY = view.bounds.height - 180 
        
        bottomBar.frame = CGRect(x: 16, y: bottomY, width: view.bounds.width - 32, height: height)
        bottomBar.autoresizingMask = [.flexibleTopMargin, .flexibleWidth]
        // Input bar at bottom
        let inputBarHeight: CGFloat = 60
        let inputBar = UIView(frame: CGRect(x: 0, y: view.bounds.height - inputBarHeight - 140, width: view.bounds.width, height: inputBarHeight))
        inputBar.backgroundColor = .clear
        inputBar.autoresizingMask = [.flexibleTopMargin, .flexibleWidth]
        
        // Glass blur for input bar
        let inputBlur = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterial))
        inputBlur.frame = inputBar.bounds
        inputBlur.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        inputBlur.alpha = 0.6
        inputBlur.layer.cornerRadius = 20
        inputBlur.clipsToBounds = true
        inputBar.addSubview(inputBlur)
        
        inputBar.layer.shadowColor = UIColor.black.cgColor
        inputBar.layer.shadowOpacity = 0.1
        inputBar.layer.shadowOffset = CGSize(width: 0, height: -2)
        inputBar.layer.shadowRadius = 8
        
        // Attach button (NEW)
        let attachButton = GlassButton(icon: UIImage(systemName: "plus"))
        attachButton.frame = CGRect(x: 15, y: (inputBarHeight - 44) / 2, width: 44, height: 44)
        attachButton.addTarget(self, action: #selector(showAttachMenu), for: .touchUpInside)
        inputBar.addSubview(attachButton)
        
        // Mic button
        let micButton = GlassButton(icon: UIImage(systemName: "mic.fill"))
        micButton.frame = CGRect(x: inputBar.bounds.width - 59, y: (inputBarHeight - 44) / 2, width: 44, height: 44)
        micButton.autoresizingMask = .flexibleLeftMargin
        inputBar.addSubview(micButton)
        
        // Placeholder Text
        let placeholder = UILabel(frame: CGRect(x: 60, y: 0, width: inputBar.bounds.width - 120, height: inputBarHeight))
        placeholder.text = "Message"
        placeholder.textColor = UIColor.white.withAlphaComponent(0.4)
        placeholder.font = .systemFont(ofSize: 17)
        inputBar.addSubview(placeholder)
        
        view.addSubview(inputBar)
    }
    
    @objc private func showAttachMenu() {
        let attachMenu = AttachMenuView()
        attachMenu.show(in: view)
    }
}
