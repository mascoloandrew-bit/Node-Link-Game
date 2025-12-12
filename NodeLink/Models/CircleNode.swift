//
//  CircleNode.swift
//  NodeLink
//
//  Created by Andrew Mascolo on 8/31/23.
//

import SpriteKit

class CircleNode: SKShapeNode {
	let label = SKLabelNode()
	
//	let colors:[UIColor] = [.black, UIColor(white: 0.6, alpha: 1), UIColor(white: 0.75, alpha: 1), .white, .cyan, UIColor(red: 0, green: 1, blue: 0.5, alpha: 1), .yellow, .orange, .systemPink]
	let connectionColors:[UIColor] = [
		UIColor(red: 0, green: 0, blue: 0, alpha: 1),		// 0
		UIColor(red: 1, green: 1, blue: 1, alpha: 1), 		// 1
		UIColor(red: 0, green: 0.75, blue: 1, alpha: 1), 	// 2
		UIColor(red: 0, green: 1, blue: 1, alpha: 1), 		// 3
		UIColor(red: 0, green: 1, blue: 0.8, alpha: 1), 	// 4
		UIColor(red: 0, green: 1, blue: 0.4, alpha: 1), 	// 5
		UIColor(red: 0, green: 0.75, blue: 0, alpha: 1), 	// 6
		UIColor(red: 1, green: 0.5, blue: 0.5, alpha: 1), 	// 7
		UIColor(red: 1, green: 0, blue: 0, alpha: 1), 		// 8
	]
	
	var connections: Int = 0
	var connectedNodes: [CircleNode?] = [] {
		didSet {
			checkConnections()
		}
	}
	var radius: CGFloat = 0
	
	convenience init(radius: CGFloat, connections: Int) {
		self.init(circleOfRadius: radius)
		self.connections = connections
		self.radius = radius
		setup()
	}

	func setup() {
		self.name = "Circle Node"
		self.fillColor = UIColor.purple
		self.strokeColor = .white
		self.lineWidth = 2
		
		self.children
			.filter({$0.name == "outerRing"})
			.forEach({$0.removeFromParent()})
		
		addChild(label)
		let textSize = radius * 2
		label.position = .zero
		label.text = connections.description
		label.verticalAlignmentMode = .center
		label.attributedText = NSAttributedString(string: connections.description, attributes: [.font: UIFont.boldSystemFont(ofSize: textSize), .foregroundColor: connectionColors[connections]])
		label.fontSize = textSize
	}
	
	func checkConnections() {
		guard connectedNodes.count > 0 && connections > 0 else { self.strokeColor = .white; return }
		
		children
			.filter({$0.name == "outerRing"})
			.forEach({$0.removeFromParent()})
		
		let circlePath = UIBezierPath()
		let remaining = Double((360 / connections) * connectedNodes.count)
		circlePath.addArc(withCenter: .zero, radius: radius, startAngle: 0.degToRad, endAngle: -remaining.degToRad, clockwise: false)
		
		let outerRing = SKShapeNode(path: circlePath.cgPath)
		outerRing.name = "outerRing"
		outerRing.lineWidth = radius * 0.3
		outerRing.strokeColor = .green
	
		if connectedNodes.count > connections {
			outerRing.strokeColor = .red
		}
		outerRing.lineCap = .round
		self.addChild(outerRing)
	}
	
	func allConnectionsMade() -> Bool {
		guard connectedNodes.count == connections else { return false }
		return true
	}
}
