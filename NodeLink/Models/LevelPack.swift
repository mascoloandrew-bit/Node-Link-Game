//
//  LevelPack.swift
//  NodeLink
//
//  Created by Andrew Mascolo on 9/2/23.
//

import Foundation

class LevelPack: Codable {
	var size: String = "3x3"
	var levels: [Level] = []
	var rows: Int = 0
	var columns: Int = 0
	var isComplete: Bool {
		return levels.map({ $0.completed ? 1 : 0 }).reduce(1, *) == 1
	}
	
	enum CodingKeys: CodingKey {
		case size
		case levels
		case rows
		case columns
	}
	
	init(size: String, levels: [Level]) {
		self.size = size
		self.levels = levels
		self.setup()
	}
	
	init(columns: Int, rows: Int, levels: [Level]) {
		self.columns = columns
		self.rows = rows
		self.size = "\(columns)x\(rows)"
		self.levels = levels
		self.setup()
	}
	
	required init(from decoder: Decoder) throws {
		let container = try decoder.container(keyedBy: CodingKeys.self)
		self.size = try container.decode(String.self, forKey: .size)
		self.levels = try container.decode([Level].self, forKey: .levels)
		self.rows = try container.decodeIfPresent(Int.self, forKey: .rows) ?? 0
		self.columns = try container.decodeIfPresent(Int.self, forKey: .columns) ?? 0
		self.setup()
	}
	
	func setup() {
		guard
			rows == 0 && columns == 0 && !size.isEmpty,
			let c = Int(size.components(separatedBy: "x").first ?? "0"),
			let r = Int(size.components(separatedBy: "x").last ?? "0")
		else { return }
		
		self.columns = c
		self.rows = r
	}
	
	func encode(to encoder: Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encode(self.size, forKey: .size)
		try container.encode(self.levels, forKey: .levels)
		try container.encode(self.rows, forKey: .rows)
		try container.encode(self.columns, forKey: .columns)
	}
}
