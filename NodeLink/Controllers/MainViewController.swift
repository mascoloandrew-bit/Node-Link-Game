//
//  MainViewController.swift
//  NodeLink
//
//  Created by Andrew Mascolo on 9/2/23.
//

import UIKit
import AVKit
import AVFoundation

class MainViewController: UIViewController {
	
	@IBOutlet weak var levelSelectorCV: UICollectionView!
	@IBOutlet weak var startLevelButton: PulseButton! {
		didSet {
			startLevelButton?.isEnabled = false
			startLevelButton?.tintColor = .lightGray
		}
	}
	
	let levelManager = LevelManager.shared
	var testerAction: UIAction!
	var menuItems: [UIAction] = []
	var settingsMenu: UIMenu!
	
	let backgroundView = BackgroundView()
	let backgroundImageView = UIImageView()
	var timer: Timer? = Timer()
	
	private var selectedLevel: Level? {
		didSet {
			let hasSelectedLevel = selectedLevel != nil
			startLevelButton?.tintColor = hasSelectedLevel ? .green : .lightGray
			startLevelButton?.isEnabled = hasSelectedLevel
			startLevelButton?.animate = hasSelectedLevel
		}
	}
	override func viewDidLoad() {
		super.viewDidLoad()
		setup()
	}
	
	override func viewWillAppear(_ animated: Bool) {
		super.viewWillAppear(animated)
		backgroundView.clearAll()
		levelSelectorCV.reloadData()
		populateLevels()
		
		timer = Timer.scheduledTimer(withTimeInterval: 0.005, repeats: true, block: {
			[weak self] _ in
			self?.backgroundView.setNeedsDisplay()
		})
	}
	
	override func viewDidAppear(_ animated: Bool) {
		super.viewDidAppear(animated)
		let userDefaults = UserDefaults.standard
		let playedTutorial = userDefaults.value(forKey: "playedTutorial") as? Bool ?? false
		
		if playedTutorial == false {
			playTutorialVideo()
		}
	}
	
	override func viewWillDisappear(_ animated: Bool) {
		super.viewWillDisappear(animated)
		timer?.invalidate()
		timer = nil
	}
	
	override var prefersStatusBarHidden: Bool {
		return true
	}
	
	func setup() {
		view.addSubview(backgroundImageView)
		view.sendSubviewToBack(backgroundImageView)
		backgroundImageView.image = #imageLiteral(resourceName: "cardBackground")
		backgroundImageView.contentMode = .scaleAspectFill
		backgroundImageView.anchor(toSuper: view.safeAreaLayoutGuide)
		
		view.addSubview(backgroundView)
		view.sendSubviewToBack(backgroundView)
		backgroundView.anchor(toSuper: view.safeAreaLayoutGuide)
		
		createMenu()
		
		let statsButton = UIBarButtonItem(image: UIImage(systemName: "chart.bar.doc.horizontal.fill"), style: .plain, target: self, action: #selector(openStats))
		statsButton.tintColor = .white
		
		navigationItem.leftBarButtonItem = statsButton
		
		self.view.backgroundColor = UIColor(red: 0.1, green: 0.1, blue: 0.2, alpha: 1)
		levelSelectorCV.backgroundColor = .clear
		levelSelectorCV.register(UINib(nibName: "LevelCell", bundle: nil), forCellWithReuseIdentifier: "cell")
	}
	
	func populateLevels() {
		// download new levels when available
		if levelManager.currentLevelIndex >= 0 {
			selectedLevel = levelManager.levels[levelManager.currentLevelIndex]
		}
	}
	
	func createMenu() {
		testerAction = UIAction(title: "Testing Mode", image: UIImage(systemName: self.levelManager.overrideLevelLock ? "power.circle" : "poweroff" ), handler: {
			[weak self] action in
			guard let self = self else { return }
			self.levelManager.overrideLevelLock.toggle()
			self.createMenu()
			for cell in self.levelSelectorCV.visibleCells {
				guard let cell = cell as? LevelCell else { continue }
				cell.overrideLevelLock = self.levelManager.overrideLevelLock
				
				guard let indexPath = self.levelSelectorCV.indexPath(for: cell) else { return }
				self.levelSelectorCV.reloadItems(at: [indexPath])
			}
		})
		
		let viewTutorialAction = UIAction(title: "Play Tutorial", handler: {
			[weak self] action in
			guard let self = self else { return }
			self.playTutorialVideo()
		})
		
		menuItems = [
			viewTutorialAction,
			UIAction(title: "Purge Data", image: UIImage(systemName: "eraser.line.dashed"), handler: {
				[weak self] _ in
				guard let self = self else { return }
				let alert = UIAlertController(title: "Are you sure you want to Purge all data?", message: nil, preferredStyle: .alert)
				alert.addAction(UIAlertAction(title: "No", style: .cancel))
				alert.addAction(UIAlertAction(title: "Yes", style: .destructive, handler: {
					_ in
					self.levelManager.purgeSavedData()
					self.levelSelectorCV.reloadData()
				}))
				
				self.present(alert, animated: true)
			}),
			testerAction
		]
		
		settingsMenu = UIMenu(title: "Settings", image: nil, identifier: nil, options: [], children: menuItems)
		
		let settingsButton = UIBarButtonItem(image: UIImage(systemName: "gearshape.fill"), menu: settingsMenu)
		settingsButton.tintColor = .white
		navigationItem.rightBarButtonItem = settingsButton
	}
	
	@IBAction func buttonWasPressed(_ sender: UIButton) {
		switch sender {
			case startLevelButton:
				toGame()
				
			default: break
		}
	}
	
	func toGame() {
		let gameVC = GameViewController.instance()
		self.navigationController?.pushViewController(gameVC, animated: true)
	}
	
	@objc func openSettings() {
		
	}
	
	@objc func openStats() {
		let statsVC = StatsViewController.instance()
		statsVC.modalPresentationStyle = .formSheet
		self.present(statsVC, animated: true)
	}
	
	@objc func openSynth() {
		let synthVC = SynthViewController.instance()
		self.navigationController?.pushViewController(synthVC, animated: true)
	}
	
	private func playTutorialVideo() {
		let userDefaults = UserDefaults.standard
		
		guard let path = Bundle.main.path(forResource: "nodetutorial", ofType:"mp4") else {
			debugPrint("nodetutorial.mp4 not found")
			return
		}
		let player = AVPlayer(url: URL(fileURLWithPath: path))
		let playerController = AVPlayerViewController()
		playerController.exitsFullScreenWhenPlaybackEnds = true
		playerController.preferredContentSize = view.frame.insetBy(dx: 150, dy: 150).size
		playerController.player = player
		
		present(playerController, animated: true) {
			let tutorialLabel = UILabel()
			tutorialLabel.text = "TUTORIAL"
			tutorialLabel.font = .boldSystemFont(ofSize: 50)
			tutorialLabel.textAlignment = .center
			playerController.view.addSubview( tutorialLabel )
			tutorialLabel.anchor(topAnchor: playerController.view.safeAreaLayoutGuide.topAnchor, rightAnchor: playerController.view.safeAreaLayoutGuide.rightAnchor, bottomAnchor: nil, leftAnchor: playerController.view.safeAreaLayoutGuide.leftAnchor, sizeConstants: CGSize(width: 0, height: 100))
			
			
			let skipButton = UIButton(frame: .zero, primaryAction: UIAction(title:"Skip >>", handler: {
				_ in
				playerController.dismiss(animated: true)
			}))
			skipButton.backgroundColor = .green
			skipButton.layer.borderColor = UIColor.white.cgColor
			skipButton.layer.borderWidth = 2
			skipButton.layer.cornerRadius = 10
			skipButton.clipsToBounds = true
			skipButton.titleLabel?.font = .boldSystemFont(ofSize: 40)
			playerController.view.addSubview( skipButton )
			
			skipButton.anchor(topAnchor: nil, rightAnchor: playerController.view.safeAreaLayoutGuide.rightAnchor, bottomAnchor: playerController.view.safeAreaLayoutGuide.bottomAnchor, leftAnchor: nil, sizeConstants: CGSize(width: 200, height: 50))
			
			player.play()
			userDefaults.setValue(true, forKey: "playedTutorial")
			userDefaults.synchronize()
		}
	}
}

extension MainViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
	
