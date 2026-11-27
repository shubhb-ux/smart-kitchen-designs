import SwiftUI
import UIKit

extension Color {
    static let cookCream = Color(red: 249/255, green: 246/255, blue: 242/255)
    static let cookPeach = Color(red: 243/255, green: 228/255, blue: 220/255)
    static let cookInk = Color(red: 55/255, green: 39/255, blue: 29/255)
    static let cookProgress = Color(red: 225/255, green: 205/255, blue: 195/255)
    static let cookLine = Color(red: 201/255, green: 196/255, blue: 190/255)
}

extension Font {
    static func cookArial(_ style: TextStyle = .body, bold: Bool = false) -> Font {
        let size: CGFloat
        switch style {
        case .largeTitle: size = 37
        case .title: size = 29
        case .title2: size = 26
        case .title3: size = 23
        case .callout: size = 16
        default: size = 17
        }
        return .custom(arialFace(bold: bold), size: size, relativeTo: style)
    }

    static func cookArial(size: CGFloat, bold: Bool = false) -> Font {
        .custom(arialFace(bold: bold), fixedSize: size)
    }

    static func cookArial(size: CGFloat, relativeTo style: TextStyle, bold: Bool = false) -> Font {
        .custom(arialFace(bold: bold), size: size, relativeTo: style)
    }

    private static func arialFace(bold: Bool) -> String {
        bold ? "Arial-BoldMT" : "ArialMT"
    }
}

struct CookButton: View {
    @Environment(\.cookAvailableHeight) private var viewportHeight
    @Environment(\.cookAvailableWidth) private var availableWidth
    let title: String
    var icon: String? = nil
    var filled = false
    var navigation = false
    var preferredWidth: CGFloat?
    var leading = false
    var action: () -> Void
    @ScaledMetric(relativeTo: .title2) private var textSize = 29.0
    @ScaledMetric(relativeTo: .title3) private var navSize = 27.0

    init(_ title: String, icon: String? = nil, filled: Bool = false, navigation: Bool = false,
         preferredWidth: CGFloat? = nil, leading: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.filled = filled
        self.navigation = navigation
        self.preferredWidth = preferredWidth
        self.leading = leading
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if let icon { Image(systemName: icon).accessibilityHidden(true) }
                Text(title)
                    .font(.cookArial(size: navigation ? navSize : textSize, bold: true))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .font(.system(size: navigation ? navSize : textSize, weight: .semibold))
            .multilineTextAlignment(leading ? .leading : .center)
            .foregroundStyle(filled ? .white : .cookInk)
            .padding(.horizontal, 16).padding(.vertical, viewportHeight < 700 ? 7 : 11)
            .frame(maxWidth: navigation && preferredWidth == nil ? nil : .infinity,
                   minHeight: viewportHeight < 700 ? 48 : 58, alignment: leading ? .leading : .center)
            .frame(width: preferredWidth.map { min($0, availableWidth) })
            .background(filled ? Color.cookInk : .cookCream, in: Capsule())
            .overlay(Capsule().strokeBorder(filled ? .clear : .cookLine, lineWidth: 1))
        }
        .buttonStyle(CookPress())
    }
}

struct CookPress: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.opacity(configuration.isPressed ? 0.69 : 1)
    }
}

struct CookPanel<Content: View>: View {
    @Environment(\.cookAvailableHeight) private var viewportHeight
    var light = false
    var centered = false
    @ViewBuilder var content: Content
    var body: some View {
        VStack(alignment: centered ? .center : .leading, spacing: viewportHeight < 700 ? 9 : 14) { content }
            .frame(maxWidth: .infinity, alignment: centered ? .center : .leading)
            .padding(viewportHeight < 700 ? 14 : 21)
            .background(light ? Color.cookCream : .cookPeach, in: RoundedRectangle(cornerRadius: 28))
            .overlay(RoundedRectangle(cornerRadius: 28).strokeBorder(Color.cookLine, lineWidth: 1))
    }
}

private struct CookAvailableHeight: EnvironmentKey {
    static let defaultValue: CGFloat = 900
}

