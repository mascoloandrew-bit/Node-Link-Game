//
//  PaddingLabel.swift
//  NodeLink
//
//  Created by Andrew Mascolo on 8/31/23.
//

import Foundation
import UIKit

@IBDesignable
open class PaddingLabel: UILabel {
	
	@IBInspectable public var rectInsets: UIEdgeInsets = UIEdgeInsets(top: 0, left: 4, bottom: 0, right: 4)
	
	open override func drawText(in rect: CGRect) {
		super.drawText(in: rect.insetBy(dx: (rectInsets.left + rectInsets.right)/2, dy: (rectInsets.top + rectInsets.bottom)/2))
	}
	
	open override var intrinsicContentSize: CGSize {
		let size = super.intrinsicContentSize
		return CGSize(width: size.width + rectInsets.left + rectInsets.right,
					  height: size.height + rectInsets.top + rectInsets.bottom)
	}
}
