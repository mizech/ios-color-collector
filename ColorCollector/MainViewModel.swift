import Foundation
import SwiftUI

@Observable
class MainViewModel {
	public static let gameLength = 120 // Seconds
	public static let prepLength = 15
	let countColors = 9
	
	private let feasibleColors: [String: ColorObject] = [
		Color.blue.description: ColorObject(
			repr: Color.blue,
			feasibleColor: RectColor.blue
		),
		Color.brown.description: ColorObject(
			repr: Color.brown,
			feasibleColor: RectColor.brown
		),
		Color.green.description: ColorObject(
			repr: Color.green,
			feasibleColor: RectColor.green),
		Color.indigo.description: ColorObject(
			repr: Color.indigo,
			feasibleColor: RectColor.indigo
		),
		Color.orange.description: ColorObject(
			repr: Color.orange,
			feasibleColor: RectColor.orange),
		Color.yellow.description: ColorObject(
			repr: Color.yellow,
			feasibleColor: RectColor.yellow)
	]
	private(set) var targetColorsArray = [ColorObject]()
	private(set) var actualColorsArray = [ColorObject]()
	private(set) var suggestedColor = Color.blue
	private(set) var currentSeconds = gameLength
	private(set) var isGameRunning = false
	private(set) var showTarget = false
	
	var isPrepTime: Bool {
		currentSeconds > (MainViewModel.gameLength - MainViewModel.prepLength)
	}
	
	func toggleShowTarget() {
		showTarget.toggle()
	}

	func initRanColorArray() {
		targetColorsArray.removeAll()
		actualColorsArray.removeAll()
		
		for _ in 0..<countColors {
			if let currColor = feasibleColors.randomElement() {
				targetColorsArray
					.append(currColor.value)
				actualColorsArray
					.append(
						ColorObject(
							repr: Color.gray,
							feasibleColor: RectColor.gray
						)
					)
			}
		}
	}
	
	func updateColors(with color: Color, at index: Int) {
		let colorDesc = color.description.lowercased()
		
		let key = if colorDesc.contains(RectColor.blue.rawValue) {
			RectColor.blue.rawValue
		} else if colorDesc.contains(RectColor.brown.rawValue) {
			RectColor.brown.rawValue
		} else if colorDesc.contains(RectColor.green.rawValue) {
			RectColor.green.rawValue
		} else if colorDesc.contains(RectColor.indigo.rawValue) {
			RectColor.indigo.rawValue
		} else if colorDesc.contains(RectColor.orange.rawValue) {
			RectColor.orange.rawValue
		} else {
			RectColor.yellow.rawValue
		}
		
		if let feasibleColor = feasibleColors[key]?.feasibleColor {
			actualColorsArray[index] = ColorObject(
				repr: color,
				feasibleColor: feasibleColor
			)
		}
	}
	
	func decrementCurrSecs() {
		currentSeconds -= 1
	}
	
	func isGameOver() -> Bool {
		var isGameWon = true
		
		for i in 0..<countColors {
			if actualColorsArray[i].feasibleColor != targetColorsArray[i].feasibleColor {
				if actualColorsArray[i].feasibleColor != RectColor.gray {
					actualColorsArray[i].borderWidth = 6
				}
				
				isGameWon = false
			} else {
				actualColorsArray[i].borderWidth = 0
			}
		}
		
		return isGameWon
	}
	
	func randomSuggestedColor() {
		if let color = feasibleColors.randomElement() {
			suggestedColor = color.value.repr
		}
	}
	
	func startNewGame() {
		setInitialState()
		isGameRunning = true
	}
	
	func toggleIsGameRunning(newVal: Bool) {
		isGameRunning = newVal
	}
	
	func setInitialState() {
		actualColorsArray.removeAll()
		
		for _ in 0..<countColors {
			actualColorsArray
				.append(
					ColorObject(
						repr: Color.gray,
						feasibleColor: RectColor.gray
					)
				)
		}
		
		randomSuggestedColor()
		isGameRunning = false
		currentSeconds = MainViewModel.gameLength
		initRanColorArray()
	}
}

