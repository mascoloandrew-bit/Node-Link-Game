//
//  Extensions.swift
//  NodeLink
//
//  Created by Andrew Mascolo on 8/31/23.
//

import UIKit

extension Double {
	var degToRad: Double {
		return self * 0.0174533
	}
}

func delay(_ delay:Double, closure:@escaping ()->()) {
	DispatchQueue.main.asyncAfter(
		deadline: DispatchTime.now() + Double(Int64(delay * Double(NSEC_PER_SEC))) / Double(NSEC_PER_SEC),
		execute: closure)
}

extension UILabel {
	func addBorder() {
		self.layer.cornerRadius = 5
		self.layer.borderWidth = 1
		self.layer.borderColor = UIColor.white.cgColor
		self.backgroundColor = UIColor(white: 0.55, alpha: 0.85)
		self.clipsToBounds = true
	}
}

extension UIView {
	func addSubviews(_ views: [UIView]) {
		views.forEach({ addSubview($0) })
	}
}

extension UIStackView {
	func addArrangedSubviews(_ views: [UIView]) {
		views.forEach({ addArrangedSubview($0) })
	}
}

extension String {

	func widthOfString(usingFont font: UIFont) -> CGFloat {
		let fontAttributes = [NSAttributedString.Key.font: font]
		let size = self.size(withAttributes: fontAttributes)
		return size.width
	}

	func heightOfString(usingFont font: UIFont) -> CGFloat {
		let fontAttributes = [NSAttributedString.Key.font: font]
		let size = self.size(withAttributes: fontAttributes)
		return size.height
	}

	func sizeOfString(usingFont font: UIFont) -> CGSize {
		let fontAttributes = [NSAttributedString.Key.font: font]
		return self.size(withAttributes: fontAttributes)
	}
}
