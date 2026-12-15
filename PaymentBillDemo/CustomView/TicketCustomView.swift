//
//  TicketCustomView.swift
//  PaymentBillDemo
//
//  Created by Hareram on 14/11/26.
//

import UIKit


// MARK: - TicketCustomView

final class TicketCustomView: UIView {

    private let scrollView = UIScrollView()
    private let contentView = TicketBackgroundView()
    private let lineSubView = UIView()

    private let rootStackView = UIStackView()

    private let topTitleView = UIView()
    private let startView = UIView()
    private let customerDatailsView = UIView()
    private let addressMView = UIView()

    private let packageTitleLabel = UILabel()
    private let packageLabel = UILabel()
    private let operatorDetailTitleLabel = UILabel()
    private let operatorNameLabel = UILabel()
    private let operatorImageView = UIImageView()
    private let operatorBadgeImageView = UIImageView(image: UIImage(systemName: "plus.circle"))
    private let nextImageView = UIImageView(image: UIImage(systemName: "arrowshape.right.circle"))
    private let qrCodeImageView = UIImageView()
    private let locBtn = UIButton(type: .custom)
    private let footerLabel = UILabel()

    private var startDateLabl = UILabel()
    private var validUptoLabel = UILabel()
    private var timingLabel = UILabel()
    private var locationLabel = UILabel()

    private var tagsLabel: UIStackView = TagViewHelper.createTagView(tags: []) as! UIStackView

    private static let ciContext = CIContext()

    // MARK: - Tags

    private var trainerTags: [String]? {
        didSet {
            updateTagView()
            self.setNeedsLayout()
        }
    }

    private func updateTagView() {

        // Remove existing arranged subviews
        tagsLabel.arrangedSubviews.forEach { view in
            tagsLabel.removeArrangedSubview(view)
            view.removeFromSuperview()
        }

        guard let tags = trainerTags else { return }

        for tag in tags {
            let tagView = TagViewHelper.createTagView(tags: [tag])
            tagsLabel.addArrangedSubview(tagView)
        }
    }

    // MARK: - Detail texts

    private var startDate: (title: String, value: String)? {
        didSet {
            startDateLabl.numberOfLines = 0
            startDateLabl.attributedText = createDetailAttributedString(
                title: (startDate?.title ?? ""),
                value: (startDate?.value ?? "")
            )
            self.setNeedsLayout()
        }
    }

    private var validUptoDate: (title: String, value: String)? {
        didSet {
            validUptoLabel.numberOfLines = 0
            validUptoLabel.attributedText = createDetailAttributedString(
                title: (validUptoDate?.title ?? ""),
                value: (validUptoDate?.value ?? "")
            )
            
            self.updateValidityConstraints()
            self.setNeedsLayout()
        }
        
    }

    private func updateValidityConstraints() {
        // Remove any existing constraint that uses a multiplier
        if let existingConstraint = startView.constraints.first(where: {
            ($0.firstItem as? UILabel) == startDateLabl && $0.firstAttribute == .width
        }) {
            startView.removeConstraint(existingConstraint)
        }

        // Determine the multiplier based on the validUptoLabel text
        let trimmedText = validUptoLabel.text?.trimmingCharacters(in: .whitespacesAndNewlines)
        let isValidUptoEmpty = trimmedText?.isEmpty ?? true
        let multiplier: CGFloat = isValidUptoEmpty ? 1.0 : 0.5

        // Recreate width constraint with new multiplier
        let newWidthConstraint = startDateLabl.widthAnchor.constraint(equalTo: startView.widthAnchor, multiplier: multiplier)
        newWidthConstraint.isActive = true

        // Show/hide validUptoLabel as needed
        validUptoLabel.isHidden = isValidUptoEmpty
    }

    private var timingTxt: (title: String, value: String)? {
        didSet {
            timingLabel.numberOfLines = 0
            timingLabel.attributedText = createDetailAttributedString(
                title: (timingTxt?.title ?? ""),
                value: (timingTxt?.value ?? "")
            )
            self.setNeedsLayout()
        }
    }

    private var locationTxt: (title: String, value: String)? {
        didSet {
            locationLabel.numberOfLines = 0
            locationLabel.attributedText = createDetailAttributedString(
                title: (locationTxt?.title ?? ""),
                value: (locationTxt?.value ?? "")
            )
            self.setNeedsLayout()
        }
    }

