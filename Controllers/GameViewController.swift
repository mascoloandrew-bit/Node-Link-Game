//
//  GameViewController.swift
//  NodeLink
//
//  Created by Andrew Mascolo on 8/31/23.
//

import UIKit
import SpriteKit
import GameplayKit

class GameViewController: UIViewController {
	lazy var levelLabel: PaddingLabel = {
		let levelLabel = PaddingLabel()
		levelLabel.font = .boldSystemFont(ofSize: 72)
		levelLabel.backgroundColor =  UIColor.purple
		levelLabel.layer.borderWidth = 2
		levelLabel.layer.borderColor = UIColor.white.cgColor
		levelLabel.layer.cornerRadius = 20
		levelLabel.textColor = .white
		levelLabel.textAlignment = .center
		levelLabel.adjustsFontSizeToFitWidth = true
		levelLabel.translatesAutoresizingMaskIntoConstraints = false
		levelLabel.clipsToBounds = true
		levelLabel.numberOfLines = 2
		return levelLabel
	}()
	
	lazy var elapsedTimeLabel: UILabel = {
		let label = UILabel()
		label.font = .boldSystemFont(ofSize: 72)
		label.backgroundColor = UIColor.purple //UIColor(red: 0.25, green: 0.25, blue: 0.25, alpha: 1)
		label.layer.borderWidth = 2
		label.layer.borderColor = UIColor.white.cgColor
		label.layer.cornerRadius = 20
		label.textColor = .white
		label.textAlignment = .center
		label.adjustsFontSizeToFitWidth = true
		label.translatesAutoresizingMaskIntoConstraints = false
		label.clipsToBounds = true
		return label
	}()
	
	lazy var resetButton: UIButton = {
		let button = UIButton(frame: .zero, primaryAction: UIAction(title: "Reset", handler: {
			[weak self] _ in
			self?.gameScene?.resetAll()
		}))
		button.layer.borderWidth = 2
		button.layer.borderColor = UIColor.white.cgColor
		button.layer.cornerRadius = 20
		button.backgroundColor = .green
		button.setTitleColor(.black, for: .normal)
		button.isUserInteractionEnabled = true
		button.translatesAutoresizingMaskIntoConstraints = false
		button.titleLabel?.font = .boldSystemFont(ofSize: 30)
		return button
	}()
	
	lazy var backButton: UIButton = {
		let button = UIButton(frame: .zero, primaryAction: UIAction(image: UIImage(systemName: "house.fill"), handler: {
			[weak self] _ in
			self?.navigationController?.popViewController(animated: true)
		}))
		button.tintColor = .white
		button.isUserInteractionEnabled = true
		button.translatesAutoresizingMaskIntoConstraints = false
		return button
	}()
	
	lazy var backgroundImageView: UIImageView = {
		let image: UIImage = #imageLiteral(resourceName: "cardBackground")
		let imageView = UIImageView(image: image)
		imageView.contentMode = .scaleAspectFill
		return imageView
	}()
	
	static func instance() -> GameViewController {
		let storyboard = UIStoryboard(name: "Main", bundle: nil)
		return storyboard.instantiateViewController(withIdentifier:"gameVC") as! GameViewController
	}
	var gameScene: GameScene?
	var levelTopConstraint: NSLayoutConstraint!
	var levelLeadingConstraint: NSLayoutConstraint!
	var levelHeightConstraint: NSLayoutConstraint!
	var levelWidthConstraint: NSLayoutConstraint!
	
	override func viewDidLoad() {
		super.viewDidLoad()
		setup()
		loadScene()
	}
	
