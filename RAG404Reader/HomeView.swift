import SwiftUI
import UniformTypeIdentifiers

struct HomeView: View {
    @EnvironmentObject private var library: ReaderLibrary
    @State private var showImporter = false
    @State private var showVocabulary = false
    @State private var showReview = false
    @State private var openedPDF: URL?
    @State private var showReader = false

    private var documentsURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    var body: some View {
        NavigationView {
            ZStack {
                ReaderTheme.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        NavigationLink(destination: Group {
                            if let pdfURL = openedPDF {
                                PDFReaderView(url: pdfURL).environmentObject(library)
                            } else {
                                Text("No PDF selected")
                            }
                        }, isActive: $showReader) {
                            EmptyView()
                        }.hidden()

                        header

                        Button { showImporter = true } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "plus.square.fill").font(.title2)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("Open a PDF book").font(.headline)
                                    Text("Import from Files on your iPhone").font(.caption).opacity(0.8)
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                            }
                            .foregroundColor(.white)
                            .padding(18)
                            .background(ReaderTheme.red)
                            .cornerRadius(16)
                        }

                        HStack(spacing: 12) {
                            statCard(title: "Saved", value: "\(library.phrases.count)", icon: "bookmark.fill")
                            statCard(title: "Learned", value: "\(library.phrases.filter { $0.isLearned }.count)", icon: "checkmark.circle.fill")
                        }

                        VStack(alignment: .leading, spacing: 12) {
                            sectionTitle("YOUR STUDY TOOLS")
                            toolRow(icon: "rectangle.stack.fill", title: "My Vocabulary", detail: "Search and manage saved phrases") {
                                showVocabulary = true
                            }
                            toolRow(icon: "rectangle.on.rectangle.angled", title: "Flashcard Review", detail: "Test your memory with saved phrases") {
                                showReview = true
                            }
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            sectionTitle("HOW TO READ")
                            Text("Open a PDF, select an English word or sentence, then use Speak, Highlight, or Save. Your highlights are written into the PDF file.")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        .padding()
                        .background(ReaderTheme.panel)
                        .cornerRadius(16)
                    }
                    .padding()
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showVocabulary) { VocabularyView().environmentObject(library) }
            .sheet(isPresented: $showReview) { ReviewView().environmentObject(library) }
            .fileImporter(isPresented: $showImporter, allowedContentTypes: [.pdf], allowsMultipleSelection: false) { result in
                importPDF(result)
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text("RAG 404").font(.system(size: 14, weight: .black, design: .rounded)).tracking(4).foregroundColor(ReaderTheme.red)
            Text("Reader").font(.system(size: 36, weight: .bold, design: .rounded))
            Text("Read. Listen. Remember.").font(.subheadline).foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 12)
    }

    private func statCard(title: String, value: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon).foregroundColor(ReaderTheme.red)
            Text(value).font(.title.bold())
            Text(title).font(.caption).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(ReaderTheme.panel)
        .cornerRadius(14)
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title).font(.caption.bold()).tracking(1.5).foregroundColor(ReaderTheme.red)
    }

    private func toolRow(icon: String, title: String, detail: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon).font(.title3).foregroundColor(ReaderTheme.red).frame(width: 28)
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(.headline).foregroundColor(.white)
                    Text(detail).font(.caption).foregroundColor(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundColor(.gray)
            }
            .padding()
            .background(ReaderTheme.panel)
            .cornerRadius(14)
        }
    }

    private func importPDF(_ result: Result<[URL], Error>) {
        guard case .success(let urls) = result, let source = urls.first else { return }
        let hasAccess = source.startAccessingSecurityScopedResource()
        defer { if hasAccess { source.stopAccessingSecurityScopedResource() } }

        let destination = documentsURL.appendingPathComponent(source.lastPathComponent)
        do {
            if FileManager.default.fileExists(atPath: destination.path) {
                try FileManager.default.removeItem(at: destination)
            }
            try FileManager.default.copyItem(at: source, to: destination)
            openedPDF = destination
            showReader = true
        } catch {
            // The import is safely ignored; the user can retry with a different filename.
        }
    }
}

extension Notification.Name {
    static let openImportedPDF = Notification.Name("openImportedPDF")
    static let saveReaderPhrase = Notification.Name("saveReaderPhrase")
}