    // MARK: - Appearance Configuration

    var setCornerSide: UIRectCorner? = .allCorners {
        didSet { applyCornerStyle() }
    }

    var cornerSize: CGSize = CGSize(width: 12, height: 12) {
        didSet { applyCornerStyle() }
    }

    private var showsDirectionsButton = true {
        didSet {
            locBtn.isHidden = !showsDirectionsButton
            setNeedsLayout()
        }
    }

    var billBackgroundColor: UIColor? = UIColor.white {
        didSet { contentView.fillColor = billBackgroundColor ?? .clear }
    }

    var lineBgColor: UIColor? = UIColor.darkGray {
        didSet { contentView.dashColor = lineBgColor }
    }

    /// A scroll view's layer mask would scroll with the content, so corners use cornerRadius instead.
    private func applyCornerStyle() {
        let corners = setCornerSide ?? .allCorners
        var mask: CACornerMask = []
        if corners.contains(.topLeft)     { mask.insert(.layerMinXMinYCorner) }
        if corners.contains(.topRight)    { mask.insert(.layerMaxXMinYCorner) }
        if corners.contains(.bottomLeft)  { mask.insert(.layerMinXMaxYCorner) }
        if corners.contains(.bottomRight) { mask.insert(.layerMaxXMaxYCorner) }

        scrollView.layer.cornerRadius = cornerSize.width
        scrollView.layer.maskedCorners = mask
        scrollView.clipsToBounds = true
    }

    /// Full height needed to show all content without scrolling.
    /// In the host, cap it: min(billingView.preferredContentHeight, availableHeight)
    var preferredContentHeight: CGFloat {

        layoutIfNeeded()

        let targetWidth = bounds.width > 0
        ? bounds.width
        : UIScreen.main.bounds.width - 40

        let fittingSize = contentView.systemLayoutSizeFitting(
            CGSize(
                width: targetWidth,
                height: UIView.layoutFittingCompressedSize.height
            ),
            withHorizontalFittingPriority: .required,
            verticalFittingPriority: .fittingSizeLevel
        )

        return fittingSize.height
    }

    // MARK: - Initialization

    override init(frame: CGRect) {
        super.init(frame: frame)
        self.backgroundColor = .clear
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        self.backgroundColor = .clear
        setupUI()
    }