private struct CookAvailableWidth: EnvironmentKey {
    static let defaultValue: CGFloat = 1024
}

extension EnvironmentValues {
    var cookAvailableHeight: CGFloat {
        get { self[CookAvailableHeight.self] }
        set { self[CookAvailableHeight.self] = newValue }
    }

    var cookAvailableWidth: CGFloat {
        get { self[CookAvailableWidth.self] }
        set { self[CookAvailableWidth.self] = newValue }
    }
}

struct CookSplit<First: View, Second: View>: View {
    @Environment(\.cookAvailableWidth) private var availableWidth
    @Environment(\.dynamicTypeSize) private var dynamicSize
    @ViewBuilder var first: First
    @ViewBuilder var second: Second
    var body: some View {
        let layout = availableWidth >= 750 && !dynamicSize.isAccessibilitySize
            ? AnyLayout(HStackLayout(alignment: .top, spacing: 20))
            : AnyLayout(VStackLayout(alignment: .leading, spacing: 16))
        layout {
            first.frame(maxWidth: .infinity)
            second.frame(maxWidth: .infinity)
        }
    }
}

struct CookArt: View {
    @Environment(\.cookAvailableHeight) private var viewportHeight
    let name: String
    var height: CGFloat = 235
    var fit = false
    var label: String? = nil
    var fillProposedHeight = false
    var body: some View {
        let isRecipeArt = name.hasPrefix("recipe-art-") || name.hasPrefix("recipe-finish-")
        Group {
            let bundle = Bundle.main
            let asset = bundle.url(forResource: name, withExtension: "png", subdirectory: "Assets")
                ?? bundle.url(forResource: name, withExtension: "jpg", subdirectory: "Assets")
            if let url = asset,
               let image = UIImage(contentsOfFile: url.path) {
                Image(uiImage: image).resizable()
                    .aspectRatio(contentMode: fit || isRecipeArt ? .fit : .fill)
            } else {
                Image(systemName: "photo").resizable().scaledToFit().padding(24)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: fillProposedHeight || height < 140 ? height : min(height, max(100, viewportHeight * (viewportHeight < 700 ? 0.32 : 0.43))))
        .clipped()
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .accessibilityLabel(label ?? "")
        .accessibilityHidden(label == nil)
    }
}

struct CookRow: View {
    @Environment(\.cookAvailableHeight) private var viewportHeight
    let title: String
    var detail: String? = nil
    var image: String? = nil
    var icon: String? = nil
    var selected = false
    var action: (() -> Void)? = nil

    private var content: some View {
        HStack(spacing: 14) {
            if let image {
                CookArt(name: image, height: viewportHeight < 700 ? 39 : 57, fit: ["microwave","kettle"].contains(image)).frame(width: 77)
            } else if let icon {
                Image(systemName: icon).font(.title2).accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.cookArial(.title2, bold: true))
                if let detail { Text(detail).font(.cookArial(.title3)) }
            }
            Spacer(minLength: 0)
            if selected { Image(systemName: "checkmark").font(.title3.bold()).accessibilityHidden(true) }
        }
        .padding(10)
        .frame(minHeight: viewportHeight < 700 ? 48 : 61)
        .foregroundStyle(Color.cookInk)
        .background(selected ? Color.cookPeach : .cookCream, in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Color.cookLine, lineWidth: selected ? 2 : 1))
        .accessibilityElement(children: .combine)
    }

    var body: some View {
        if let action {
            Button(action: action) { content }.buttonStyle(CookPress())
                .accessibilityAddTraits(selected ? .isSelected : [])
        } else { content }
    }
}

struct VoiceBar: View {
    @Environment(\.cookAvailableHeight) private var viewportHeight
    private var discSize: CGFloat { viewportHeight < 700 ? 46 : 58 }
    let label: String
    let listening: Bool
    let active: Bool
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: listening ? "waveform" : "mic.fill")
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundStyle(Color.cookInk)
                    .frame(width: discSize, height: discSize)
                    .background(.white, in: Circle()).accessibilityHidden(true)
                Text(label).font(.cookArial(.title2, bold: true))
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .padding(7)
            .frame(maxWidth: 342)
            .foregroundStyle(.white)
            .background(Color.cookInk, in: Capsule())
        }
        .frame(maxWidth: .infinity)
        .buttonStyle(CookPress())
        .accessibilityHint(active ? "Cancels the command" : "Starts listening for a navigation command")
    }
}

