import Combine
import SwiftUI

struct ContentView: View {
	@Environment(MainViewModel.self) private var mainVM
	@State private var isConfirmShown = false
	@State private var isGameOverShown = false
	@State private var messageText = "Congratulations. You have won!"
	
	let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
	
	let columns = [GridItem(.adaptive(minimum: 100)),
				   GridItem(.adaptive(minimum: 100)),
				   GridItem(.adaptive(minimum: 100))]
	var body: some View {
		NavigationStack {
			Group {
				if mainVM.isGameRunning == false && mainVM.currentSeconds == MainViewModel.gameLength {
					ContentUnavailableView("Start a new game", systemImage: "gamecontroller")
				} else {
					VStack() {
						Text("\(mainVM.currentSeconds)")
							.font(.system(size: 64))
							.fontWeight(.bold)
							.foregroundStyle(
								mainVM.currentSeconds <= 15 ? Color.pink
								: Color.black)
						LazyVGrid(columns: columns, spacing: 8) {
							ForEach(0..<9, id: \.self) { i in
								let currItem = mainVM.isPrepTime || mainVM.showTarget
									? mainVM.targetColorsArray[i]
									: mainVM.actualColorsArray[i]
								Rectangle()
									.fill(currItem.repr)
									.border(
										Color.pink,
										width: currItem.borderWidth
									)
									.frame(width: 100, height: 100)
									.clipShape(RoundedRectangle(cornerRadius: 8))
									.dropDestination(for: Color.self) { colors, _ in
										if let color = colors.first {
											mainVM.updateColors(with: color, at: i)
											mainVM.randomSuggestedColor()
											isGameOverShown = mainVM.isGameOver()
										}
									}
							}
						}
						HStack {
							Spacer()
							Rectangle()
								.fill(mainVM.suggestedColor)
								.frame(width: 100, height: 100)
								.clipShape(RoundedRectangle(cornerRadius: 8))
								.draggable(mainVM.suggestedColor) {
									RoundedRectangle(cornerRadius: 16)
										.fill(mainVM.suggestedColor)
										.frame(width: 100, height: 100)
										.opacity(0.6)
								}
								.onTapGesture {
									mainVM.randomSuggestedColor()
								}.disabled(mainVM.isPrepTime == true)
							Spacer()
						}
						.padding(.top, 10)
					}
				}
			}
			.toolbar {
				ToolbarItem(placement: .topBarTrailing) {
					Button {
						if mainVM.isGameRunning == false {
							mainVM.startNewGame()
						} else {
							mainVM.toggleIsGameRunning(newVal: false)
							isConfirmShown = true
						}
					} label: {
						Image(systemName: "arrow.clockwise.circle")
					}.confirmationDialog("Restart Game", isPresented: $isConfirmShown) {
						Button {
							isConfirmShown = false
							mainVM.toggleIsGameRunning(newVal: true)
						} label: {
							Text("Cancel")
						}

						Button {
							mainVM.startNewGame()
						} label: {
							Text("Restart")
						}
					} message: {
						Text("Restart Game: Are you sure?")
					}
				}
			}
			.alert("Game over", isPresented: $isGameOverShown) {
				Button("OK") {
					mainVM.setInitialState()
				}
				if (mainVM.currentSeconds == 0) {
					Button("Show target") {
						mainVM.toggleShowTarget()
					}
				}
			} message: {
				Text(messageText)
			}
			.onReceive(timer) { _ in
				if mainVM.isGameRunning == true {
					mainVM.decrementCurrSecs()
					
					if mainVM.currentSeconds == 0 {
						messageText = "You have run out of time and lost."
						mainVM.toggleIsGameRunning(newVal: false)
						isGameOverShown = true
					}
				}
			}
		}
	}
}

#Preview {
	ContentView()
}
