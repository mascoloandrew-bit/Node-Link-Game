//
//  StatsCell.swift
//  NodeLink
//
//  Created by Andrew Mascolo on 9/3/23.
//

import UIKit

class StatsCell: UITableViewCell {

	@IBOutlet weak var indexLabel: UILabel!
	@IBOutlet weak var bestTimeLabel: UILabel!
	@IBOutlet weak var attemptsLabel: UILabel!
	
	var level: Level? {
		didSet {
			guard let level = level else { return }
			if level.bestTime == 0 {
				bestTimeLabel?.text = "----"
			} else {
				bestTimeLabel?.text = String(format: "%02.2f", level.bestTime)
			}
			attemptsLabel?.text = level.attempts.description
		}
	}

}