    private func setupUI() {

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.alwaysBounceVertical = false          // bounce only when content overflows
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.showsVerticalScrollIndicator = false
        scrollView.contentInsetAdjustmentBehavior = .never

        contentView.translatesAutoresizingMaskIntoConstraints = false
        contentView.fillColor = billBackgroundColor ?? .clear
        contentView.dashColor = lineBgColor

        addSubview(scrollView)
        scrollView.addSubview(contentView)

        NSLayoutConstraint.activate([
            // Scroll view fills the card
            scrollView.topAnchor.constraint(equalTo: topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: bottomAnchor),

            // Content defines the scrollable area
            contentView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),

            // Vertical scrolling only
            contentView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor)
        ])

        applyCornerStyle()
        setupContent()
    }

    private func setupContent() {

        rootStackView.axis = .vertical
        rootStackView.spacing = 15
        rootStackView.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(rootStackView)

        NSLayoutConstraint.activate([
            rootStackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            rootStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            rootStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            rootStackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20)
        ])

        setupHeaderView()
        setupDateView()
        setupOperatorView()
        setupSeparatorView()
        setupAddressView()
        setupFooterView()
        
    }

    private func setupHeaderView() {

        topTitleView.backgroundColor = UIColor.clear

        packageTitleLabel.font = UIFont.systemFont(ofSize: 12.0, weight: .semibold)
        packageTitleLabel.textColor = UIColor.darkGray

        packageLabel.font = UIFont.systemFont(ofSize: 18.0, weight: .medium)
        packageLabel.textColor = UIColor.black
        packageLabel.numberOfLines = 0

        packageTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        packageLabel.translatesAutoresizingMaskIntoConstraints = false

        topTitleView.addSubview(packageTitleLabel)
        topTitleView.addSubview(packageLabel)

        rootStackView.addArrangedSubview(topTitleView)

        NSLayoutConstraint.activate([
            packageTitleLabel.topAnchor.constraint(equalTo: topTitleView.topAnchor, constant: 10),
            packageTitleLabel.leadingAnchor.constraint(equalTo: topTitleView.leadingAnchor, constant: 1),
            packageTitleLabel.trailingAnchor.constraint(equalTo: topTitleView.trailingAnchor, constant: -1),
            packageLabel.topAnchor.constraint(equalTo: packageTitleLabel.bottomAnchor, constant: 1),
            packageLabel.leadingAnchor.constraint(equalTo: topTitleView.leadingAnchor, constant: 1),
            packageLabel.trailingAnchor.constraint(equalTo: topTitleView.trailingAnchor, constant: -1),
            packageLabel.bottomAnchor.constraint(equalTo: topTitleView.bottomAnchor, constant: -10)
        ])
    }
    
    
    // MARK: ------ Date View

    private func setupDateView() {

        startDateLabl.backgroundColor = UIColor.clear
        startDateLabl.textAlignment = .left
        startDateLabl.numberOfLines = 0

        validUptoLabel.backgroundColor = UIColor.clear
        validUptoLabel.textAlignment = .right
        validUptoLabel.numberOfLines = 0

        startDateLabl.translatesAutoresizingMaskIntoConstraints = false
        validUptoLabel.translatesAutoresizingMaskIntoConstraints = false

        startView.backgroundColor = UIColor.clear

        startView.addSubview(startDateLabl)
        startView.addSubview(validUptoLabel)

        rootStackView.addArrangedSubview(startView)

        NSLayoutConstraint.activate([
            startDateLabl.topAnchor.constraint(equalTo: startView.topAnchor, constant: 10),
            startDateLabl.leadingAnchor.constraint(equalTo: startView.leadingAnchor, constant: 1),
            startDateLabl.widthAnchor.constraint(equalTo: startView.widthAnchor, multiplier: 0.5),
            startDateLabl.bottomAnchor.constraint(equalTo: startView.bottomAnchor, constant: -10),
            validUptoLabel.topAnchor.constraint(equalTo: startDateLabl.topAnchor, constant: 0),
            validUptoLabel.leadingAnchor.constraint(equalTo: startDateLabl.trailingAnchor, constant: 1),
            validUptoLabel.trailingAnchor.constraint(equalTo: startView.trailingAnchor, constant: -1),
            validUptoLabel.bottomAnchor.constraint(equalTo: startDateLabl.bottomAnchor, constant: 0)
        ])
    }

    // MARK: - Operator View

    private func setupOperatorView() {

        customerDatailsView.backgroundColor = UIColor.clear

        operatorImageView.contentMode = .scaleAspectFill
        operatorImageView.layer.cornerRadius = 25
        operatorImageView.clipsToBounds = true

        operatorDetailTitleLabel.font = UIFont.systemFont(ofSize: 12.0, weight: .semibold)
        operatorDetailTitleLabel.textColor = UIColor.darkGray
        operatorDetailTitleLabel.numberOfLines = 0

        operatorNameLabel.font = UIFont.systemFont(ofSize: 18.0, weight: .medium)
        operatorNameLabel.textColor = UIColor.black
        operatorNameLabel.numberOfLines = 2

        operatorBadgeImageView.contentMode = .scaleAspectFill
        operatorBadgeImageView.layer.cornerRadius = 10
        operatorBadgeImageView.clipsToBounds = true

        nextImageView.contentMode = .scaleAspectFill
        nextImageView.layer.cornerRadius = 15
        nextImageView.clipsToBounds = true

        [
            operatorDetailTitleLabel,
            operatorImageView,
            operatorNameLabel,
            operatorBadgeImageView,
            nextImageView,
            tagsLabel
        ].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        customerDatailsView.addSubview(operatorDetailTitleLabel)
        customerDatailsView.addSubview(operatorImageView)
        customerDatailsView.addSubview(operatorNameLabel)
        customerDatailsView.addSubview(operatorBadgeImageView)
        customerDatailsView.addSubview(nextImageView)
        customerDatailsView.addSubview(tagsLabel)

        rootStackView.addArrangedSubview(customerDatailsView)

        NSLayoutConstraint.activate([
            operatorDetailTitleLabel.leadingAnchor.constraint(equalTo: customerDatailsView.leadingAnchor, constant: 0),
            operatorDetailTitleLabel.topAnchor.constraint(equalTo: customerDatailsView.topAnchor, constant: 2),

            operatorImageView.leadingAnchor.constraint(equalTo: customerDatailsView.leadingAnchor, constant: 0),
            operatorImageView.topAnchor.constraint(equalTo: operatorDetailTitleLabel.bottomAnchor, constant: 12),
            operatorImageView.widthAnchor.constraint(equalToConstant: 50),
            operatorImageView.heightAnchor.constraint(equalToConstant: 50),

            operatorNameLabel.leadingAnchor.constraint(equalTo: operatorImageView.trailingAnchor, constant: 10),
            operatorNameLabel.topAnchor.constraint(equalTo: operatorImageView.topAnchor),

            operatorBadgeImageView.leadingAnchor.constraint(equalTo: operatorNameLabel.trailingAnchor, constant: 2),
            operatorBadgeImageView.topAnchor.constraint(equalTo: operatorNameLabel.topAnchor, constant: 2),
            operatorBadgeImageView.widthAnchor.constraint(equalToConstant: 20),
            operatorBadgeImageView.heightAnchor.constraint(equalToConstant: 20),
            operatorBadgeImageView.trailingAnchor.constraint(lessThanOrEqualTo: nextImageView.leadingAnchor, constant: -10),

            nextImageView.widthAnchor.constraint(equalToConstant: 30),
            nextImageView.heightAnchor.constraint(equalToConstant: 30),
            nextImageView.trailingAnchor.constraint(equalTo: customerDatailsView.trailingAnchor, constant: -12),
            nextImageView.centerYAnchor.constraint(equalTo: operatorImageView.centerYAnchor),

            tagsLabel.leadingAnchor.constraint(equalTo: operatorImageView.trailingAnchor, constant: 10),
            tagsLabel.topAnchor.constraint(equalTo: operatorNameLabel.bottomAnchor, constant: 5),
            tagsLabel.trailingAnchor.constraint(lessThanOrEqualTo: nextImageView.leadingAnchor, constant: -5),
            tagsLabel.bottomAnchor.constraint(equalTo: customerDatailsView.bottomAnchor, constant: -10)
        ])
    }

    // MARK: - Separator View

    private func setupSeparatorView() {

        let lineMView = UIView()
        lineMView.backgroundColor = UIColor.clear

        lineSubView.tag = 101
        lineSubView.translatesAutoresizingMaskIntoConstraints = false
        lineSubView.backgroundColor = UIColor.clear
        lineMView.addSubview(lineSubView)

        rootStackView.addArrangedSubview(lineMView)
        contentView.notchAnchorView = lineSubView

        NSLayoutConstraint.activate([
            lineSubView.leadingAnchor.constraint(equalTo: lineMView.leadingAnchor, constant: 2),
            lineSubView.trailingAnchor.constraint(equalTo: lineMView.trailingAnchor, constant: -1),
            lineSubView.heightAnchor.constraint(equalToConstant: 30.0),
            lineSubView.topAnchor.constraint(equalTo: lineMView.topAnchor, constant: 2),
            lineSubView.bottomAnchor.constraint(equalTo: lineMView.bottomAnchor, constant: -2)
        ])
    }

    // MARK: - Address View

    private func setupAddressView() {

        addressMView.backgroundColor = UIColor.clear

        // QR Code
        qrCodeImageView.contentMode = .scaleAspectFit
        qrCodeImageView.isAccessibilityElement = false
        qrCodeImageView.accessibilityIgnoresInvertColors = true

        // Get Direction button
        locBtn.backgroundColor = UIColor.clear
        locBtn.setTitleColor(UIColor(red: 73/255.0, green: 129/255.0, blue: 242/255.0, alpha: 1), for: .normal)
        locBtn.titleLabel?.font = UIFont.systemFont(ofSize: 12.0, weight: .semibold)
        // Force right-to-left layout so the image sits after the title
        locBtn.semanticContentAttribute = .forceRightToLeft
        locBtn.imageEdgeInsets = UIEdgeInsets(top: 0, left: 8, bottom: 0, right: -8)
        locBtn.titleEdgeInsets = UIEdgeInsets(top: 0, left: 1, bottom: 0, right: -8)

        locBtn.isAccessibilityElement = true
        locBtn.accessibilityTraits = .button
        locBtn.accessibilityLabel = "Get Directions"

        timingLabel.translatesAutoresizingMaskIntoConstraints = false
        locationLabel.translatesAutoresizingMaskIntoConstraints = false
        qrCodeImageView.translatesAutoresizingMaskIntoConstraints = false
        locBtn.translatesAutoresizingMaskIntoConstraints = false

        addressMView.addSubview(timingLabel)
        addressMView.addSubview(locationLabel)
        addressMView.addSubview(locBtn)
        addressMView.addSubview(qrCodeImageView)

        rootStackView.addArrangedSubview(addressMView)

        locBtn.isHidden = !showsDirectionsButton

        NSLayoutConstraint.activate([

            // QR Code
            qrCodeImageView.trailingAnchor.constraint(equalTo: addressMView.trailingAnchor, constant: 0),
            qrCodeImageView.topAnchor.constraint(equalTo: addressMView.topAnchor, constant: 10),
            qrCodeImageView.widthAnchor.constraint(equalToConstant: 100),
            qrCodeImageView.heightAnchor.constraint(equalToConstant: 100),

            // Timing and Location
            timingLabel.leadingAnchor.constraint(equalTo: addressMView.leadingAnchor, constant: 1),
            timingLabel.topAnchor.constraint(equalTo: qrCodeImageView.topAnchor, constant: 2),
            timingLabel.trailingAnchor.constraint(equalTo: qrCodeImageView.leadingAnchor, constant: -10),

            locationLabel.leadingAnchor.constraint(equalTo: addressMView.leadingAnchor, constant: 1),
            locationLabel.topAnchor.constraint(equalTo: timingLabel.bottomAnchor, constant: 10),
            locationLabel.trailingAnchor.constraint(equalTo: qrCodeImageView.leadingAnchor, constant: -10),

            locBtn.topAnchor.constraint(equalTo: locationLabel.bottomAnchor, constant: 1),
            locBtn.leadingAnchor.constraint(equalTo: locationLabel.leadingAnchor, constant: 0),
            locBtn.trailingAnchor.constraint(lessThanOrEqualToSystemSpacingAfter: qrCodeImageView.leadingAnchor, multiplier: -12),
            locBtn.heightAnchor.constraint(equalToConstant: 25),
            locBtn.bottomAnchor.constraint(lessThanOrEqualToSystemSpacingBelow: addressMView.bottomAnchor, multiplier: -12)
        ])
    }

    private func setupFooterView() {

        footerLabel.font = UIFont.systemFont(ofSize: 12.0, weight: .semibold)
        footerLabel.textColor = UIColor.darkGray
        footerLabel.textAlignment = .center
        footerLabel.numberOfLines = 0

        rootStackView.addArrangedSubview(footerLabel)
    }

    // MARK: - QR Code Generation

    private func generateQRCode(from string: String) -> UIImage? {

        guard let data = string.data(using: .utf8),
              let filter = CIFilter(name: "CIQRCodeGenerator") else {
            return nil
        }

        filter.setValue(data, forKey: "inputMessage")
        filter.setValue("M", forKey: "inputCorrectionLevel")

        guard let outputImage = filter.outputImage else {
            return nil
        }

        let scaledImage = outputImage.transformed(
            by: CGAffineTransform(scaleX: 10, y: 10)
        )

        guard let cgImage = Self.ciContext.createCGImage(
            scaledImage,
            from: scaledImage.extent
        ) else {
            return nil
        }

        return UIImage(cgImage: cgImage)
    }

    // MARK: - Attributed String

    private func createDetailAttributedString(title: String, value: String) -> NSAttributedString {
        let attributedText = NSMutableAttributedString(
            string: "\(title)\n",
            attributes: [
                .font: UIFont.systemFont(ofSize: 12, weight: .regular),
                .foregroundColor: UIColor.gray
            ]
        )

        attributedText.append(
            NSAttributedString(
                string: "\n",
                attributes: [
                    .font: UIFont.systemFont(ofSize: 10, weight: .regular),
                    .foregroundColor: UIColor.black
                ]
            )
        )

        attributedText.append(
            NSAttributedString(
                string: value,
                attributes: [
                    .font: UIFont.systemFont(ofSize: 18, weight: .bold),
                    .foregroundColor: UIColor.black
                ]
            )
        )

        return attributedText
    }

    // MARK: - Operator Model

    public struct OperatorInfo {

        public var title: String
        public var name: String
        public var image: UIImage?
        public var badge: UIImage?

        public init(
            title: String,
            name: String,
            image: UIImage?,
            badge: UIImage?
        ) {
            self.title = title
            self.name = name
            self.image = image
            self.badge = badge
        }
    }

    // MARK: - Configure

    public func configure(
        packageTitle: String?,
        package: String?,
        startDate: (title: String, value: String)?,
        validUpto: (title: String, value: String)?,
        timing: (title: String, value: String)?,
        location: (title: String, value: String)?,
        operatorInfo: OperatorInfo?,
        tags: [String]?,
        showsDirectionsButton: Bool,
        directionTitle: String?,
        directionIndicateImage: UIImage?,
        qrString: String?,
        footer: String?
    ) {

        // Package
        packageTitleLabel.text = packageTitle
        packageLabel.text = package

        // Date and time
        self.startDate = startDate
        self.validUptoDate = validUpto
        self.timingTxt = timing
        self.locationTxt = location

        // Operator
        operatorDetailTitleLabel.text = operatorInfo?.title
        operatorNameLabel.text = operatorInfo?.name
        operatorImageView.image = operatorInfo?.image
        operatorBadgeImageView.image = operatorInfo?.badge

        // Tags
        self.trainerTags = tags

        // Directions
        self.showsDirectionsButton = showsDirectionsButton
        self.locBtn.setTitle(directionTitle, for: .normal)
        self.locBtn.setImage(directionIndicateImage, for: .normal)

        // QR Code
        if let qrString = qrString, !qrString.isEmpty {
            qrCodeImageView.image = generateQRCode(from: qrString)
        } else {
            qrCodeImageView.image = nil
        }

        // Footer
        footerLabel.text = footer

        // Update layout
        updateValidityConstraints()

        setNeedsLayout()
        layoutIfNeeded()
    }
}


