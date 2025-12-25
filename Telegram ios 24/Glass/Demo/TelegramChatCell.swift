import UIKit

/// A mock view representing a Telegram chat cell.
final class TelegramChatCell: UIView {
    
    private let avatarView = UIView()
    private let nameLabel = UILabel()
    private let messageLabel = UILabel()
    private let timeLabel = UILabel()
    private let badgeView = UIView()
    private let separator = UIView()
    
    struct Data {
        let name: String
        let message: String
        let time: String
        let color: UIColor
        let badgeCount: Int
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        // Avatar
        avatarView.layer.cornerRadius = 28 // 56x56
        addSubview(avatarView)
        
        // Labels
        nameLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        nameLabel.textColor = .label // Adaptive Black/White
        addSubview(nameLabel)
        
        messageLabel.font = .systemFont(ofSize: 16, weight: .regular)
        messageLabel.textColor = .secondaryLabel // Adaptive Gray
        messageLabel.numberOfLines = 2
        addSubview(messageLabel)
        
        timeLabel.font = .systemFont(ofSize: 14, weight: .regular)
        timeLabel.textColor = .secondaryLabel
        timeLabel.textAlignment = .right
        addSubview(timeLabel)
        
        // Badge
        badgeView.backgroundColor = .systemGray
        badgeView.layer.cornerRadius = 10
        badgeView.isHidden = true
        addSubview(badgeView)
        
        // Separator
        separator.backgroundColor = UIColor(white: 0.2, alpha: 1.0)
        addSubview(separator)
    }
    
    func configure(with data: Data) {
        avatarView.backgroundColor = data.color
        
        // Initials or placeholder
        // For simplicity, just color
        
        nameLabel.text = data.name
        messageLabel.text = data.message
        timeLabel.text = data.time
        
        if data.badgeCount > 0 {
            badgeView.isHidden = false
            badgeView.backgroundColor = (data.badgeCount > 5) ? .systemGray : .systemBlue
        } else {
            badgeView.isHidden = true
        }
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        let padding: CGFloat = 10
        let avatarSize: CGFloat = 56
        
        avatarView.frame = CGRect(x: padding, y: (bounds.height - avatarSize)/2, width: avatarSize, height: avatarSize)
        
        let contentX = avatarView.frame.maxX + padding
        let contentWidth = bounds.width - contentX - padding
        
        // Name
        nameLabel.frame = CGRect(x: contentX, y: 10, width: contentWidth - 60, height: 22)
        
        // Time
        timeLabel.frame = CGRect(x: bounds.width - 70, y: 12, width: 60, height: 18)
        
        // Message
        messageLabel.frame = CGRect(x: contentX, y: nameLabel.frame.maxY + 2, width: contentWidth, height: 40)
        messageLabel.sizeToFit()
        
        // Separator
        separator.frame = CGRect(x: contentX, y: bounds.height - 0.5, width: contentWidth + padding, height: 0.5)
    }
}
