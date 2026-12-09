import AVFoundation
import SwiftUI

struct ArtworkDetailView: View {
    let artwork: Artwork
    @State private var speechSynthesizer = AVSpeechSynthesizer()

    private let englishVoice = AVSpeechSynthesisVoice(language: "en-US")

    private var speechText: String {
        [artwork.title, artwork.artistName, artwork.date, artwork.medium]
            .compactMap { $0 }
            .joined(separator: ". ")
    }

    var body: some View {
        GalleryPage {
            ArtworkImage(artwork: artwork)

            VStack(alignment: .leading, spacing: 8) {
                Text(artwork.title ?? "Title unavailable")
                    .font(GalleryTheme.editorial(.largeTitle))
                    .accessibilityAddTraits(.isHeader)
                if let artist = artwork.artistName {
                    Text(artist)
                        .font(.headline)
                        .foregroundStyle(GalleryTheme.mutedInk)
                }

                Button(action: speakArtwork) {
                    Label("Listen to artwork", systemImage: "speaker.wave.2")
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
                .disabled(speechText.isEmpty || englishVoice == nil)
            }

            VStack(alignment: .leading, spacing: 16) {
                if let date = artwork.date {
                    metadata("Date", value: date)
                }
                if let medium = artwork.medium {
                    metadata("Medium", value: medium)
                }
                if let collection = artwork.collection {
                    metadata("Collection", value: collection)
                }
            }
        }
        .navigationTitle("Artwork")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbar(.hidden, for: .tabBar)
        .onDisappear {
            speechSynthesizer.stopSpeaking(at: .immediate)
        }
    }

    private func speakArtwork() {
        let text = speechText
        guard !text.isEmpty, let englishVoice, !speechSynthesizer.isSpeaking else { return }

        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = englishVoice
        speechSynthesizer.speak(utterance)
    }

    private func metadata(_ label: LocalizedStringKey, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption.weight(.semibold))
                .foregroundStyle(GalleryTheme.accent)
            Text(value)
                .font(.body)
        }
        .accessibilityElement(children: .combine)
    }
}