// MARK: - Ticket Background (notches + dashed line, scrolls with content)

fileprivate final class TicketBackgroundView: UIView {

    var fillColor: UIColor = .white {
        didSet { setNeedsDisplay() }
    }

    var dashColor: UIColor? = .darkGray {
        didSet { setNeedsDisplay() }
    }

    /// The separator view the notches / dashed line should be centered on.
    weak var notchAnchorView: UIView?

    /// Notch center Y in this view's coordinates, read at draw time (after layout has finished)
    private var notchCenterY: CGFloat {
        guard let anchor = notchAnchorView, anchor.window != nil || anchor.superview != nil else {
            return 100
        }
        return anchor.convert(CGPoint(x: 0, y: anchor.bounds.midY), to: self).y
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        // Nested stack-view frames settle after this pass; redraw so the notch follows them
        setNeedsDisplay()
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }

    private func commonInit() {
        backgroundColor = .clear
        isOpaque = false
        contentMode = .redraw   // redraw when content height changes
    }

    override func draw(_ rect: CGRect) {
        let w = bounds.width
        let h = bounds.height
        let radius: CGFloat = 34
        let notchCenterY = self.notchCenterY

        let path = UIBezierPath()
        path.move(to: CGPoint(x: 0, y: h))

        // Left notch
        path.addArc(withCenter: CGPoint(x: 0, y: notchCenterY),
                    radius: radius,
                    startAngle: .pi / 2,
                    endAngle: 3 * .pi / 2,
                    clockwise: false)

        path.addLine(to: CGPoint(x: 0, y: 0))
        path.addLine(to: CGPoint(x: w, y: 0))
        path.addLine(to: CGPoint(x: w, y: h))
        path.move(to: CGPoint(x: w, y: h))

        // Right notch
        path.addArc(withCenter: CGPoint(x: w, y: notchCenterY),
                    radius: radius,
                    startAngle: 3 * .pi / 2,
                    endAngle: .pi / 2,
                    clockwise: false)

        path.close()
        fillColor.setFill()
        path.fill()

        // Dashed line
        let dashPath = UIBezierPath()
        dashPath.move(to: CGPoint(x: radius, y: notchCenterY))
        dashPath.addLine(to: CGPoint(x: w - radius, y: notchCenterY))
        dashPath.setLineDash([5, 5], count: 2, phase: 0)
        dashPath.lineWidth = 1
        dashPath.lineCapStyle = .butt
        (dashColor ?? .darkGray).setStroke()
        dashPath.stroke()
    }
}