	func numberOfSections(in collectionView: UICollectionView) -> Int {
		return levelManager.levelPacks.count
	}
	
	func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
		guard section < levelManager.levelPacks.count else { return 0 }
		return levelManager.levelPacks[section].levels.count
	}
	
	func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
		let section = indexPath.section
		let row = indexPath.item
		
		guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "cell", for: indexPath) as? LevelCell else {
			return UICollectionViewCell(frame: .zero)
		}
		
		guard section < levelManager.levelPacks.count else { return cell }
		guard row < levelManager.levelPacks[section].levels.count else { return cell }
		
		let level = levelManager.levelPacks[section].levels[row]
		cell.currentLevel = indexPath.item + 1
		cell.overrideLevelLock = levelManager.overrideLevelLock
		cell.level = level
		let isSelected = (levelManager.currentLevelIndex == row && levelManager.currentPackIndex == section)
		cell.updateBorder(isSelected)
		
		return cell
	}
	
	func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
		let section = indexPath.section
		let levelPacks = levelManager.levelPacks
		
		guard section < levelPacks.count else {
			fatalError("Section index exceeds number of available Level Packs")
		}
		
		let levelPack = levelPacks[section]
		
		switch kind {
			case UICollectionView.elementKindSectionHeader:
				let headerView = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: "levelHeaderView", for: indexPath)
				headerView.layer.borderWidth = 2
				headerView.layer.borderColor = UIColor.white.cgColor
				headerView.layer.cornerRadius = 10
				headerView.clipsToBounds = true
				
				if let label = headerView.viewWithTag(-999) as? UILabel {
					label.text = levelPack.size
				} else {
					let bgImage: UIImage = #imageLiteral(resourceName: "vecteezy_abstract-technology-futuristic-digital-square-pattern-with_12105210")
					let imageView = UIImageView(image: bgImage)
					headerView.addSubview(imageView)
					imageView.contentMode = .scaleAspectFill
					imageView.anchor(toSuper: headerView)
					
					let label = UILabel()
					label.text = levelPack.size
					label.tag = -999
					label.textAlignment = .center
					label.backgroundColor = .clear
					label.textColor = .white
					label.font = UIFont(name: "Impact", size: 30)
					headerView.addSubview(label)
					label.anchor(toSuper: headerView)
				}
				
				return headerView
				
			default:
				preconditionFailure("Invalid supplementary view type for this collection view")
		}
	}
	
	func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
		let section = indexPath.section
		let item = indexPath.item
		
		guard section < levelManager.levelPacks.count else { return }
		guard item < levelManager.levelPacks[section].levels.count else { return }
		guard levelManager.overrideLevelLock || levelManager.levelPacks[section].levels[item].locked == false else { return }
		
		levelManager.currentPackIndex = section
		levelManager.currentLevelIndex = item
		selectedLevel = levelManager.levelPacks[section].levels[item]
		collectionView.reloadData()
	}
	
	func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
		let width = (collectionView.frame.size.width * 0.8) / 5
		let height = width * 1.5
		return CGSize(width: width, height: height)
	}
	
}