private struct CookHomeColumns: Layout {
    var gap: CGFloat = 16
    var leftFraction: CGFloat = 0.57
    var minimumHeight: CGFloat = 0

    private func widths(_ width: CGFloat) -> (CGFloat, CGFloat) {
        let usable = max(0, width - gap)
        return (usable * leftFraction, usable * (1 - leftFraction))
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard subviews.count == 2 else { return .zero }
        let natural = subviews[0].sizeThatFits(.unspecified).width + subviews[1].sizeThatFits(.unspecified).width + gap
        let width = proposal.width ?? natural
        let (left, right) = widths(width)
        let recipe = subviews[0].sizeThatFits(ProposedViewSize(width: left, height: nil))
        let tiles = subviews[1].sizeThatFits(ProposedViewSize(width: right, height: nil))
        return CGSize(width: width, height: max(minimumHeight, max(recipe.height, tiles.height)))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count == 2 else { return }
        let (left, right) = widths(bounds.width)
        subviews[0].place(at: bounds.origin, anchor: .topLeading,
                          proposal: ProposedViewSize(width: left, height: bounds.height))
        subviews[1].place(at: CGPoint(x: bounds.minX + left + gap, y: bounds.minY), anchor: .topLeading,
                          proposal: ProposedViewSize(width: right, height: bounds.height))
    }
}

struct CookHomeDashboard: View {
    @Environment(\.cookAvailableWidth) private var width
    @Environment(\.cookAvailableHeight) private var height
    @Environment(\.dynamicTypeSize) private var typeSize
    let startCooking, showRecipes, showGroceries, showAppliances, showRoutine: () -> Void

    var body: some View {
        let wide = width >= 730 && !typeSize.isAccessibilitySize
        let row = wide ? AnyLayout(HStackLayout(spacing: 18)) : AnyLayout(VStackLayout(spacing: 14))
        VStack(spacing: 24) {
            row {
                CookArt(name: "recipe-finish-tomato", height: min(260, height * 0.30), fit: true)
                    .frame(maxWidth: wide ? width * 0.32 : .infinity)
                VStack(alignment: .leading, spacing: 18) {
                    Text("Cook a meal").font(.cookArial(.largeTitle, bold: true)).accessibilityAddTraits(.isHeader)
                    Text("Tomato pasta").font(.cookArial(.title))
                    row {
                        CookButton("Start cooking", filled: true, action: startCooking)
                        CookButton("See all recipes", action: showRecipes)
                    }.padding(.top, wide ? 24 : 0)
                }
            }
            .padding(24).frame(maxWidth: .infinity)
            .background(Color.cookPeach, in: RoundedRectangle(cornerRadius: 32))
            row {
                tile("Groceries", "home-groceries", showGroceries)
                tile("Appliances", "home-appliances", showAppliances)
                tile("My routine", "home-routine", showRoutine)
            }
        }
    }

    private func tile(_ title: String, _ art: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 16) {
                CookArt(name: art, height: min(148, height * 0.17), fit: true)
                    .frame(width: min(152, width * 0.24))
                Text(title).font(.cookArial(.title, bold: true))
            }
            .padding(24).frame(maxWidth: .infinity, alignment: .leading)
            .foregroundStyle(Color.cookInk)
            .background(Color.cookPeach, in: RoundedRectangle(cornerRadius: 28))
        }.buttonStyle(CookPress())
    }
}

struct CookReferencePair<Left: View, Right: View>: View {
    @Environment(\.cookAvailableWidth) private var width
    @Environment(\.cookAvailableHeight) private var height
    @Environment(\.dynamicTypeSize) private var typeSize
    var leftFraction: CGFloat = 0.5
    @ViewBuilder var left: Left
    @ViewBuilder var right: Right

