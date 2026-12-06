import SwiftUI

struct ReviewView: View {
    @EnvironmentObject private var library: ReaderLibrary
    @StateObject private var speech = SpeechReader()
    @State private var index = 0
    @State private var revealed = false

    private var cards: [SavedPhrase] { library.phrases.filter { !$0.isLearned } }
    private var current: SavedPhrase? {
        guard !cards.isEmpty else { return nil }
        return cards[min(index, cards.count - 1)]
    }

    var body: some View {
        NavigationView {
            ZStack {
                ReaderTheme.background.ignoresSafeArea()
                VStack(spacing: 20) {
                    if let phrase = current {
                        Text("CARD \(min(index + 1, cards.count)) OF \(cards.count)")
                            .font(.caption.bold()).tracking(2).foregroundColor(ReaderTheme.red)

                        VStack(spacing: 18) {
                            Text(phrase.text)
                                .font(.title2.bold())
                                .multilineTextAlignment(.center)
                                .foregroundColor(.white)

                            if revealed {
                                Divider().background(Color.gray)
                                Text(phrase.meaning.isEmpty ? "No meaning added" : phrase.meaning)
                                    .font(.title3)
                                    .multilineTextAlignment(.center)
                                    .foregroundColor(.secondary)
                            } else {
                                Text("Try to remember the meaning")
                                    .font(.subheadline).foregroundColor(.secondary)
                            }

                            Button { speech.speak(phrase.text) } label: {
                                Label("Listen", systemImage: "speaker.wave.2.fill")
                                    .foregroundColor(.white).padding(.horizontal, 20).padding(.vertical, 10)
                                    .background(ReaderTheme.red).cornerRadius(10)
                            }
                        }
                        .frame(maxWidth: .infinity, minHeight: 260)
                        .padding(22)
                        .background(ReaderTheme.panel)
                        .cornerRadius(22)

                        Button { withAnimation { revealed.toggle() } } label: {
                            Text(revealed ? "Hide meaning" : "Show meaning")
                                .font(.headline).frame(maxWidth: .infinity).padding()
                                .background(Color.white.opacity(0.10)).cornerRadius(12)
                        }

                        HStack {
                            Button("Previous") { move(-1) }
                                .disabled(index == 0)
                            Spacer()
                            Button("Next") { move(1) }
                                .disabled(index >= cards.count - 1)
                        }
                        .tint(.red)
                    } else {
                        Image(systemName: "checkmark.seal.fill").font(.system(size: 48)).foregroundColor(.green)
                        Text("All caught up!").font(.title.bold())
                        Text("Save more words from your PDFs or mark unlearned words in Vocabulary.")
                            .multilineTextAlignment(.center).foregroundColor(.secondary)
                    }
                    Spacer()
                }
                .padding()
            }
            .navigationTitle("Flashcard Review")
            .navigationBarTitleDisplayMode(.inline)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }

    private func move(_ step: Int) {
        index = max(0, min(index + step, max(cards.count - 1, 0)))
        revealed = false
    }
}
