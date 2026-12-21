import Foundation
import SwiftUI

@Observable
class MainViewModel {
	public static let initialSeconds = 250
	
	private let feasibleColors = [
		Color.blue,
		Color.brown,
		Color.cyan,
		Color.green,
		Color.indigo,
		Color.mint,
		Color.orange,
		Color.pink,
		Color.red,
		Color.teal,
		Color.yellow
	]
	private(set) var colors = [Color]()
	private(set) var ranColorArray = [Color]()
	private(set) var suggestedColor = Color.blue
	private(set) var usedColors = [Color]()
	private(set) var currentSeconds = initialSeconds
	private(set) var isGameRunning = false
	
	init() {
		initRanColorArray()
	}
	
	func initRanColorArray() {
		ranColorArray.removeAll()
		for _ in 0..<9 {
			ranColorArray.append(feasibleColors.randomElement() ?? Color.blue)
			usedColors.append(Color.gray)
		}
	}
	
	func updateColors(with color: Color, at index: Int) {
		// Prevent out-of-bounds access
		guard colors.indices.contains(index) else {
			print("Index out of range: \(index)")
			return
		}
		
		usedColors[index] = color
	}
	
	func decrementCurrentSeconds() {
		currentSeconds -= 1
	}
	
	func isGameOver() -> Bool {
		return colors.allSatisfy { color in
			color != Color.gray
		}
	}
	
	func randomSuggestedColor() {
		if let color = feasibleColors.randomElement() {
			suggestedColor = color
		}
	}
	
	func startNewGame() {
		setInitialState()
		isGameRunning = true
	}
	
	func toggleIsGameRunning() {
		isGameRunning.toggle()
	}
	
	func setInitialState() {
		usedColors.removeAll()
		
		colors.removeAll()
		for _ in 0..<16 {
			colors.append(Color.gray)
		}
		
		randomSuggestedColor()
		isGameRunning = false
		currentSeconds = MainViewModel.initialSeconds
		initRanColorArray()
	}
}