	func setup() {
		self.view.backgroundColor = UIColor(red: 0.1, green: 0.1, blue: 0.2, alpha: 1)
		self.navigationItem.hidesBackButton = true
		self.view.addSubviews([levelLabel, elapsedTimeLabel, resetButton, backButton])
		
		levelTopConstraint = NSLayoutConstraint(item: levelLabel, attribute: .top , relatedBy: .equal, toItem: self.view.safeAreaLayoutGuide, attribute: .top, multiplier: 1, constant: 0)
		levelLeadingConstraint = NSLayoutConstraint(item: levelLabel, attribute: .leading, relatedBy: .equal, toItem: self.view.safeAreaLayoutGuide, attribute: .leading, multiplier: 1, constant: 0)
		levelHeightConstraint = NSLayoutConstraint(item: levelLabel, attribute: .height, relatedBy: .equal, toItem: nil, attribute: .notAnAttribute, multiplier: 1, constant: 50)
		levelWidthConstraint = NSLayoutConstraint(item: levelLabel, attribute: .width, relatedBy: .equal, toItem: nil, attribute: .notAnAttribute, multiplier: 1, constant: 200)
		NSLayoutConstraint.activate([levelTopConstraint, levelLeadingConstraint, levelHeightConstraint, levelWidthConstraint])
		
		elapsedTimeLabel.anchor(topAnchor: self.view.safeAreaLayoutGuide.topAnchor, rightAnchor: self.view.safeAreaLayoutGuide.rightAnchor, bottomAnchor: nil, leftAnchor: nil, sizeConstants: CGSize(width: 200, height: 50))
		
		resetButton.anchor(centerXAnchor: self.view.safeAreaLayoutGuide.centerXAnchor, centerYAnchor: nil, sizeConstants: CGSize(width: 200, height: 50))
		resetButton.bottomAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.bottomAnchor, constant: -30).isActive = true
		backButton.anchor(topAnchor: nil, rightAnchor: nil, bottomAnchor: self.view.safeAreaLayoutGuide.bottomAnchor, leftAnchor: self.view.safeAreaLayoutGuide.leftAnchor, anchorConstants: .init(top: 0, left: 8, bottom: 8, right: 0), sizeConstants: CGSize(width: 44, height: 44))
	}
	
	func loadScene() {
		guard
			let scene = GKScene(fileNamed: "GameScene"),
			let sceneNode = scene.rootNode as! GameScene?
		else { return }
		
		self.gameScene = sceneNode
		
		sceneNode.updateLabel = {
			[weak self] packSize, level in
			guard let self = self else { return }
			
			let addNewLine = self.gameScene?.gameState == .stopped ? "\n" : " "
			self.levelLabel.text = "\(packSize)\(addNewLine)Level: \(level)"
		}
		
		sceneNode.updateTime = {
			[weak self] elapsedTime in
			self?.elapsedTimeLabel.text = String(format: "%02.2f", elapsedTime)
		}
		
		sceneNode.updateUI = {
			[weak self] in
			guard let self = self else { return }
			//Animation doesnt work unless you change the font manually
			
			switch sceneNode.gameState {
				case .running:
					self.resetButton.isHidden = false
					self.elapsedTimeLabel.isHidden = false
					self.levelTopConstraint.constant = 0
					self.levelWidthConstraint.constant = 200
					self.levelHeightConstraint.constant = 50
					self.levelLeadingConstraint.constant = 0
					
				case .stopped:
					self.resetButton.isHidden = true
					self.elapsedTimeLabel.isHidden = true
					self.levelTopConstraint.constant = (self.view.frame.size.height * 0.40) - 200
					self.levelWidthConstraint.constant = self.view.frame.size.width * 0.75
					self.levelHeightConstraint.constant = 150
					self.levelLeadingConstraint.constant = self.view.frame.size.width * 0.125
			}
			
			self.levelLabel.layoutIfNeeded()
		}
		
		// Set the scale mode to scale to fit the window
		sceneNode.scaleMode = .resizeFill
		
		// Present the scene
		if let view = self.view as? SKView {
			view.presentScene(sceneNode)
			view.ignoresSiblingOrder = true
		}
	
	}
	
	override var prefersStatusBarHidden: Bool {
		return true
	}
}
