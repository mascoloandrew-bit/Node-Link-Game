//
//  GameScene.swift
//  Connect'Em
//
//  Created by Andrew Mascolo on 8/31/23.
//

import SpriteKit
import GameplayKit

class GameScene: SKScene {
	
	enum GameState {
		case running
		case stopped
	}
	
	private var levelManager = LevelManager.shared
	
	private var nodeMap: [Int] = []
	private var rows: Int = 3
	private var columns: Int = 3
	private var levels: [Level] = []
	
	private var nodes: [CircleNode] = []
	private var initialNode: CircleNode?
	private var nextNode: CircleNode?
	private var connectionPaths: [SKShapeNode] = []
	private var pathNode: SKShapeNode?
	private var currentLevel = 0 {
		didSet {
			renderLabel()
		}
	}
	private var doNext = true
	private var currentNodeSpacing: CGFloat = 0
	private var maxNodeDistance: CGFloat {
		return sqrt((currentNodeSpacing * currentNodeSpacing) + (currentNodeSpacing * currentNodeSpacing))
	}
	private var initialTime: TimeInterval = 0
	private let tapWhenReadyLabel = SKLabelNode()
	private var skipNode = SKLabelNode(text: "< Skip level >")
	private let soundManager = SoundManager.shared
	private let historyManager = HistoryManager()
	private var elapsedTime: TimeInterval = 0
	private var stopTime = true
	
	var gameState: GameState = .stopped {
		didSet {
			renderLabel()
			updateUI?()
		}
	}
	var updateLabel: ((String, Int) -> Void)?
	var updateTime: ((TimeInterval) -> Void)?
	var updateUI: (() -> Void)?
	var currentLongestLine = 0
	var currentReleases = 0
	
	override func sceneDidLoad() {
		super.sceneDidLoad()
		setup()
	}
	
	override func didMove(to view: SKView) {
		super.didMove(to: view)
		loadLevels()
		
		addChild(tapWhenReadyLabel)
		addChild(skipNode)
		
		updateTapWhenReadyNode()
		nextLevel()
	}
	
	override func update(_ currentTime: TimeInterval) {
		super.update(currentTime)
		drawPaths()
		checkForWin(currentTime)
	}
	
	func setup() {
		self.backgroundColor = UIColor(red: 0.1, green: 0.1, blue: 0.2, alpha: 1)
		tapWhenReadyLabel.verticalAlignmentMode = .center
		tapWhenReadyLabel.horizontalAlignmentMode = .center
		tapWhenReadyLabel.position = .zero
		tapWhenReadyLabel.numberOfLines = 2
		
		skipNode.verticalAlignmentMode = .center
		skipNode.horizontalAlignmentMode = .center
		skipNode.position = CGPoint(x: 0, y: -self.frame.size.height * 0.3)
		skipNode.fontSize = 30
		skipNode.alpha = 0
		
		levelManager.reloadLevels = {
			[weak self] in
			self?.loadLevels()
		}
	}
	
	func createNodes() {
		nodes.forEach({
			$0.removeAllActions()
			$0.removeFromParent()
		})
		
		currentNodeSpacing = min(frame.size.width / CGFloat(columns), (frame.size.height * 0.7) / CGFloat(rows))
		
		let evenColumns = columns % 2 == 0
		let evenRows = rows % 2 == 0
		let offset = CGPoint(x: evenColumns ? 0.5 : 0,
							 y: evenRows ? 0.5 : 0)
		
		let halfColumns = CGFloat(columns / 2)
		let halfRows = CGFloat(rows / 2)
		
		for i in 0..<(rows * columns) {
			let x = i % columns
			let y = i / columns
			
			let connnections = nodeMap[i]
			
			let cNode = CircleNode(radius: currentNodeSpacing / 4, connections: connnections)
			cNode.position.x = (currentNodeSpacing * CGFloat(x)) - (currentNodeSpacing * halfColumns) + (currentNodeSpacing * offset.x)
			cNode.position.y = -(currentNodeSpacing * CGFloat(y)) + (currentNodeSpacing * halfRows) - (currentNodeSpacing * offset.y)
			cNode.alpha = 0
			self.addChild(cNode)
			nodes.append(cNode)
		}
	}
	
	func resetAll() {
		gameState = .stopped
		stopTime = true
		nodes.forEach({
			$0.connectedNodes.removeAll()
			$0.removeAllActions()
			$0.removeFromParent()
			$0.removeAllChildren()
		})
		
		nodes.removeAll()
		
		self.children
			.filter({ $0.name == "linePath" })
			.forEach({ $0.removeFromParent() })
		
		self.children
			.filter({ $0.name == "ConnectionPath" })
			.forEach({ $0.removeFromParent() })
		
		initialNode = nil
		nextNode = nil
		connectionPaths = []
		tapWhenReadyLabel.alpha = 1
		createNodes()
		currentReleases = 0
		currentLongestLine = 0
		updateTapWhenReadyNode()
	}
	
	func renderLabel() {
		updateLabel?(levelManager.currentPack.size, currentLevel)
	}
	
	func loadLevels() {
		currentLevel = levelManager.currentLevelIndex
		levels = levelManager.levels
	}
	
	func drawPaths() {
		self.children
			.filter({$0.name == "ConnectionPath"})
			.forEach({$0.removeFromParent()})
		
		for node in nodes {
			for connectedNode in node.connectedNodes {
				guard let cn = connectedNode else { continue }
				let path = UIBezierPath()
				path.move(to: node.position)
				path.addLine(to: cn.position)
				
				let shapeNode = SKShapeNode(path: path.cgPath)
				shapeNode.name = "ConnectionPath"
				shapeNode.lineWidth = 15
				shapeNode.strokeColor = UIColor(red: 0, green: 0.5, blue: 1, alpha: 1)
//				let image = #imageLiteral(resourceName: "lights")
//				shapeNode.strokeTexture = SKTexture(image: image )
				self.addChild(shapeNode)
				shapeNode.zPosition = -1
			}
		}
	}
	
