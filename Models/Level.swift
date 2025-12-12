//
//  Level.swift
//  NodeLink
//
//  Created by Andrew Mascolo on 8/31/23.
//

import Foundation

class Level: Codable {
	let rows: Int
	let columns: Int
	let map: [Int]
	var attempts: Int = 0
	var completed: Bool = false
	var bestTime: Double = 0
	var locked = true
	var releases: Int = 0
	var longestLine: Int = 0
	
	enum CodingKeys: CodingKey {
		case rows
		case columns
		case map
		case attempts
		case completed
		case bestTime
		case locked
		case releases
		case longestLine
	}
	
	init(rows: Int, columns: Int, map: [Int]) {
		self.rows = rows
		self.columns = columns
		self.map = map
		self.attempts = 0
		self.completed = false
		self.bestTime = 0
		self.locked = true
		self.releases = 0
		self.longestLine = 0
	}
	
	required init(from decoder: Decoder) throws {
		let container = try decoder.container(keyedBy: CodingKeys.self)
		self.rows = try container.decode(Int.self, forKey: .rows)
		self.columns = try container.decode(Int.self, forKey: .columns)
		self.map = try container.decode([Int].self, forKey: .map)
		self.attempts = try container.decodeIfPresent(Int.self, forKey: .attempts) ?? 0
		self.completed = try container.decodeIfPresent(Bool.self, forKey: .completed) ?? false
		self.bestTime = try container.decodeIfPresent(Double.self, forKey: .bestTime) ?? 0
		self.locked = try container.decodeIfPresent(Bool.self, forKey: .locked) ?? true
		self.releases = try container.decodeIfPresent(Int.self, forKey: .releases) ?? 0
		self.longestLine = try container.decodeIfPresent(Int.self, forKey: .longestLine) ?? 0
	}
	
	func encode(to encoder: Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encode(self.rows, forKey: .rows)
		try container.encode(self.columns, forKey: .columns)
		try container.encode(self.map, forKey: .map)
		try container.encode(self.attempts, forKey: .attempts)
		try container.encode(self.completed, forKey: .completed)
		try container.encode(self.bestTime, forKey: .bestTime)
		try container.encode(self.locked, forKey: .locked)
		try container.encode(self.releases, forKey: .releases)
		try container.encode(self.longestLine, forKey: .longestLine)
	}
	
	var toDict: [String:Any] {
		return [
			"rows": self.rows,
			"columns": self.columns,
			"map": self.map,
			"attempts": self.attempts,
			"completed": self.completed,
			"bestTime": self.bestTime,
			"locked": self.locked,
			"releases": self.releases,
			"longestLine": self.longestLine
		]
	}
}