    var body: some View {
        if width >= 730 && !typeSize.isAccessibilitySize {
            CookHomeColumns(gap: 20, leftFraction: leftFraction, minimumHeight: min(565, max(260, height - 290))) {
                left; right
            }
        } else {
            VStack(spacing: 15) { left; right }
        }
    }
}

struct CookReferencePanel<Content: View>: View {
    @Environment(\.cookAvailableHeight) private var height
    var light = false
    var inset: CGFloat? = nil
    var centered = false
    @ViewBuilder var content: Content
    var body: some View {
        VStack(alignment: centered ? .center : .leading, spacing: height < 700 ? 10 : 17) { content }
            .padding(inset ?? (height < 700 ? 16 : 24))
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: centered ? .top : .topLeading)
            .multilineTextAlignment(centered ? .center : .leading)
            .background(light ? Color.cookCream : .cookPeach, in: RoundedRectangle(cornerRadius: 28))

    }
}

struct CookReferencePhoto: View {
    @Environment(\.cookAvailableWidth) private var width
    @Environment(\.cookAvailableHeight) private var height
    @Environment(\.dynamicTypeSize) private var typeSize
    let name: String
    let label: String
    var body: some View {
        let stacked = width < 730 || typeSize.isAccessibilitySize
        let compactHeight = min(350, max(164, height * 0.38))
        GeometryReader { area in
            CookArt(name: name, height: area.size.height, label: label, fillProposedHeight: true)
                .frame(width: area.size.width, height: area.size.height)
                .background(Color.cookPeach)
        }
        .frame(minHeight: stacked ? compactHeight : 240,
               maxHeight: stacked ? compactHeight : .infinity)
        .clipped()
        .clipShape(RoundedRectangle(cornerRadius: 28))
    }
}

struct CookReferenceRow: View {
    @Environment(\.cookAvailableWidth) private var width
    @Environment(\.cookAvailableHeight) private var height
    @Environment(\.dynamicTypeSize) private var typeSize
    let title: String
    var detail: String? = nil
    var image: String? = nil
    var symbol: String? = nil
    var selected = false
    var portrait = false
    var fills = false
    var action: (() -> Void)? = nil

    private var content: some View {
        let imageHeight: CGFloat = portrait ? 56 : (height < 700 ? 65 : 95)
        let imageWidth: CGFloat = portrait ? imageHeight : (typeSize.isAccessibilitySize ? 68 : min(172, max(68, width * 0.15)))
        return HStack(spacing: height < 700 ? 11 : 18) {
            if let image {
                CookArt(name: image, height: imageHeight, fit: ["microwave", "kettle"].contains(image))
                    .frame(width: imageWidth).clipShape(RoundedRectangle(cornerRadius: portrait ? 30 : 9))
            } else if let symbol {
                Image(systemName: symbol).font(.title2).frame(width: 38).accessibilityHidden(true)
            }
            Text(title)
                .font(.cookArial(size: fills ? 30 : (portrait ? 31 : 27), relativeTo: .title))
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 2)
            if let detail {
                Text(detail).font(.cookArial(size: 26, relativeTo: .title3))
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(minWidth: fills ? 78 : nil, alignment: .leading)
            }
            if selected && portrait { Image(systemName: "checkmark").font(.title2.bold()).accessibilityHidden(true) }
        }
        .padding(.vertical, portrait ? 12 : 10)
        .padding(.horizontal, fills ? (height < 700 ? 14 : 24) : (portrait ? 12 : 10))
        .frame(maxWidth: .infinity, minHeight: height < 700 ? 53 : 72, maxHeight: fills ? .infinity : nil, alignment: .leading)
        .foregroundStyle(selected && fills ? Color.white : .cookInk)
        .background(selected && fills ? Color.cookInk : (fills || selected ? .cookPeach : .clear), in: RoundedRectangle(cornerRadius: 20))
        .accessibilityElement(children: .combine)
    }

    var body: some View {
        if let action {
            Button(action: action) { content }.buttonStyle(CookPress())
                .accessibilityAddTraits(selected ? .isSelected : [])
        } else { content }
    }
}

