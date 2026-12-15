//
//  ViewController.swift
//  PaymentBillDemo
//
//  Created by Hareram on 03/11/26.
//

import UIKit

class ViewController: UIViewController {
    
    @IBOutlet weak var billMBV: UIView!
    @IBOutlet weak var billMBVHeightConstrnt: NSLayoutConstraint!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.view.backgroundColor = UIColor.white //UIColor(red: 244/255.0, green: 241/255.0, blue: 222/255.0, alpha: 0.95)
        billMBV.backgroundColor = UIColor.white
        //UIColor(red: 180/255.0, green: 165/255.0, blue: 145/255.0, alpha: 1.0)
        
        setupTicketView()
        
//        setupPaySlipView()
        
    }
    
    
    func animatedView(view: UIView){
        
        view.applyTransition(type: .moveIn, subtype: .fromBottom, duration: 1.5, timingFunction: .easeInEaseOut) {
            print("Bottom animation is done.....")
        }
        
    }
    
}

extension ViewController{
    
    //MARK: ---------------- CUSTOM TICKET
    private func setupTicketView(){
        
        let paySlipView = TicketCustomView()
        paySlipView.layer.shadowColor = UIColor.black.cgColor
        paySlipView.layer.shadowOpacity = 0.3
        paySlipView.layer.shadowOffset = CGSize(width: 0, height: 2)
        paySlipView.layer.shadowRadius = 4
        paySlipView.backgroundColor = .clear
        paySlipView.billBackgroundColor = UIColor.white //UIColor(red: 180/255.0, green: 155/255.0, blue: 140/255.0, alpha: 0.3)
        paySlipView.lineBgColor = UIColor.lightGray
        self.billMBV.addSubview(paySlipView)
        
        
        //----------------------
        paySlipView.translatesAutoresizingMaskIntoConstraints = false
        
        
        //--------------------
        paySlipView.cornerSize = CGSize(width: 24, height: 24)
        paySlipView.setCornerSide = [.bottomLeft, .bottomRight]
        
        
        NSLayoutConstraint.activate([
            paySlipView.topAnchor.constraint(equalTo: self.billMBV.topAnchor, constant: 30),
            paySlipView.leadingAnchor.constraint(equalTo: self.billMBV.leadingAnchor, constant: 19),
            paySlipView.trailingAnchor.constraint(equalTo: self.billMBV.trailingAnchor, constant: -19),
            paySlipView.bottomAnchor.constraint(equalTo: self.billMBV.bottomAnchor, constant: -20)
        ])
        
        
        let operatorInfo = TicketCustomView.OperatorInfo(
            title: "Authorized Details",
            name: "Name of person!",
            image: UIImage(systemName: "person.crop.circle.fill"),
            badge: UIImage(systemName: "lock.badge.clock"))
        
        paySlipView.configure(
            packageTitle: "Package",
            package: "Pass is validity Membership for 12 months",
            startDate: (title: "Start Date", value: "06/24"),
            validUpto: (title: "Valid Upto", value: "06/25"),
            timing: (title: "Timing", value: "10:00 to 11:00"),
            location: (title: "Location", value: "Location is write here!"),
            operatorInfo: operatorInfo,
            tags: ["abc", "xyz", "+3Etc"],
            showsDirectionsButton: true,
            directionTitle: "location link hesr!",
            directionIndicateImage: UIImage(systemName: "location.viewfinder"),
            qrString: "Scan the QR code to access the owner premises.",
            footer: "Scan the QR code to access the owner premises."
        )
        
        
        /*
        paySlipView.configure(
            packageTitle: "Package",
            package: "Pass is validity Membership for 12 months",
            startDate: (title: "Start Date", value: "06/24"),
            validUpto: (title: "Valid Upto", value: "06/25"),
            timing: (title: "Timing", value: "10:00 to 11:00"),
            location: (title: "Location", value: "Location is write here!"),
            operatorInfo: operatorInfo,
            tags: ["abc", "xyz", "+3Etc"],
            showsDirectionsButton: true,
            directionTitle: "location link hesr!",
            directionIndicateImage: UIImage(systemName: "location.viewfinder"),
            qrString: "Scan the QR code to access the owner premises.",
            footer: "Scan the QR code to access the owner premises."
        )
        */
        
        
        debugPrint("preferredContentHeight: ",paySlipView.preferredContentHeight)
        
        //--------------- View Animated
        self.animatedView(view: paySlipView)
        
        self.view.setNeedsLayout()
        
    }
    
    
}


extension ViewController{
    
    private func setupPaySlipView(){
        
        let paySlipView = BillingView()
        paySlipView.layer.shadowColor = UIColor.black.cgColor
        paySlipView.layer.shadowOpacity = 0.3
        paySlipView.layer.shadowOffset = CGSize(width: 0, height: 2)
        paySlipView.layer.shadowRadius = 4
        paySlipView.backgroundColor = .clear
        paySlipView.billBackgroundColor = UIColor.green.withAlphaComponent(0.5) //UIColor(red: 180/255.0, green: 155/255.0, blue: 140/255.0, alpha: 0.3)
        paySlipView.lineBgColor = UIColor.lightGray
        self.billMBV.addSubview(paySlipView)
        
        
        //----------------------
        paySlipView.translatesAutoresizingMaskIntoConstraints = false
        
        //--------------------
        paySlipView.cornerSize = CGSize(width: 24, height: 24)
        paySlipView.setCornerSide = [.bottomLeft, .bottomRight]
        
        
        NSLayoutConstraint.activate([
            paySlipView.topAnchor.constraint(equalTo: self.billMBV.topAnchor, constant: 30),
            paySlipView.leadingAnchor.constraint(equalTo: self.billMBV.leadingAnchor, constant: 19),
            paySlipView.trailingAnchor.constraint(equalTo: self.billMBV.trailingAnchor, constant: -19),
            paySlipView.bottomAnchor.constraint(equalTo: self.billMBV.bottomAnchor, constant: -20)
        ])
        
        
        let operatorInfo = BillingView.OperatorInfo(
            title: "Authorized Details",
            name: "Name of person!",
            image: UIImage(systemName: "person.crop.circle.fill"),
            badge: UIImage(systemName: "lock.badge.clock"))
        
        
        paySlipView.configure(
            packageTitle: "Package",
            package: "Pass is validity Membership for 12 months",
            startDate: (title: "Start Date", value: "06/24"),
            validUpto: (title: "Valid Upto", value: "06/25"),
            timing: (title: "Timing", value: "10:00 to 11:00"),
            location: (title: "Location", value: "Location is write here!"),
            operatorInfo: operatorInfo,
            tags: ["abc", "xyz", "+3Etc"],
            showsDirectionsButton: true,
            directionTitle: "location link hesr!",
            directionIndicateImage: UIImage(systemName: "location.viewfinder"),
            qrString: "Scan the QR code to access the owner premises.",
            footer: "Scan the QR code to access the owner premises."
        )
        
        
        //--------------- View Animated
        self.animatedView(view: paySlipView)
        
        self.billMBVHeightConstrnt.constant = paySlipView.preferredContentHeight
        self.view.setNeedsLayout()
        
    }
    
}
