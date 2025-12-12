//
//  BackgroundView.swift
//  NodeLink
//
//  Created by Andrew Mascolo on 9/9/23.
//

import Foundation
import UIKit

class BackgroundView: UIView {
	
	var nodes: [UIBezierPath] = []
	var paths: [UIBezierPath] = []
	var currentPath: UIBezierPath!
	
	let maxNodes = 50
	var maxLength: Double = 20
	
	var initialPosition: CGPoint!
	var newAngle: Double!
	var radius: Double = 0
	
	override init(frame: CGRect) {
		super.init(frame: frame)
		setup()
	}
	
	required init?(coder: NSCoder) {
		super.init(coder: coder)
		setup()
	}
	
	func setup() {
		backgroundColor = .clear
	}
	
	func clearAll() {
		nodes = []
		paths = []
		initialPosition = nil
		newAngle = nil
		radius = 0
	}
	
	override func draw(_ rect: CGRect) {
		super.draw(rect)
		
		if nodes.isEmpty {
			maxLength = rect.width * 0.2
			initialPosition = getNewPosition(rect)
			nodes.append(createNewNode(position: initialPosition))
			
			currentPath = createNewPath(initialPosition)
			paths.append(currentPath)
		}
		
		if newAngle == nil {
			newAngle = getNewAngle(rect, initialPosition)
		}
		
		let endPoint = CGPoint(x: initialPosition.x + sin(newAngle) * radius,
							   y: initialPosition.y + cos(newAngle) * radius)
		radius += 1
		
		if radius >= maxLength {
			radius = 0
			nodes.append(createNewNode(position: endPoint))
			initialPosition = endPoint
			currentPath = createNewPath(initialPosition)
			paths.append(currentPath)
			newAngle = nil
		} else {
			currentPath.addLine(to: endPoint)
		}
		
		if nodes.count > maxNodes {
			nodes.remove(at: 0)
			paths.remove(at: 0)
		}
		
		paths.forEach({
			UIColor.blue.withAlphaComponent(0.5).setStroke()
			$0.stroke()
		})
		
		nodes.forEach({
			UIColor.white.withAlphaComponent(0.5).setStroke()
			UIColor.purple.withAlphaComponent(0.85).setFill()
			$0.fill()
			$0.stroke()
		})

	}
	
	func createNewNode(position: CGPoint) -> UIBezierPath {
		UIColor.purple.setFill()
		return UIBezierPath(arcCenter: position, radius: 10, startAngle: 0, endAngle: Double.pi * 2, clockwise: true)
	}
	
	func getNewPosition(_ rect: CGRect) -> CGPoint {
		let randX = Int(arc4random() % UInt32(rect.width * 0.7))
		let randY = Int(arc4random() % UInt32(rect.height * 0.7))
		return CGPoint(x: randX, y: randY)
	}
	
	func getNewAngle(_ rect: CGRect, _ initialPosition: CGPoint) -> Double {
		let randValue = Double(arc4random() % 100) / 100.0
		let newAngle = (Double.pi * 2) * randValue
		
		let endPoint = CGPoint(x: initialPosition.x + sin(newAngle) * maxLength,
							   y: initialPosition.y + cos(newAngle) * maxLength)
		
		// Make sure the angle and length fit inside the bounds of the view, otherwise get a new angle
		if rect.contains(endPoint) { return newAngle }
		
		return getNewAngle(rect, initialPosition)
	}
	
	func createNewPath(_ initialPosition: CGPoint) -> UIBezierPath {
		let currentPath = UIBezierPath()
		currentPath.lineWidth = 5
		currentPath.move(to: initialPosition)
		return currentPath
	}
}
