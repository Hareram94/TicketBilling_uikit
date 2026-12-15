//
//  TapView.swift
//  PaymentBillDemo
//
//  Created by Hareram on 03/11/26.
//

import UIKit


class TagViewHelper {
    
    static func createTagView(tags: [String]) -> UIView {
        let tagStackView = UIStackView()
        tagStackView.axis = .horizontal
        tagStackView.spacing = 5
        tagStackView.translatesAutoresizingMaskIntoConstraints = false

        for tag in tags {
            let tagBackgroundView = UIView()
            tagBackgroundView.backgroundColor = UIColor.black
            tagBackgroundView.layer.cornerRadius = 6
            tagBackgroundView.layer.masksToBounds = true
            tagBackgroundView.translatesAutoresizingMaskIntoConstraints = false
            tagBackgroundView.addGradient(colors: [UIColor(red: 22.0/255.0, green: 26.0/255.0, blue: 27.0/255.0, alpha: 1.0), UIColor(red: 27.0/255.0, green: 47.0/255.0, blue: 76.0/255.0, alpha: 1.0)], locations: [0,1], startPoint: CGPoint(x: 0, y: 1), endPoint: CGPoint(x: 0, y: 0), cornerRadius: 6)

            let tagLabel = UILabel()
            tagLabel.text = tag
            tagLabel.font = UIFont.systemFont(ofSize: 9.0, weight: .semibold)
            tagLabel.textColor = UIColor.white
            tagLabel.textAlignment = .center
            tagLabel.translatesAutoresizingMaskIntoConstraints = false

            tagBackgroundView.addSubview(tagLabel)

            NSLayoutConstraint.activate([
                tagLabel.leadingAnchor.constraint(equalTo: tagBackgroundView.leadingAnchor, constant: 8),
                tagLabel.trailingAnchor.constraint(equalTo: tagBackgroundView.trailingAnchor, constant: -8),
                tagLabel.topAnchor.constraint(equalTo: tagBackgroundView.topAnchor, constant: 4),
                tagLabel.bottomAnchor.constraint(equalTo: tagBackgroundView.bottomAnchor, constant: -4)
            ])

            tagStackView.addArrangedSubview(tagBackgroundView)
        }

        return tagStackView
    }
}


extension UIView{
    
    func addGradient(
        colors: [UIColor] = [.blue, .white],
        locations: [NSNumber] = [0, 1],
        startPoint: CGPoint = CGPoint(x: 0.0, y: 1.0),
        endPoint: CGPoint = CGPoint(x: 1.0, y: 1.0),
        cornerRadius: CGFloat = 0.0
    ) {
        DispatchQueue.main.async {
            self.layer.sublayers?
                .filter { $0.name == "addGradient" }
                .forEach { $0.removeFromSuperlayer() }
            
            let gradient = CAGradientLayer()
            gradient.name = "addGradient"
            gradient.frame = self.bounds
            gradient.colors = colors.map { $0.cgColor }
            gradient.locations = locations
            gradient.startPoint = startPoint
            gradient.endPoint = endPoint
            
            if let imageView = self as? UIImageView {
                imageView.layer.mask = gradient // Set gradient as mask
            } else {
                self.layer.insertSublayer(gradient, at: 0)
            }
            
            self.layer.cornerRadius = cornerRadius
            self.layer.masksToBounds = true
        }
    }
    
}

extension UIView {
    
    func applyTransition(type: CATransitionType = .moveIn,
                         subtype: CATransitionSubtype = .fromTop,
                         duration: TimeInterval = 0.8,
                         timingFunction: CAMediaTimingFunctionName = .easeInEaseOut,
                         completion: (() -> Void)? = nil) {
        let transition = CATransition()
        transition.duration = duration
        transition.timingFunction = CAMediaTimingFunction(name: timingFunction)
        transition.type = type
        transition.subtype = subtype
        self.layer.add(transition, forKey: "customTransition")
        
        // Ensure the completion block is executed on the main thread
        if let completion = completion {
            DispatchQueue.main.asyncAfter(deadline: .now() + duration, execute: completion)
        }
    }
    
}