struct CookRecipeGrid<Card: View>: View {
    @Environment(\.cookAvailableWidth) private var width
    @Environment(\.dynamicTypeSize) private var typeSize
    @ViewBuilder var card: Card
    var body: some View {
        let count = typeSize.isAccessibilitySize || width < 460 ? 1 : (width < 840 ? 2 : 3)
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 22), count: count), spacing: 16) { card }
    }
}

struct CookRecipeCard<Content: View>: View {
    @Environment(\.cookAvailableHeight) private var height
    let name: String
    let image: String
    @ViewBuilder var content: Content
    var body: some View {
        VStack(alignment: .center, spacing: 12) {
            CookArt(name: image, height: min(320, max(138, height * 0.333)), label: nil, fillProposedHeight: true)
            VStack(alignment: .center, spacing: 12) {
                Text(name).font(.cookArial(.largeTitle, bold: true)).lineLimit(nil).fixedSize(horizontal: false, vertical: true)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 8)
                Spacer(minLength: height < 700 ? 8 : 24)
                content.padding(.horizontal, 6)
            }
        }
        .padding(height < 700 ? 12 : 20)
        .frame(maxWidth: .infinity, minHeight: min(502, height * 0.60), alignment: .top)
        .background(Color.cookPeach, in: RoundedRectangle(cornerRadius: 28))

    }
}

struct CookStatusPanel<Content: View>: View {
    @Environment(\.cookAvailableHeight) private var height
    @Environment(\.dynamicTypeSize) private var typeSize
    @ViewBuilder var content: Content
    var body: some View {
        CookReferencePanel(light: true, centered: true) {
            VStack(spacing: height < 700 ? 12 : 26) { content }
                .frame(maxWidth: 760)
                .frame(maxWidth: .infinity, minHeight: typeSize.isAccessibilitySize ? nil : min(475, max(260, height - 340)))
        }
    }
}

// CookPal demo clips contain one chunk of JPEG video frames at 24 fps.
private struct CookDemoClip {
    let bytes: Data
    let frames: [Range<Int>]

    init?(url: URL) {
        guard let bytes = try? Data(contentsOf: url, options: .mappedIfSafe) else { return nil }

        func atom(_ name: String, in range: Range<Int>) -> Range<Int>? {
            var offset = range.lowerBound
            while offset + 8 <= range.upperBound {
                let length = Self.word(bytes, offset)
                guard length >= 8, length <= range.upperBound - offset else { return nil }
                if bytes[(offset + 4)..<(offset + 8)].elementsEqual(name.utf8) {
                    return (offset + 8)..<(offset + length)
                }
                offset += length
            }
            return nil
        }

        guard let payload = atom("mdat", in: 0..<bytes.count),
              let movie = atom("moov", in: 0..<bytes.count),
              let track = atom("trak", in: movie),
              let media = atom("mdia", in: track),
              let mediaInfo = atom("minf", in: media),
              let table = atom("stbl", in: mediaInfo),
              let sizes = atom("stsz", in: table),
              sizes.count >= 12, Self.word(bytes, sizes.lowerBound + 4) == 0 else { return nil }

        let count = Self.word(bytes, sizes.lowerBound + 8)
        guard count > 0, count <= (sizes.count - 12) / 4 else { return nil }

        var position = payload.lowerBound
        var frames: [Range<Int>] = []
        for index in 0..<count {
            let length = Self.word(bytes, sizes.lowerBound + 12 + index * 4)
            guard length > 0, length <= payload.upperBound - position else { return nil }
            frames.append(position..<(position + length))
            position += length
        }
        self.bytes = bytes
        self.frames = frames
    }

    func image(at index: Int) -> UIImage? {
        UIImage(data: bytes.subdata(in: frames[index]))
    }

    private static func word(_ data: Data, _ offset: Int) -> Int {
        data[offset..<(offset + 4)].reduce(0) { ($0 << 8) | Int($1) }
    }
}

