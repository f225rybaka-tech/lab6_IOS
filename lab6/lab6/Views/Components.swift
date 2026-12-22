import SwiftUI

// Показує вміст залежно від стану завантаження
struct StateView<Value, Content: View>: View {
    let state: LoadState<Value>
    let retry: () -> Void
    @ViewBuilder let content: (Value) -> Content

    var body: some View {
        switch state {
        case .idle:
            Color.clear
        case .loading:
            ProgressView("Завантаження…")
                .frame(maxWidth: .infinity)
        case .loaded(let value):
            content(value)
        case .failed(let message):
            VStack(spacing: 12) {
                Text(message).multilineTextAlignment(.center)
                Button("Спробувати ще", action: retry)
                    .buttonStyle(.borderedProminent)
            }
            .padding()
            .frame(maxWidth: .infinity)
        }
    }
}

// Обкладинка з заглушкою, якщо зображення немає
struct CoverImage: View {
    let url: URL?
    let size: CGFloat

    var body: some View {
        AsyncImage(url: url) { image in
            image.resizable().scaledToFill()
        } placeholder: {
            Image(systemName: "music.note")
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.gray.opacity(0.2))
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

struct AlbumRow: View {
    let album: Album

    var body: some View {
        HStack(spacing: 12) {
            CoverImage(url: album.imageURL, size: 56)
            VStack(alignment: .leading) {
                Text(album.name).font(.headline)
                Text("\(album.artistNames) · \(album.year)")
                    .font(.subheadline)
                    .foregroundStyle(.tint)   // колір з налаштувань
            }
        }
    }
}
