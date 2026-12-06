import SwiftUI

enum ReaderTheme {
    static let background = Color(red: 0.035, green: 0.035, blue: 0.045)
    static let panel = Color(red: 0.085, green: 0.085, blue: 0.10)
    static let red = Color(red: 0.92, green: 0.08, blue: 0.16)

    static func card<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .padding()
            .background(panel)
            .cornerRadius(16)
    }
}