@MainActor
private final class CookStepPlayback: ObservableObject {
    @Published private(set) var failedToLoad = false
    @Published private(set) var frame: UIImage?
    @Published private(set) var isPlaying = false
    private var video: CookDemoClip?
    private var frameNumber = 0
    private var playbackTask: Task<Void, Never>?

    func open(_ url: URL) {
        close()
        video = CookDemoClip(url: url)
        frame = video?.image(at: 0)
        failedToLoad = frame == nil
        play()
    }

    func play() {
        guard let video, frame != nil, !isPlaying else { return }
        if frameNumber >= video.frames.count - 1 { frameNumber = 0 }
        isPlaying = true
        playbackTask = Task { [weak self] in
            let clock = ContinuousClock()
            var nextFrame = clock.now
            while let self, !Task.isCancelled {
                self.frame = video.image(at: self.frameNumber)
                if self.frameNumber == video.frames.count - 1 {
                    self.stop()
                    break
                }
                self.frameNumber += 1
                nextFrame += .seconds(1.0 / 24)
                do { try await clock.sleep(until: nextFrame) }
                catch { break }
            }
        }
    }

    func stop() {
        playbackTask?.cancel()
        playbackTask = nil
        isPlaying = false
    }

    func replay() {
        stop()
        frameNumber = 0
        play()
    }

    func close() {
        stop()
        video = nil
        failedToLoad = false
        frame = nil
        frameNumber = 0
    }
}

struct CookStepVideoPreview: View {
    @StateObject private var playback = CookStepPlayback()
    @Environment(\.scenePhase) private var scenePhase
    let step: CookingStep
    let clip: String

    private var videoURL: URL? {
        Bundle.main.url(forResource: clip, withExtension: "mov", subdirectory: "Assets")
    }

    var body: some View {
        CookReferencePhoto(name: step.art, label: step.title)
            .accessibilityHidden(playback.frame != nil)
            .overlay {
                if let frame = playback.frame {
                    inlineVideo(frame)
                } else if playback.failedToLoad {
                    Text("Couldn’t load the video.")
                        .font(.cookArial(.headline, bold: true))
                        .padding(12)
                        .background(Color.cookCream, in: RoundedRectangle(cornerRadius: 12))
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 28))
            .onAppear {
                if let url = videoURL { playback.open(url) }
            }
            .onDisappear(perform: playback.close)
            .onChange(of: scenePhase) { _, phase in
                if phase != .active { playback.stop() }
            }
    }

    private func inlineVideo(_ frame: UIImage) -> some View {
        VStack(spacing: 0) {
            GeometryReader { area in
                Image(uiImage: frame)
                    .resizable()
                    .scaledToFit()
                    .frame(width: area.size.width, height: area.size.height)
                    .accessibilityLabel("Video demonstration for " + step.title)
            }

            HStack(spacing: 8) {
                Button {
                    if playback.isPlaying { playback.stop() } else { playback.play() }
                } label: {
                    Image(systemName: playback.isPlaying ? "pause.fill" : "play.fill")
                        .frame(width: 48, height: 48)
                }
                .accessibilityLabel(playback.isPlaying ? "Pause video" : "Play video")

                Button(action: playback.replay) {
                    Image(systemName: "arrow.counterclockwise")
                        .frame(width: 48, height: 48)
                }
                .accessibilityLabel("Replay video")

            }
            .font(.title3.bold())
            .foregroundStyle(.white)
            .buttonStyle(CookPress())
            .padding(.horizontal, 8)
            .background(Color.cookInk, in: Capsule())
            .padding(.bottom, 12)
        }
        .background(Color.cookPeach)
    }
}

struct CookGroceriesPanels: View {
    @Environment(\.cookAvailableWidth) private var width
    @Environment(\.cookAvailableHeight) private var height
    @Environment(\.dynamicTypeSize) private var typeSize
    let toBuy: [Grocery]
    let atHome: [Grocery]
    let select: (Grocery) -> Void
    let buy: () -> Void

