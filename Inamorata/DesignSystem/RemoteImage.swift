import SwiftUI
import UIKit

actor ImageLoader {
    static let shared = ImageLoader()

    private let cache = NSCache<NSURL, UIImage>()
    private let session: URLSession
    private var inFlight: [URL: Task<UIImage, Error>] = [:]

    private init() {
        let configuration = URLSessionConfiguration.default
        configuration.urlCache = URLCache(
            memoryCapacity: 32 * 1024 * 1024,
            diskCapacity: 256 * 1024 * 1024
        )
        configuration.requestCachePolicy = .returnCacheDataElseLoad
        session = URLSession(configuration: configuration)
        cache.totalCostLimit = 120 * 1024 * 1024
    }

    func image(for url: URL) async throws -> UIImage {
        if let cached = cache.object(forKey: url as NSURL) {
            return cached
        }

        // Aynı görsel için eşzamanlı istekleri tek indirmeye indirger.
        if let existing = inFlight[url] {
            return try await existing.value
        }

        let task = Task { try await download(url) }
        inFlight[url] = task

        do {
            let image = try await task.value
            inFlight[url] = nil
            return image
        } catch {
            inFlight[url] = nil
            throw error
        }
    }

    private func download(_ url: URL) async throws -> UIImage {
        let (data, response) = try await session.data(from: url)

        if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            throw URLError(.badServerResponse)
        }

        guard let raw = UIImage(data: data) else {
            throw URLError(.cannotDecodeContentData)
        }

        let image: UIImage

        if raw.size.width > 1_400 {
            image = raw.preparingThumbnail(of: CGSize(width: 1_200, height: 1_600)) ?? raw
        } else {
            image = raw
        }

        let cost = Int(image.size.width * image.size.height * image.scale * image.scale * 4)
        cache.setObject(image, forKey: url as NSURL, cost: cost)
        return image
    }
}

struct RemoteImage: View {
    let url: URL?
    var contentMode: ContentMode = .fill

    @State private var image: UIImage?
    @State private var failed = false

    var body: some View {
        ZStack {
            Theme.surfaceRaised

            if let image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: contentMode)
                    .transition(.opacity)
            } else if failed {
                Image(systemName: "photo")
                    .font(.system(size: 24, weight: .light))
                    .foregroundStyle(Theme.textTertiary)
            } else {
                Rectangle()
                    .fill(Theme.surfaceRaised)
                    .shimmering()
            }
        }
        .clipped()
        .task(id: url) {
            await load()
        }
    }

    private func load() async {
        image = nil
        failed = false

        guard let url else {
            failed = true
            return
        }

        do {
            let loaded = try await ImageLoader.shared.image(for: url)
            guard !Task.isCancelled else { return }

            withAnimation(.easeOut(duration: 0.35)) {
                image = loaded
            }
        } catch {
            guard !Task.isCancelled else { return }
            failed = true
        }
    }
}

struct ShimmerModifier: ViewModifier {
    @State private var phase: CGFloat = -1

    func body(content: Content) -> some View {
        content
            .overlay {
                GeometryReader { proxy in
                    LinearGradient(
                        colors: [.clear, Color.white.opacity(0.07), .clear],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: proxy.size.width * 0.6)
                    .offset(x: phase * proxy.size.width * 1.6)
                }
                .clipped()
            }
            .onAppear {
                phase = -1
                withAnimation(.linear(duration: 1.4).repeatForever(autoreverses: false)) {
                    phase = 1
                }
            }
    }
}

extension View {
    func shimmering() -> some View {
        modifier(ShimmerModifier())
    }
}
