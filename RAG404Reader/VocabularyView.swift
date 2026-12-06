import SwiftUI

struct VocabularyView: View {
    @EnvironmentObject private var library: ReaderLibrary
    @StateObject private var speech = SpeechReader()
    @State private var search = ""
    @State private var editingPhrase: SavedPhrase?

    private var filtered: [SavedPhrase] {
        search.isEmpty ? library.phrases : library.phrases.filter {
            $0.text.localizedCaseInsensitiveContains(search) ||
            $0.meaning.localizedCaseInsensitiveContains(search)
        }
    }

    var body: some View {
        NavigationView {
            List {
                Section {
                    TextField("Search words and sentences", text: $search)
                }
                if filtered.isEmpty {
                    Text("No saved phrases yet. Select text in a PDF and tap Save.")
                        .foregroundColor(.secondary)
                }
                ForEach(filtered) { phrase in
                    VStack(alignment: .leading, spacing: 9) {
                        HStack(alignment: .top) {
                            Text(phrase.text).font(.headline).foregroundColor(.primary)
                            Spacer()
                            Button { speech.speak(phrase.text) } label: {
                                Image(systemName: "speaker.wave.2.fill").foregroundColor(.red)
                            }
                            Button { editingPhrase = phrase } label: {
                                Image(systemName: "pencil").foregroundColor(.secondary)
                            }
                        }
                        if !phrase.meaning.isEmpty {
                            Text(phrase.meaning).font(.subheadline).foregroundColor(.secondary)
                        }
                        Toggle("Learned", isOn: Binding(
                            get: { phrase.isLearned },
                            set: { value in var updated = phrase; updated.isLearned = value; library.update(updated) }
                        ))
                        .font(.caption)
                        .tint(.red)
                    }
                    .padding(.vertical, 5)
                }
                .onDelete { offsets in
                    library.delete(ids: offsets.map { filtered[$0].id })
                }
            }
            .listStyle(InsetGroupedListStyle())
            .navigationTitle("My Vocabulary")
            .toolbar { EditButton() }
            .sheet(item: $editingPhrase) { phrase in
                EditPhraseView(phrase: phrase) { library.update($0) }
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

struct EditPhraseView: View {
    @Environment(\.presentationMode) private var presentationMode
    @State var phrase: SavedPhrase
    let onSave: (SavedPhrase) -> Void

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("English")) {
                    TextEditor(text: $phrase.text).frame(minHeight: 100)
                }
                Section(header: Text("Arabic meaning")) {
                    TextField("Meaning", text: $phrase.meaning)
                }
                Section {
                    Toggle("Learned", isOn: $phrase.isLearned)
                }
            }
            .navigationTitle("Edit Phrase")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { presentationMode.wrappedValue.dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(phrase)
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
    }
}