	func checkForWin(_ currentTime: TimeInterval) {
		let allConnectionsMade = nodes.map({ $0.allConnectionsMade() ? 1 : 0}).reduce(1, *)
		
		if stopTime == true {
			initialTime = currentTime
		} else {
			elapsedTime = currentTime - initialTime
		}
		
		if allConnectionsMade == 1 && doNext {
			self.touchesEnded([], with: .none)
			self.stopTime = true
			self.doNext = false
			soundManager.playSound(.gameWon)
			levelManager.updateCurrentLevel(bestTime: elapsedTime)
			
			delay(1.5, closure: {
				[weak self] in
				guard let self = self else { return }
				self.historyManager.update(bestTime: self.elapsedTime, for: self.currentLevel)
				self.nextLevel()
			})
		}
		
		updateTime?(elapsedTime)
	}
	
	func nextLevel() {
		guard currentLevel < levels.count else { return }
		let level = levels[currentLevel]
		columns = level.columns
		rows = level.rows
		nodeMap = level.map
		resetAll()
		currentLevel += 1
		doNext = true
	}
	
	func gameSkipped() {
		self.stopTime = true
		self.doNext = false
		soundManager.playSound(.error)
		levelManager.updateCurrentLevel(bestTime: 99.99)
		
		delay(1.5, closure: {
			[weak self] in
			guard let self = self else { return }
			self.historyManager.update(bestTime: 99.99, for: self.currentLevel)
			self.nextLevel()
		})
	}
	
	func updateTapWhenReadyNode() {
		guard let view = view else { return }
		let attempts = levelManager.currentLevel.attempts + 1
		skipNode.alpha = attempts >= 10 ? 1 : 0
		
		let paragraphStyle = NSMutableParagraphStyle()
		paragraphStyle.alignment = .center
		tapWhenReadyLabel.attributedText = NSAttributedString(string: "Attempt: \(attempts)\nTAP SCREEN WHEN READY",
														 attributes: [
															.paragraphStyle: paragraphStyle,
															.font: UIFont.boldSystemFont(ofSize: view.frame.width / 14),
															.foregroundColor: UIColor.white.cgColor
														 ])
	}
	
	override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
		super.touchesBegan(touches, with: event)
		guard let point = touches.first?.location(in: self) else { return }
		
		if skipNode.alpha == 1, skipNode.frame.contains(point) {
			gameSkipped()
			return
		}
		
		if tapWhenReadyLabel.alpha == 1 {
			skipNode.alpha = 0
			nodes.forEach({ $0.alpha = 1 })
			tapWhenReadyLabel.alpha = 0
			gameState = .running
			stopTime = false
			levelManager.updateAttempts()
			return
		}
		
		initialNode = nodes.first(where: {$0.frame.contains(point)})
		
		if gameState == .running && initialNode != nil {
			currentLongestLine = 0
		}
	}
	
	override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
		super.touchesMoved(touches, with: event)
		guard let point = touches.first?.location(in: self) else { return }
		guard let initialNode = initialNode else { return }
		let filteredNodes = nodes.filter({$0 != initialNode})
		
		// Prevent line from connecting to further neighbors
		let xp = (point.x - initialNode.position.x) * (point.x - initialNode.position.x)
		let yp = (point.y - initialNode.position.y) * (point.y - initialNode.position.y)
		guard sqrt(xp + yp) <= maxNodeDistance else { return }
		
		let path = UIBezierPath()
		path.move(to: initialNode.position)
		path.addLine(to: point)
		path.fill()
		
		if pathNode == nil {
			pathNode = SKShapeNode(path: path.cgPath)
			pathNode?.name = "linePath"
			pathNode?.fillColor = UIColor(red: 0, green: 0.5, blue: 1, alpha: 1)
			pathNode?.strokeColor = UIColor(red: 0, green: 0.5, blue: 1, alpha: 1)
			pathNode?.lineWidth = 15
			pathNode?.lineCap = .butt
//			let image = #imageLiteral(resourceName: "crayon")
//			pathNode?.strokeTexture = SKTexture(image: image )
			addChild(pathNode!)
		} else {
			pathNode?.path = path.cgPath
		}
		
		guard let nextNode = filteredNodes.first(where: {$0.frame.contains(point)}) else { return }
		
		guard !initialNode.connectedNodes.contains(where: {$0 == nextNode}) else { return }
		initialNode.connectedNodes.append(nextNode)
		nextNode.connectedNodes.append(initialNode)
		connectionPaths.append(pathNode!)
		soundManager.playSound(.selected)
		currentLongestLine += 1
		self.initialNode = nextNode
	}
	
	override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
		super.touchesEnded(touches, with: event)
		
		if gameState == .running && initialNode != nil {
			currentReleases += 1
			
			if currentLongestLine > levelManager.currentLevel.longestLine {
				levelManager.updateLongestLine(currentLongestLine)
			}
			
			if (currentReleases < levelManager.currentLevel.releases) || (levelManager.currentLevel.releases == 0) {
				levelManager.updateReleases(currentReleases)
			}
			print(levelManager.currentLevel.longestLine, levelManager.currentLevel.releases)
		}
		nextNode = nil
		pathNode?.removeFromParent()
		pathNode = nil
	}
	
	override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
		super.touchesCancelled(touches, with: event)
		self.touchesEnded(touches, with: event)
	}
	
}
