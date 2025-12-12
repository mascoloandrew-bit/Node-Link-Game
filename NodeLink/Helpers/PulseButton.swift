//
//  PulseButton.swift
//  ConnectEm
//
//  Created by Andrew Mascolo on 1/2/24.
//

import UIKit

class PulseButton: UIButton {
	var animate: Bool = false {
		didSet {
			animateView()
		}
	}
	
	func animateView() {
		let pulseAnimation = CABasicAnimation(keyPath: #keyPath(CALayer.opacity))
		pulseAnimation.duration = 1.5
		pulseAnimation.fromValue = 0
		pulseAnimation.toValue = 1
		pulseAnimation.timingFunction = CAMediaTimingFunction(name: CAMediaTimingFunctionName.easeInEaseOut)
		pulseAnimation.autoreverses = true
		pulseAnimation.repeatCount = .greatestFiniteMagnitude
		
		self.layer.add(pulseAnimation, forKey: "animateOpacity")
	}
	
}
