//
//  HistoryManager.swift
//  NodeLink
//
//  Created by Andrew Mascolo on 9/1/23.
//

import UIKit

class HistoryObject: Codable {
	var level: Int
	var bestTime: TimeInterval
	
	enum CodingKeys: CodingKey {
		case level
		case bestTime
	}
	
	init(level: Int, bestTime: TimeInterval) {
		self.level = level
		self.bestTime = bestTime
	}
	
	required init(from decoder: Decoder) throws {
		let container = try decoder.container(keyedBy: CodingKeys.self)
		self.level = try container.decode(Int.self, forKey: .level)
		self.bestTime = try container.decode(TimeInterval.self, forKey: .bestTime)
	}
	
	func encode(to encoder: Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encode(self.level, forKey: .level)
		try container.encode(self.bestTime, forKey: .bestTime)
	}
	
	var toData: Data? {
		return try? JSONEncoder().encode(self)
	}
}


class HistoryManager {
	
	let userDefaults = UserDefaults.standard
	var totalTime: TimeInterval = 0
	
	func update(bestTime: TimeInterval, for level: Int) {
		guard level > 0 else { return }
		
		let historyData = userDefaults.value(forKey: "historyObjects") as? [Data] ?? []
		var historyObjects = historyData.compactMap { try? JSONDecoder().decode(HistoryObject.self, from: $0) }
		
		if let foundIndex = historyObjects.firstIndex(where: {$0.level == level}) {
			if bestTime < historyObjects[foundIndex].bestTime {
				historyObjects[foundIndex].bestTime = bestTime
			}
		} else {
			historyObjects.append(HistoryObject(level: level, bestTime: bestTime))
		}
		
		userDefaults.set(historyObjects.compactMap({$0.toData}), forKey: "historyObjects")
		userDefaults.synchronize()
	}
	
	func getHistory() -> [HistoryObject] {
		let historyData = userDefaults.value(forKey: "historyObjects") as? [Data] ?? []
		return historyData.compactMap { try? JSONDecoder().decode(HistoryObject.self, from: $0) }
	}
}
