import SwiftUI
import PDFKit

struct PDFReaderView: View {
    let url: URL
    @EnvironmentObject private var library: ReaderLibrary
    @StateObject private var speech = SpeechReader()
    @State private var selectedText = ""
    @State private var highlightColor: HighlightColor = .yellow
    @State private var showSaveSheet = false
    @State private var meaning = ""
    @State private var pageNumber = 1
    @State private var pageCount = 0
    @State private var message = ""

    var body: some View {
        VStack(spacing: 0) {
            PDFKitReader(url: url, selectedText: $selectedText, highlightColor: highlightColor,
                         pageNumber: $pageNumber, pageCount: $pageCount)
                .background(Color.white)

            controls
        }
        .background(ReaderTheme.background)
        .navigationTitle(url.lastPathComponent)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showSaveSheet) {
            NavigationView {
                Form {
                    Section(header: Text("English word or sentence")) {
                        Text(selectedText).foregroundColor(.primary)
                    }
                    Section(header: Text("Arabic meaning (optional)")) {
                        TextField("كتب المعنى هنا", text: $meaning)
                    }
                }
                .navigationTitle("Save to Vocabulary")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { showSaveSheet = false }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            library.add(text: selectedText, meaning: meaning)
                            meaning = ""
                            showSaveSheet = false
                            message = "Saved to vocabulary"
                        }
                    }
                }
            }
        }
        .alert(isPresented: Binding(get: { !message.isEmpty }, set: { if !$0 { message = "" } })) {
            Alert(title: Text(message))
        }
    }

    private var controls: some View {
        VStack(spacing: 11) {
            HStack {
                Label("Page \(pageNumber) / \(max(pageCount, 1))", systemImage: "doc.text")
                    .font(.caption).foregroundColor(.secondary)
                Spacer()
                Text(selectedText.isEmpty ? "Select text in the PDF" : "Text selected")
                    .font(.caption).foregroundColor(selectedText.isEmpty ? .gray : ReaderTheme.red)
            }

            HStack(spacing: 9) {
                Button { speech.speak(selectedText) } label: {
                    Label("Speak", systemImage: "speaker.wave.2.fill")
                        .frame(maxWidth: .infinity).padding(10)
                        .background(ReaderTheme.red).cornerRadius(10)
                }
                .disabled(selectedText.isEmpty)

                Button { speech.stop() } label: {
                    Image(systemName: "stop.fill").frame(width: 42).padding(10)
                        .background(ReaderTheme.panel).cornerRadius(10)
                }

                Button { showSaveSheet = true } label: {
                    Image(systemName: "bookmark.fill").frame(width: 42).padding(10)
                        .background(ReaderTheme.panel).cornerRadius(10)
                }
                .disabled(selectedText.isEmpty)
            }

            HStack(spacing: 10) {
                Text("Highlight").font(.caption).foregroundColor(.secondary)
                Picker("Highlight color", selection: $highlightColor) {
                    ForEach(HighlightColor.allCases) { color in
                        Text(color.title).tag(color)
                    }
                }
                .pickerStyle(MenuPickerStyle())
                .tint(.white)

                Button {
                    NotificationCenter.default.post(name: .applyPDFHighlight, object: nil,
                                                    userInfo: ["color": highlightColor.rawValue])
                    message = "Highlight applied to selected text"
                } label: {
                    Text("Apply").font(.caption.bold()).padding(.horizontal, 13).padding(.vertical, 8)
                        .background(ReaderTheme.red).cornerRadius(9)
                }
                .disabled(selectedText.isEmpty)
            }

            HStack {
                Text("Voice: \(speech.voiceDescription)").font(.caption2).foregroundColor(.secondary).lineLimit(1)
                Spacer()
                Text("Speed").font(.caption2).foregroundColor(.secondary)
                Slider(value: $speech.rate, in: 0.35...0.58).frame(maxWidth: 130).tint(ReaderTheme.red)
            }
        }
        .padding()
        .background(ReaderTheme.background)
    }
}

enum HighlightColor: String, CaseIterable, Identifiable {
    case yellow, green, blue, pink
    var id: String { rawValue }
    var title: String { rawValue.capitalized }
    var uiColor: UIColor {
        switch self {
        case .yellow: return UIColor.systemYellow.withAlphaComponent(0.42)
        case .green: return UIColor.systemGreen.withAlphaComponent(0.35)
        case .blue: return UIColor.systemBlue.withAlphaComponent(0.32)
        case .pink: return UIColor.systemPink.withAlphaComponent(0.34)
        }
    }
}

extension Notification.Name {
    static let applyPDFHighlight = Notification.Name("applyPDFHighlight")
}

struct PDFKitReader: UIViewRepresentable {
    let url: URL
    @Binding var selectedText: String
    let highlightColor: HighlightColor
    @Binding var pageNumber: Int
    @Binding var pageCount: Int

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> PDFView {
        let pdfView = PDFView()
        pdfView.autoScales = true
        pdfView.displayMode = .singlePageContinuous
        pdfView.displayDirection = .vertical
        pdfView.backgroundColor = .white
        pdfView.document = PDFDocument(url: url)
        context.coordinator.pdfView = pdfView

        NotificationCenter.default.addObserver(context.coordinator,
            selector: #selector(Coordinator.selectionChanged),
            name: Notification.Name.PDFViewSelectionChanged, object: pdfView)
        NotificationCenter.default.addObserver(context.coordinator,
            selector: #selector(Coordinator.pageChanged),
            name: Notification.Name.PDFViewPageChanged, object: pdfView)
        NotificationCenter.default.addObserver(context.coordinator,
            selector: #selector(Coordinator.applyHighlight(_:)),
            name: .applyPDFHighlight, object: nil)

        pageCount = pdfView.document?.pageCount ?? 0
        return pdfView
    }

    func updateUIView(_ uiView: PDFView, context: Context) {}

    final class Coordinator: NSObject {
        var parent: PDFKitReader
        weak var pdfView: PDFView?

        init(_ parent: PDFKitReader) { self.parent = parent }

        @objc func selectionChanged() {
            DispatchQueue.main.async {
                self.parent.selectedText = self.pdfView?.currentSelection?.string ?? ""
            }
        }

        @objc func pageChanged() {
            guard let view = pdfView, let page = view.currentPage,
                  let document = view.document else { return }
            DispatchQueue.main.async {
                self.parent.pageNumber = (document.index(for: page) + 1)
            }
        }

        @objc func applyHighlight(_ notification: Notification) {
            guard let view = pdfView,
                  let selection = view.currentSelection,
                  let document = view.document else { return }

            let raw = notification.userInfo?["color"] as? String ?? "yellow"
            let color = HighlightColor(rawValue: raw) ?? .yellow

            let lineSelections = selection.selectionsByLine()
            for lineSelection in lineSelections {
                for page in lineSelection.pages {
                    let bounds = lineSelection.bounds(for: page)
                    guard !bounds.isEmpty else { continue }
                    let annotation = PDFAnnotation(bounds: bounds, forType: .highlight, withProperties: nil)
                    annotation.color = color.uiColor
                    page.addAnnotation(annotation)
                }
            }
            _ = document.write(to: parent.url)
            view.clearSelection()
            DispatchQueue.main.async { self.parent.selectedText = "" }
        }
    }
}
