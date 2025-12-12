//
//  LevelManager.swift
//  NodeLink
//
//  Created by Andrew Mascolo on 9/2/23.
//

import Foundation

class LevelManager {
	fileprivate static var tShared: LevelManager?
	
	static var shared: LevelManager {
		guard let share = tShared else {
			tShared = LevelManager()
			return tShared!
		}
		return share
	}
	
	private let userDefaults = UserDefaults.standard
	var overrideLevelLock: Bool = false
	
	var levelPacks: [LevelPack] = []
	var currentPackIndex: Int = -1 {
		didSet {
			if currentPackIndex < levelPacks.count {
				currentPack = levelPacks[currentPackIndex]
			}
			reloadLevels()
		}
	}
	var currentLevelIndex: Int = -1 {
		didSet {
			guard currentLevelIndex >= 0 else { return }
			currentLevel = levels[currentLevelIndex]
		}
	}
	var currentPack: LevelPack!
	var currentLevel: Level!
	
	var reloadLevels: (() -> Void) = { }
	
	var levels: [Level] {
		guard !levelPacks.isEmpty else { return [] }
		return levelPacks[currentPackIndex].levels
	}
	
	init() {
		reset()
	}
	
	private func reset() {
		levelPacks = []
		loadLevels()
		unlockFirstLevel()
		currentPack = levelPacks.first
		currentLevelIndex = levels.firstIndex(where: {$0.completed == false}) ?? 0
	}
	
	private func loadLevels() {
		levelPacks = []
		
		if let savedLevelData = userDefaults.value(forKey: "savedLevelData") as? [String:Any] {
			if let savedLevelDataArray = savedLevelData["levelPacks"] as? [Data] {
				levelPacks = savedLevelDataArray.compactMap({ try? JSONDecoder().decode(LevelPack.self, from: $0) }).sorted(by: {
					p1, p2 in
					if p1.columns < p2.columns {
						return true
					} else if p1.columns == p2.columns {
						return p1.rows < p2.rows
					} else {
						return false
					}
				})
			}
			currentPackIndex = savedLevelData["currentPackIndex"] as? Int ?? 0
			currentLevelIndex = savedLevelData["currentLevel"] as? Int ?? 0
		} else {
			// Note: Look into iCloud support
			
			let fm = FileManager.default
			
			if let bundle = Bundle.main.resourceURL {
				let levelPath = bundle.appending(path: "Levels.json")
				do {
					if let levelData = fm.contents(atPath: levelPath.path()) {
						self.levelPacks = try JSONDecoder().decode([LevelPack].self, from: levelData).sorted(by: {
							p1, p2 in
							if p1.columns < p2.columns {
								return true
							} else if p1.columns == p2.columns {
								return p1.rows < p2.rows
							} else {
								return false
							}
						})
					}
				} catch {
					print(error)
				}
			}
		}
		reloadLevels()
	}
	
	func saveLevelData() {
		let encodedDataArray = levelPacks.compactMap { try? JSONEncoder().encode($0) }
		let saveData:[String:Any] = [
			"currentPackIndex": currentPackIndex,
			"currentLevel": currentLevelIndex,
			"levelPacks": encodedDataArray
		]
		
		userDefaults.set(saveData, forKey: "savedLevelData")
		userDefaults.synchronize()
	}
	
	func purgeSavedData() {
		userDefaults.removeObject(forKey: "savedLevelData")
		userDefaults.synchronize()
		reset()
	}
	
	func updateCurrentLevel(bestTime: TimeInterval) {
		let level = levelPacks[currentPackIndex].levels[currentLevelIndex]
		if level.bestTime == 0 {
			level.bestTime = bestTime
		} else {
			level.bestTime = bestTime < level.bestTime ? bestTime : level.bestTime
		}
		level.completed = true
		levelPacks[currentPackIndex].levels[currentLevelIndex] = level
		
		unlockNextLevel()
		saveLevelData()
	}
	
	func updateAttempts() {
		levelPacks[currentPackIndex].levels[currentLevelIndex].attempts += 1
		saveLevelData()
	}
	
	func updateLongestLine(_ line: Int) {
		levelPacks[currentPackIndex].levels[currentLevelIndex].longestLine = line
		saveLevelData()
	}
	
	func updateReleases(_ released: Int) {
		levelPacks[currentPackIndex].levels[currentLevelIndex].releases = released
		saveLevelData()
	}
	
	private func unlockNextLevel() {
		var cPI = self.currentPackIndex
		var cL = self.currentLevelIndex
		
		let availablePacks = self.levelPacks.count
		let availableLevels = self.levelPacks[currentPackIndex].levels.count
		
		if (cL + 1) >= availableLevels {
			cL = 0
			if (cPI + 1) < availablePacks {
				cPI += 1
			}
		} else {
			cL += 1
		}
		
		self.levelPacks[cPI].levels[cL].locked = false
		self.currentLevelIndex = cL
		self.currentPackIndex = cPI
	}
	
	func checkForCompleteGame() -> Bool {
		let availableLevels = self.levelPacks[currentPackIndex].levels.count
		return self.levelPacks.map({ $0.isComplete ? 1 : 0 }).reduce(1, *) == 1
	}
	
	func unlockFirstLevel() {
		self.currentPackIndex = 0
		self.currentLevelIndex = 0
		self.levelPacks[0].levels[0].locked = false
	}
}
