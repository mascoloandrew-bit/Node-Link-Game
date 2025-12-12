//
//  StatsViewController.swift
//  NodeLink
//
//  Created by Andrew Mascolo on 9/3/23.
//

import UIKit

class StatsViewController: UITableViewController {
	let levelManager = LevelManager.shared
	
	static func instance() -> StatsViewController {
		return StatsViewController(style: .grouped)
	}
	
	override func viewDidLoad() {
		super.viewDidLoad()
		
		self.tableView.register(UINib(nibName: "StatsCell", bundle: nil), forCellReuseIdentifier: "statsCell")
	}
	
	override func numberOfSections(in tableView: UITableView) -> Int {
		return levelManager.levelPacks.count
	}
	
	override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
		guard section < levelManager.levelPacks.count else { return 0 }
		return levelManager.levelPacks[section].levels.count
	}
	
	override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
		let section = indexPath.section
		let row = indexPath.row
		
		guard let cell = tableView.dequeueReusableCell(withIdentifier: "statsCell", for: indexPath) as? StatsCell else { return UITableViewCell(frame: .zero) }
		
		guard section < levelManager.levelPacks.count else { return cell }
		let levels = levelManager.levelPacks[section].levels
		guard row < levels.count else { return cell }
		cell.indexLabel.text = (row + 1).description
		cell.level = levels[row]
		return cell
	}
	
	override func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
		guard section < levelManager.levelPacks.count else { return nil }
		let view = UIView()
		
		let sizeLabel = UILabel()
		sizeLabel.text = levelManager.levelPacks[section].size.description
		sizeLabel.textAlignment = .center
		sizeLabel.font = .boldSystemFont(ofSize: 30)
		sizeLabel.translatesAutoresizingMaskIntoConstraints = false
		
		let l1 = UILabel()
		l1.text = "Level"
		l1.textAlignment = .center
		
		let l2 = UILabel()
		l2.text = "Best Time"
		l2.textAlignment = .center
		
		let l3 = UILabel()
		l3.text = "Attempts"
		l3.textAlignment = .center
		
		let stack = UIStackView(arrangedSubviews: [l1, l2, l3])
		stack.translatesAutoresizingMaskIntoConstraints = false
		stack.spacing = 8
		stack.distribution = .fillEqually
		
		let mainStack = UIStackView(arrangedSubviews: [sizeLabel, stack])
		mainStack.axis = .vertical
		
		sizeLabel.heightAnchor.constraint(equalToConstant: 44).isActive = true
		stack.heightAnchor.constraint(equalToConstant: 30).isActive = true
		
		view.addSubview(mainStack)
		mainStack.anchor(toSuper: view)
		
		return view
	}
}
