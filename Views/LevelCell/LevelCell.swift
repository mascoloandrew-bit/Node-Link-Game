//
//  LevelCell.swift
//  NodeLink
//
//  Created by Andrew Mascolo on 9/2/23.
//

import UIKit

class LevelCell: UICollectionViewCell {

	@IBOutlet weak var backView: UIView!
	@IBOutlet weak var backgroundImageView: UIImageView! {
		didSet {
			backgroundImageView?.image = cardBackgroundImage
		}
	}
	@IBOutlet weak var completionIndicator: UIImageView! {
		didSet {
			completionIndicator?.layer.cornerRadius = (completionIndicator?.frame.width ?? 1) * 0.5
		}
	}
	@IBOutlet weak var levelLabel: UILabel! {
		didSet {
			levelLabel?.adjustsFontSizeToFitWidth = true
		}
	}
	@IBOutlet weak var timeLabel: UILabel!
	
	var overrideLevelLock: Bool = false
	let cardBackgroundImage: UIImage = #imageLiteral(resourceName: "blue_futuristic_background_04")
	var level: Level! {
		didSet {
			completionIndicator?.isHidden = !level.completed
			let bestTime = level.bestTime
			timeLabel?.text = String(format: "%02.2f", bestTime)
			if bestTime == 0 { timeLabel?.text = "--.--" }
			
			self.backView?.backgroundColor = (!level.locked || overrideLevelLock) ? .clear : .lightGray
			self.backgroundImageView?.alpha = (!level.locked || overrideLevelLock) ? 1 : 0.25
		}
	}
	
	var currentLevel: Int = 0 {
		didSet {
			levelLabel?.text = currentLevel.description
		}
	}
	
	func updateBorder(_ isSelected: Bool) {
		self.clipsToBounds = true
		backView?.layer.borderColor = (isSelected ? UIColor.green : UIColor.white).cgColor
		backView?.layer.borderWidth = isSelected ? 4 : 2
		backView?.layer.cornerRadius = 10
	}
	
}