    var body: some View {
        CookReferencePair {
            CookReferencePanel {
                Text("You need to buy").font(.cookArial(.largeTitle, bold: true)).accessibilityAddTraits(.isHeader)
                if toBuy.isEmpty {
                    Text("Your shopping list is empty.").font(.cookArial(.title2))
                } else if toBuy.count > 3 || height < 700 {
                    let columns = width >= 850 && !typeSize.isAccessibilitySize ? 2 : 1
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: columns), spacing: 8) {
                        ForEach(toBuy) { item in
                            CookRow(title: item.name, icon: "cart") { select(item) }
                        }
                    }
                } else {
                    ForEach(toBuy) { item in
                        CookReferenceRow(title: item.name, image: item.art) { select(item) }
                    }
                }
                Spacer(minLength: 2)
                CookButton("Buy groceries", filled: true, action: buy)
            }
        } right: {
            CookReferencePanel(light: true) {
                Text("You have").font(.cookArial(.largeTitle, bold: true)).accessibilityAddTraits(.isHeader)
                if atHome.isEmpty {
                    Text("No groceries marked as bought.").font(.cookArial(.title2))
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(atHome) { item in
                                CookReferenceRow(title: item.name, image: item.art) { select(item) }
                            }
                        }
                        .padding(.trailing, 10)
                    }
                    .scrollIndicators(.visible)
                    .defaultScrollAnchor(.top)
                    .frame(height: min(390, max(164, height - 400)))
                    .accessibilityLabel("Groceries you have")
                }
            }
        }
    }
}

struct CookRecipeCelebration: View {
    @Environment(\.cookAvailableHeight) private var height
    @Environment(\.cookAvailableWidth) private var width
    @ScaledMetric(relativeTo: .largeTitle) private var headlineSize = 82.0
    @ScaledMetric(relativeTo: .title) private var messageSize = 37.0

    let recipe: Recipe
    let goHome: () -> Void

    private var compact: Bool { height < 700 || width < 650 }
    private var plateSize: CGFloat { min(420, width * 0.314, height * 0.49) }

    var body: some View {
        VStack(spacing: compact ? 12 : 18) {
            VStack(spacing: compact ? 4 : 8) {
                Text("You did it!")
                    .font(.cookArial(size: compact ? headlineSize * 0.64 : headlineSize, bold: true))
                    .accessibilityAddTraits(.isHeader)
                Text("Your \(recipe.name.lowercased()) is ready.")
                    .font(.cookArial(size: compact ? messageSize * 0.72 : messageSize))
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)

            artwork

            CookButton("Go to home", action: goHome)
                .frame(maxWidth: max(200, width * 0.422))
        }
        .frame(maxWidth: .infinity)
        .padding(.top, compact ? 8 : height * 0.055)
        .padding(.bottom, compact ? 6 : 12)
        .accessibilityElement(children: .contain)
    }

    private var artwork: some View {
        HStack(spacing: plateSize * 0.055) {
            accent
            ZStack {
                Circle().fill(Color(red: 1, green: 0.84, blue: 0.50))
                CookArt(name: recipe.art, height: plateSize * 0.94, fit: true, fillProposedHeight: true)
                    .frame(width: plateSize * 0.94)
            }
            .frame(width: plateSize, height: plateSize)
            accent.scaleEffect(x: -1, y: 1)
        }
        .accessibilityHidden(true)
    }

    private var accent: some View {
        let size = plateSize * 0.16
        return VStack(spacing: size * 0.18) {
            Image(systemName: "sparkle")
                .font(.system(size: size * 0.82, weight: .semibold))
                .foregroundStyle(Color(red: 0.91, green: 0.55, blue: 0.02))
            Circle()
                .trim(from: 0.25, to: 0.46)
                .stroke(Color(red: 0.84, green: 0.28, blue: 0.14),
                        style: StrokeStyle(lineWidth: size * 0.16, lineCap: .round))
                .frame(width: size, height: size)
        }
        .frame(width: size)
    }
}

struct CookApplianceGrid<Content: View>: View {
    @Environment(\.cookAvailableWidth) private var width
    @Environment(\.dynamicTypeSize) private var typeSize
    @ViewBuilder var content: Content

