//
//  SynthViewController.swift
//  NodeLink
//
//  Created by Andrew Mascolo on 9/6/23.
//

import Foundation
import UIKit

class SynthViewController: UIViewController {
	private lazy var parameterLabel: UILabel = {
		let label = UILabel()
		label.textColor = .white
		label.text = "Frequency: 0 Hz  Amplitude: 0%"
		label.translatesAutoresizingMaskIntoConstraints = false
		return label
	}()
	
	private lazy var waveformSelectorSegmentedControl: UISegmentedControl = {
		var images = [UIImage(systemName: "1.lane"),UIImage(systemName: "2.lane"),UIImage(systemName: "3.lane"),UIImage(systemName: "4.lane"),UIImage(systemName: "5.lane")]
		images = images.compactMap { $0?.resizableImage(withCapInsets: .init(top: 0, left: 10, bottom: 0, right: 10), resizingMode: .stretch) }
		let segmentedControl = UISegmentedControl(items: images)
		segmentedControl.setContentPositionAdjustment(.zero, forSegmentType: .any, barMetrics: .default)
		segmentedControl.addTarget(self, action: #selector(updateOscillatorWaveform), for: .valueChanged)
		segmentedControl.selectedSegmentIndex = 0
		segmentedControl.selectedSegmentTintColor = UIColor(red: 0.1176470588, green: 0.5647058824, blue: 1, alpha: 1)
		segmentedControl.translatesAutoresizingMaskIntoConstraints = false
		return segmentedControl
	}()
	
	static func instance() -> SynthViewController {
		return SynthViewController()
	}
	
	override func viewDidLoad() {
		super.viewDidLoad()
		setUpView()
		setUpSubviews()
	}
	// MARK: Private Functions
	private func setUpView() {
		view.backgroundColor =  UIColor(red: 0.1607843137, green: 0.1647058824, blue: 0.1882352941, alpha: 1)
		view.isMultipleTouchEnabled = false
	}
	
	private func setUpSubviews() {
		view.addSubviews([waveformSelectorSegmentedControl, parameterLabel])
		NSLayoutConstraint.activate([
			waveformSelectorSegmentedControl.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
			waveformSelectorSegmentedControl.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -10),
			waveformSelectorSegmentedControl.widthAnchor.constraint(equalToConstant: 250),
			parameterLabel.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 10),
			parameterLabel.centerYAnchor.constraint(equalTo: waveformSelectorSegmentedControl.centerYAnchor)
		])
	}
	
	// MARK: Selector Functions
	@objc private func updateOscillatorWaveform() {
		let waveform = Waveform(rawValue: waveformSelectorSegmentedControl.selectedSegmentIndex)!
		
		switch waveform {
			case .sine: Synth.shared.setWaveformTo(Oscillator.sine)
			case .triangle: Synth.shared.setWaveformTo(Oscillator.triangle)
			case .sawtooth: Synth.shared.setWaveformTo(Oscillator.sawtooth)
			case .square: Synth.shared.setWaveformTo(Oscillator.square)
			case .whiteNoise: Synth.shared.setWaveformTo(Oscillator.whiteNoise)
		}
	}
	
	@objc private func setPlaybackStateTo(_ state: Bool) {
		Synth.shared.volume = state ? 0.5 : 0
	}
	
	// MARK: Implement Touches Functions
	override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
		setPlaybackStateTo(true)
		guard let touch = touches.first else { return }
		let coord = touch.location(in: view)
		setSynthParametersFrom(coord)
	}
	
	override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
		guard let touch = touches.first else { return }
		let coord = touch.location(in: view)
		setSynthParametersFrom(coord)
	}
	
	override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
		setPlaybackStateTo(false)
		parameterLabel.text = "Frequency: 0 Hz  Amplitude: 0%"
	}
	
	override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
		setPlaybackStateTo(false)
		parameterLabel.text = "Frequency: 0 Hz  Amplitude: 0%"
	}
	
	// MARK: Private Functions
	private func setSynthParametersFrom(_ coord: CGPoint) {
		Oscillator.amplitude = Float((view.bounds.height - coord.y) / view.bounds.height)
		Oscillator.frequency = Float(coord.x / view.bounds.width) * 1014 + 32
		let amplitudePercent = Int(Oscillator.amplitude * 100)
		let frequencyHertz = Int(Oscillator.frequency)
		parameterLabel.text = "Frequency: \(frequencyHertz) Hz  Amplitude: \(amplitudePercent)%"
	}
}
