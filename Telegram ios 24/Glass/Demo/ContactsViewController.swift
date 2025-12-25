import UIKit

final class ContactsViewController: UIViewController {
    
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let slider = GlassSlider()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupSlider()
        setupContacts()
    }
    
    private func setupUI() {
        view.backgroundColor = .secondarySystemBackground
        
        scrollView.frame = view.bounds
        scrollView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        scrollView.contentInset = UIEdgeInsets(top: 60, left: 0, bottom: 120, right: 0)
        scrollView.scrollIndicatorInsets = scrollView.contentInset
        scrollView.delegate = self
        view.addSubview(scrollView)
        
        scrollView.addSubview(contentView)
    }
    
    private func setupSlider() {
        // Vertical glass slider on right side for scrolling
        let sliderHeight: CGFloat = view.bounds.height - 60 // Absolute maximum length
        let sliderWidth: CGFloat = 44
        let rightMargin: CGFloat = 10
        
        slider.frame = CGRect(
            x: view.bounds.width - sliderWidth - rightMargin,
            y: (view.bounds.height - sliderHeight) / 2,
            width: sliderWidth,
            height: sliderHeight
        )
        slider.autoresizingMask = [.flexibleLeftMargin, .flexibleTopMargin, .flexibleBottomMargin]
        slider.value = 0.0
        slider.addTarget(self, action: #selector(sliderValueChanged), for: .valueChanged)
        
        // Rotate slider to be vertical (90 degrees counterclockwise)
        slider.transform = CGAffineTransform(rotationAngle: -.pi / 2)
        
        view.addSubview(slider) // Add to main view, not contentView
    }
    
    @objc private func sliderValueChanged() {
        // Map slider value (0-1) to scroll position
        let maxOffset = max(scrollView.contentSize.height - scrollView.bounds.height + scrollView.contentInset.bottom, 0)
        let targetOffset = CGFloat(slider.value) * maxOffset
        
        scrollView.setContentOffset(CGPoint(x: 0, y: targetOffset), animated: false)
    }
    
    private func setupContacts() {
        let contacts = [
            ("A", ["Alice Anderson", "Andrew Adams", "Amy Armstrong"]),
            ("B", ["Bob Brown", "Bella Brooks", "Brandon Bell"]),
            ("C", ["Charlie Cooper", "Chloe Collins", "Cameron Clark"]),
            ("D", ["David Davis", "Diana Douglas", "Daniel Duncan"]),
            ("E", ["Emma Evans", "Ethan Edwards", "Emily Ellis"]),
            ("F", ["Frank Fisher", "Fiona Foster", "Felix Freeman"]),
            ("G", ["George Gray", "Grace Gibson", "Gabriel Grant"]),
            ("H", ["Henry Hall", "Hannah Hayes", "Hugo Harris"]),
            ("I", ["Isaac Ingram", "Isabella Irving", "Ian Ibarra"]),
            ("J", ["Jack Johnson", "Julia Jones", "James Jackson"]),
            ("K", ["Kevin King", "Kate Kennedy", "Kyle Knight"]),
            ("L", ["Leo Lewis", "Luna Lopez", "Lucas Lee"]),
            ("M", ["Mason Moore", "Mia Martin", "Max Mitchell"]),
            ("N", ["Noah Nelson", "Nora Nelson", "Nathan Newman"]),
            ("O", ["Oliver Owen", "Olivia Owens", "Oscar O'Brien"]),
            ("P", ["Peter Parker", "Penny Phillips", "Paul Patterson"]),
            ("Q", ["Quinn Quick", "Quincy Quade"]),
            ("R", ["Ryan Roberts", "Ruby Robinson", "Richard Reed"]),
            ("S", ["Samuel Smith", "Sophia Stevens", "Sebastian Scott"]),
            ("T", ["Thomas Turner", "Tara Taylor", "Tyler Thompson"]),
            ("U", ["Uma Underwood", "Ulysses Urban"]),
            ("V", ["Victor Vaughn", "Violet Vance", "Vincent Villa"]),
            ("W", ["William White", "Willow Walker", "Wesley Woods"]),
            ("X", ["Xavier Xu", "Xena Xiang"]),
            ("Y", ["Yara Young", "Yasmin York", "Yuri Yates"]),
            ("Z", ["Zoe Zhang", "Zachary Zimmerman", "Zara Zane"])
        ]
        
        var y: CGFloat = 10 // Start closer to top since no slider/label at top
        
        for (section, names) in contacts {
            // Section Header
            let header = UILabel(frame: CGRect(x: 20, y: y, width: view.bounds.width - 40, height: 30))
            header.text = section
            header.font = .systemFont(ofSize: 20, weight: .bold)
            header.textColor = .label
            contentView.addSubview(header)
            y += 35
            
            // Contacts in section
            for name in names {
                let contactCell = createContactCell(name: name, y: y)
                contentView.addSubview(contactCell)
                y += 60
            }
            
            y += 10 // Extra spacing between sections
        }
        
        y += 100 // Bottom padding
        contentView.frame = CGRect(x: 0, y: 0, width: view.bounds.width, height: y)
        scrollView.contentSize = contentView.frame.size
    }
    
    private func createContactCell(name: String, y: CGFloat) -> UIView {
        let cell = UIView(frame: CGRect(x: 10, y: y, width: view.bounds.width - 20, height: 50))
        cell.backgroundColor = .clear
        cell.layer.cornerRadius = 16
        cell.layer.cornerCurve = .continuous
        cell.clipsToBounds = false // Allow shadow
        
        // Glass blur
        let blurEffect = UIBlurEffect(style: .systemUltraThinMaterial)
        let blurView = UIVisualEffectView(effect: blurEffect)
        blurView.frame = cell.bounds
        blurView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        blurView.alpha = 0.4
        blurView.layer.cornerRadius = 16
        blurView.clipsToBounds = true
        cell.addSubview(blurView)
        
        // Border
        cell.layer.borderColor = UIColor.separator.cgColor
        cell.layer.borderWidth = 0.5
        
        // 3D Glass Effect
        cell.layer.shadowColor = UIColor.black.cgColor
        cell.layer.shadowOpacity = 0.08
        cell.layer.shadowOffset = CGSize(width: 0, height: 2)
        cell.layer.shadowRadius = 6
        
        // Avatar circle
        let avatar = UIView(frame: CGRect(x: 10, y: 10, width: 30, height: 30))
        avatar.backgroundColor = .systemBlue.withAlphaComponent(0.3)
        avatar.layer.cornerRadius = 15
        cell.addSubview(avatar)
        
        let initials = UILabel(frame: avatar.bounds)
        initials.text = String(name.prefix(1))
        initials.textAlignment = .center
        initials.font = .systemFont(ofSize: 14, weight: .semibold)
        initials.textColor = .systemBlue
        avatar.addSubview(initials)
        
        // Name label
        let nameLabel = UILabel(frame: CGRect(x: 50, y: 0, width: cell.bounds.width - 60, height: 50))
        nameLabel.text = name
        nameLabel.font = .systemFont(ofSize: 16, weight: .medium)
        nameLabel.textColor = .label
        cell.addSubview(nameLabel)
        
        return cell
    }
}

// MARK: - UIScrollViewDelegate

extension ContactsViewController: UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        // Update slider position when user scrolls manually
        let maxOffset = max(scrollView.contentSize.height - scrollView.bounds.height + scrollView.contentInset.bottom, 0)
        
        guard maxOffset > 0 else { return }
        
        let currentOffset = scrollView.contentOffset.y + scrollView.contentInset.top
        let progress = currentOffset / maxOffset
        
        // Update slider without triggering valueChanged action
        slider.value = Float(max(0, min(1, progress)))
    }
}
