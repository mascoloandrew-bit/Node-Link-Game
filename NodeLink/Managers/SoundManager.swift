//
//  SoundManager.swift
//  Swap It
//
//  Created by Andrew Mascolo on 5/12/23.
//

import AVFoundation

class SoundManager: NSObject, AVAudioPlayerDelegate {
	fileprivate static var tShared: SoundManager?
	
	static var shared: SoundManager {
		guard let share = tShared else {
			tShared = SoundManager()
			return tShared!
		}
		return share
	}
	
	enum Sound:String {
		case success = "/System/Library/Audio/UISounds/NavigationGenericManeuver.caf"
		case swap = "/System/Library/Audio/UISounds/SIMToolkitSMS.caf"
		case error = "/System/Library/Audio/UISounds/low_power.caf"
		case selected = "/System/Library/Audio/UISounds/acknowledgment_received.caf"
		case deselected = "/System/Library/Audio/UISounds/acknowledgment_sent.caf"
		case gameWon = "/System/Library/Audio/UISounds/multiway_invitation.caf" // LimitBreaker win sound
	}
	var player: AVAudioPlayer!
	var backgroundPlayer: AVAudioPlayer!
	var soundEffectsVolume: Float = 0.5 {
		didSet {
			player?.volume = soundEffectsVolume
		}
	}
	var backgroundSoundVolume: Float = 0.2 {
		didSet {
			backgroundPlayer?.volume = backgroundSoundVolume
		}
	}
	var soundDidFinish: (() -> Void)?
	var currentSongTitle: String = ""
	var currentSongIndex: Int = 0
	var shuffleSongs = false
	//let availableAudioPaths = BundleManager.shared.getAvailableAudio()
	
	func playSound(_ sound: Sound) {
		do {
			player?.stop()
			try? AVAudioSession.sharedInstance().setCategory(.ambient)
			player = try AVAudioPlayer(contentsOf: URL(fileURLWithPath: sound.rawValue))
			player.prepareToPlay()
			player.play()
			player.delegate = self
			player.volume = soundEffectsVolume
		} catch {
			print("Error!")
		}
	}
	
//	func playNextSong() {
//		let defaultSong = Bundle.main.url(forResource: "Epic-Synthline", withExtension: "wav")
//
//		guard let availableAudioPaths = availableAudioPaths else {
//			playSong(defaultSong)
//			return
//		}
//
//		if shuffleSongs {
//			currentSongIndex = Int(arc4random()) % availableAudioPaths.count
//		} else {
//			currentSongIndex += 1
//		}
//
//		currentSongIndex %= availableAudioPaths.count
//
//		let url = URL(fileURLWithPath: availableAudioPaths[currentSongIndex] )
//		playSong(url)
//	}
//
//	func playPreviousSong() {
//		let defaultSong = Bundle.main.url(forResource: "Epic-Synthline", withExtension: "wav")
//
//		guard let availableAudioPaths = availableAudioPaths else {
//			playSong(defaultSong)
//			return
//		}
//
//		if shuffleSongs {
//			currentSongIndex = Int(arc4random()) % availableAudioPaths.count
//		} else {
//			currentSongIndex -= 1
//		}
//		currentSongIndex %= availableAudioPaths.count
//		if currentSongIndex < 0 { currentSongIndex = availableAudioPaths.count - 1}
//		let url = URL(fileURLWithPath: availableAudioPaths[currentSongIndex] )
//		playSong(url)
//	}
//
//	func playSong(_ url: URL?) {
//		guard let url = url else { return }
//		currentSongTitle = url.lastPathComponent
//
//		do {
//			try AVAudioSession.sharedInstance().setCategory(.soloAmbient, mode: .default)
//			try AVAudioSession.sharedInstance().setActive(true)
//			if backgroundPlayer != nil {
//				backgroundPlayer.stop()
//			}
//			backgroundPlayer = try AVAudioPlayer(contentsOf: url)
//			backgroundPlayer.numberOfLoops = -1
//			backgroundPlayer.volume = backgroundSoundVolume
//			backgroundPlayer.prepareToPlay()
//			backgroundPlayer.play()
//		} catch let error {
//			print(error.localizedDescription)
//		}
//	}
//
//	func startBackgroundSound() {
//		guard !(backgroundPlayer?.isPlaying ?? true) else { return }
//		playNextSong()
//	}
//
//	@objc func stopBackgroundSound() {
//		guard let bp = backgroundPlayer else { return }
//		guard bp.volume > 0 else { bp.stop(); return }
//		bp.volume -= 0.05
//		perform(#selector(stopBackgroundSound), with: nil, afterDelay: 0.25)
//		print(bp.volume)
//	}
	
	func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
		guard flag else { return }
		self.player.stop()
		self.soundDidFinish?()
	}
	
}