    var body: some View {
        let count = typeSize.isAccessibilitySize || width < 430 ? 1 : (width < 750 ? 2 : (width < 950 ? 3 : 4))
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: count), spacing: 16) {
            content
        }
    }
}

struct CookApplianceTile: View {
    @Environment(\.cookAvailableHeight) private var height
    let appliance: Appliance
    let status: String
    var action: (() -> Void)? = nil

    private var tile: some View {
        VStack(spacing: 6) {
            CookArt(name: appliance.id, height: height < 700 ? 88 : 146, fit: true)
            Text(appliance.name).font(.cookArial(size: appliance.id == "moka-pot" ? 22 : 27, relativeTo: .title2, bold: true))
            Text(status).font(.cookArial(.title3))

        }
        .multilineTextAlignment(.center)
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: height < 700 ? 166 : 235)
        .background(Color.cookPeach, in: RoundedRectangle(cornerRadius: 28))

        .accessibilityElement(children: .combine)
    }

    var body: some View {
        if let action {
            Button(action: action) { tile }.buttonStyle(CookPress())
        } else {
            tile
        }
    }
}

struct CookRoutineScreen: View {
    @Environment(\.cookAvailableHeight) private var height
    let task: Routine
    let finished: Set<String>
    let step: Int
    let select: (Routine) -> Void
    let advance: () -> Void
    let goHome: () -> Void
    let reset: () -> Void

    private var completed: Bool { finished.contains(task.id) }
    private var illustrationHeight: CGFloat { min(340, max(155, height * 0.27)) }

    var body: some View {
        CookReferencePair(leftFraction: 0.418) {
            VStack(spacing: height < 700 ? 10 : 14) {
                ForEach(Routine.all) { item in
                    CookReferenceRow(
                        title: item.name, detail: finished.contains(item.id) ? "Done" : "To do",
                        symbol: item.symbol, selected: item.id == task.id, fills: true
                    ) { select(item) }
                }
            }
        } right: {
            CookReferencePanel {
                if completed {
                    title
                    completedTask
                } else {
                    let (instruction, artwork) = task.instructions[step]
                    stepHeading
                    CookArt(name: artwork, height: illustrationHeight, fit: true, fillProposedHeight: true)
                    Text(instruction).font(.cookArial(.title))
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity)
                        .multilineTextAlignment(.center)
                    Spacer(minLength: 2)
                    CookButton(step == task.instructions.count - 1 ? "Mark as done" : "Next step", filled: true, action: advance)
                }
            }
        }
    }

    private var title: some View {
        Text(task.name)
            .font(.cookArial(size: 36, relativeTo: .largeTitle, bold: true))
            .accessibilityAddTraits(.isHeader)
    }

    private var stepHeading: some View {
        let count = Text("Step \(step + 1) of \(task.instructions.count)").font(.cookArial(size: 26, relativeTo: .title3))
        return ViewThatFits(in: .horizontal) {
            HStack {
                title.fixedSize()
                Spacer(minLength: 12)
                count.fixedSize()
            }
            VStack(alignment: .leading, spacing: 4) {
                title
                count
            }
        }
    }

    private var completedTask: some View {
        VStack(spacing: height < 700 ? 10 : 18) {
            Spacer(minLength: 4)
            CookArt(name: "home-routine", height: illustrationHeight * 0.66, fit: true, fillProposedHeight: true)
                .overlay {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 32, weight: .semibold))
                        .foregroundStyle(Color.cookCream, Color(red: 35/255, green: 132/255, blue: 97/255))
                        .offset(x: illustrationHeight * 0.23, y: illustrationHeight * 0.23)
                        .accessibilityHidden(true)
                }
            Text("\(task.name) is marked done.")
                .font(.cookArial(.title))
                .multilineTextAlignment(.center)
            Spacer(minLength: 6)
            CookButton("Back to home", filled: true, action: goHome)
            Button("Do this again", action: reset)
                .font(.cookArial(size: 20, relativeTo: .title3)).tint(.cookInk)
                .frame(minHeight: 44)
        }
        .frame(maxWidth: .infinity)
    }
}
