import SafariServices
import SwiftUI

@main
struct CookPalApp: App {
    var body: some Scene {
        WindowGroup { CookPalScreen().preferredColorScheme(.light) }
    }
}

@MainActor
private final class CookPalPresentation: ObservableObject {
    @Published var command = ""
    @Published var invalidCommand = ""
    @Published var settingsOpen = false
    @Published var showsUberEats = false
    @Published var draftKey = ""
    @Published var keyStatus = ""
    @Published var ovenWasTurnedOff = false
}

struct CookPalScreen: View {
    @StateObject private var presentation = CookPalPresentation()
    @StateObject private var kitchen = Kitchen()
    @StateObject private var voice = VoiceSession()
    @ScaledMetric(relativeTo: .largeTitle) private var titleSize = 54.0
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    private static let uberEatsGroceries = URL(string: "https://www.ubereats.com/gb/near-me/grocery")!
    typealias Page = Kitchen.Page

    private var narrationStep: String? {
        guard kitchen.page == .cook || kitchen.page == .video else { return nil }
        return "\(kitchen.recipe.id)/\(kitchen.step)"
    }

    var body: some View {
        GeometryReader { geometry in
            let compact = geometry.size.height < 700
            let inset: CGFloat = geometry.size.width < 700 ? 16 : 40
            let footerGap: CGFloat = compact ? 12 : 24
            ScrollViewReader { proxy in
                ViewThatFits(in: .vertical) {
                    VStack(spacing: footerGap) {
                        pageContent(compact: compact)
                        Spacer(minLength: 0)
                        voiceFooter
                    }
                    ScrollView {
                        pageContent(compact: compact)
                            .padding(.bottom, footerGap)
                    }
                    .safeAreaInset(edge: .bottom, spacing: 0) {
                        voiceFooter.padding(.bottom, 4)
                            .background(Color.cookCream)
                    }
                }
                .onChange(of: kitchen.page) { _, _ in
                    presentation.settingsOpen = false
                    proxy.scrollTo("top", anchor: .top)
                }
            }
            .environment(\.cookAvailableWidth, min(1320, max(0, geometry.size.width - inset * 2)))
            .environment(\.cookAvailableHeight, geometry.size.height)
            .padding(.horizontal, inset)
            .padding(.top, compact ? 12 : 24)
            .padding(.bottom, compact ? 8 : 20)
            .frame(maxWidth: 1380)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .font(.cookArial())
        .foregroundStyle(Color.cookInk)
        .background(Color.cookCream.ignoresSafeArea())
        .fullScreenCover(isPresented: $presentation.showsUberEats) {
            VStack(spacing: 0) {
                CookUberEatsPage(url: Self.uberEatsGroceries) { presentation.showsUberEats = false }
                voiceFooter.padding(.horizontal).padding(.vertical, 8)
            }
            .background(Color.cookCream)
            .foregroundStyle(Color.cookInk)
        }
        .onChange(of: narrationStep) { previous, current in
            if current != nil && voice.phase == .idle { readStep() }
            else if previous != nil { voice.stopStepNarration() }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background {
                voice.cancel()
                voice.stopStepNarration()
            }
        }
    }

    private func pageContent(compact: Bool) -> some View {
        VStack(alignment: .leading, spacing: compact ? 11 : 18) {
            header(compact: compact).id("top")
            if presentation.settingsOpen { voiceSettings }
            content
            if kitchen.inviteReady {
                CookButton("\(kitchen.contact) is ready. Join video call", icon: "video.fill") {
                    kitchen.inviteReady = false
                    kitchen.go(.video)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var voiceFooter: some View {
        VStack(alignment: .leading, spacing: 4) {
            if !presentation.invalidCommand.isEmpty {
                Text(presentation.invalidCommand).font(.cookArial(.callout)).fixedSize(horizontal: false, vertical: true)
            } else if voice.phase == .idle && !voice.message.isEmpty {
                ViewThatFits(in: .horizontal) {
                    HStack { Text(voice.message).font(.cookArial(.callout)); Spacer(); voiceSettingsButton }
                    VStack(alignment: .leading, spacing: 6) { Text(voice.message).font(.cookArial(.callout)); voiceSettingsButton }
                }
            }
            if voice.phase == .listening {
                Text(voice.detectedSpeech ? "I can hear you." : "Say a command, like ‘Show my groceries’.").font(.cookArial(.callout)).fixedSize(horizontal: false, vertical: true)
            }
            if !voice.heard.isEmpty && (voice.phase != .idle || voice.message.isEmpty) {
                Text("Heard: \(voice.heard)").font(.cookArial(.callout)).lineLimit(2)
            }
            VoiceBar(label: voiceLabel, listening: voice.phase == .listening, active: voice.phase != .idle) {
                if voice.phase != .idle { voice.cancel() }
                else {
                    presentation.invalidCommand = ""
                    presentation.settingsOpen = false
                    voice.start(onCommand: handle)
                }
            }
            .contextMenu {
                Button("Voice settings", systemImage: "gearshape") { openVoiceSettings() }
            }
        }
    }

    private var voiceLabel: String {
        switch voice.phase {
        case .idle: "Speak to navigate"
        case .requesting: "Starting microphone…"
        case .listening: "Listening…"
        case .processing: "Checking command…"
        }
    }

    private var pageTitle: String {
        switch kitchen.page {
        case .home: "Home"
        case .recipes: "Recipes"
        case .ingredients, .cook: kitchen.recipe.name
        case .done: "You did it!"
        case .groceries: "Groceries"
        case .grocery: kitchen.grocery.name
        case .shopping: "Buy groceries"
        case .appliances: "Appliances"
        case .oven: "Oven"
        case .routine: "My routine"
        case .help: "Call for help or invite others"
        case .timer: "Cooking timer"
        case .calling, .connected, .unanswered: "Call for help"
        case .invited: "Invite others"
        case .video: "Cooking with \(kitchen.contact)"
        }
    }

    private var backTarget: (String, Page)? {
        switch kitchen.page {
        case .home, .done: nil
        case .recipes, .groceries, .appliances, .routine: ("Back to home", .home)
        case .ingredients, .cook: ("Back to recipes", .recipes)
        case .grocery, .shopping: ("Back to groceries", .groceries)
        case .oven: ("Back to appliances", .appliances)
        case .timer, .video: ("Back to recipe", .cook)
        case .calling: nil
        case .help, .connected, .unanswered, .invited:
            (kitchen.helpReturn == .cook ? "Back to recipe" : "Back", kitchen.helpReturn)
        }
    }

    private func header(compact: Bool) -> some View {
        VStack(alignment: .leading, spacing: compact ? 7 : 12) {
            if let (label, target) = backTarget {
                ViewThatFits(in: .horizontal) {
                    HStack {
                        backButton(label, target)
                        Spacer()
                        if kitchen.page == .cook { helpButton }
                    }
                    VStack(alignment: .leading, spacing: 12) {
                        backButton(label, target)
                        if kitchen.page == .cook { helpButton }
                    }
                }
            }
            if kitchen.page != .done {
                Text(pageTitle).font(.cookArial(size: compact ? titleSize * 0.75 : titleSize, bold: true))
                    .accessibilityAddTraits(.isHeader)
            }
        }
    }

    private var voiceSettingsButton: some View {
        CookButton("Voice settings", icon: "gearshape", navigation: true) { openVoiceSettings() }
    }

    private func openVoiceSettings() {
        voice.cancel()
        presentation.invalidCommand = ""
        presentation.draftKey = ""
        presentation.keyStatus = ""
        presentation.showsUberEats = false
        presentation.settingsOpen = true
    }

    private func backButton(_ label: String, _ target: Page) -> some View {
        CookButton(label, icon: "arrow.left", navigation: true, leading: false) { kitchen.back(to: target) }
    }

    private var helpButton: some View {
        CookButton("Call for help / Invite others", navigation: true) { kitchen.go(.help) }
    }

    @ViewBuilder private var content: some View {
        switch kitchen.page {
        case .home: home
        case .recipes: recipes
        case .ingredients: ingredients
        case .cook: recipeStep(video: false)
        case .done: recipeDone
        case .groceries: groceries
        case .grocery: groceryItem
        case .shopping: shopping
        case .appliances: appliances
        case .oven: oven
        case .routine: routine
        case .help: help
        case .timer: timer
        case .calling, .connected, .unanswered, .invited: callStatus
        case .video: recipeStep(video: true)
        }
    }

    private var home: some View {
        CookHomeDashboard(
            startCooking: { kitchen.begin(Recipe.all[0]) },
            showRecipes: { kitchen.go(.recipes) },
            showGroceries: { kitchen.go(.groceries) },
            showAppliances: { kitchen.go(.appliances) },
            showRoutine: { kitchen.go(.routine) }
        )
    }

    private var recipes: some View {
        CookRecipeGrid {
            ForEach(Recipe.all) { recipe in
                CookRecipeCard(name: recipe.name, image: recipe.art) {
                    CookButton("View recipe", filled: recipe.id == "tomato") {
                        kitchen.recipe = recipe
                        kitchen.go(.ingredients)
                    }
                    .accessibilityLabel("View \(recipe.name) recipe")
                }
            }
        }
    }

    private var ingredients: some View {
        CookReferencePair(leftFraction: 0.48) {
            CookReferencePhoto(name: kitchen.recipe.art, label: kitchen.recipe.name)
        } right: {
            CookReferencePanel {
                Text("What you need").font(.cookArial(.largeTitle, bold: true)).accessibilityAddTraits(.isHeader)
                ForEach(kitchen.recipe.ingredients, id: \.self) { name in
                    CookReferenceRow(title: name, image: [
                        "Cooked penne": "recipe-art-cooked-penne", "Tomato pasta sauce": "recipe-art-sauce", "Basil pesto": "recipe-art-basil-pesto",
                        "Salad leaves": "recipe-art-salad-step1", "Cherry tomatoes & chickpeas": "recipe-art-tomatoes-chickpeas",
                        "Cooked chicken": "recipe-art-cooked-chicken"
                    ][name])
                }
                Spacer(minLength: 10)
                CookButton("Start cooking", filled: true) { kitchen.begin(kitchen.recipe) }
            }
        }
    }

    private func recipeStep(video: Bool) -> some View {
        CookReferencePair(leftFraction: video ? 0.50 : 0.575) {
            if video {
                CookReferencePanel(centered: true) {
                    portrait(kitchen.contact, size: 165)
                    Text(kitchen.contact).font(.cookArial(.largeTitle, bold: true))
                    Text("Demo video call is on").font(.cookArial(.title2))
                    Spacer(minLength: 10)
                    CookButton("End video call", icon: "phone.down.fill", filled: true) { kitchen.endCall() }
                }
            } else if let clip = kitchen.currentStep.demonstration {
                CookStepVideoPreview(step: kitchen.currentStep, clip: clip)
                    .id(clip)
            } else {
                CookReferencePhoto(name: kitchen.currentStep.art, label: kitchen.currentStep.title)
            }
        } right: {
            CookReferencePanel(light: true, inset: 0) {
                if video { Text(kitchen.recipe.name).font(.cookArial(.largeTitle, bold: true)) }
                Text("Step \(kitchen.step + 1) of \(kitchen.recipe.steps.count)").font(.cookArial(size: 27, relativeTo: .title2))
                if video {
                    CookArt(name: kitchen.currentStep.art, height: 215, label: kitchen.currentStep.title)
                    Text(kitchen.currentStep.title + ".")
                        .font(.cookArial(size: 30, relativeTo: .title))
                        .frame(maxWidth: .infinity)
                        .multilineTextAlignment(.center)
                    Spacer(minLength: 4)
                } else {
                    if kitchen.recipe.steps.count > 1 {
                        HStack(spacing: 9) {
                            ForEach(kitchen.recipe.steps.indices, id: \.self) { index in
                                Capsule().fill(index <= kitchen.step ? Color.cookInk : .cookProgress).frame(height: 10)
                            }
                        }.accessibilityHidden(true)
                    }
                    Text(kitchen.currentStep.displayedCopy)
                        .font(.cookArial(size: 37, relativeTo: .largeTitle, bold: true))
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Spacer(minLength: 15)
                    if kitchen.recipe.id == "tomato" && kitchen.step == 2 {
                        CookButton(kitchen.cookTimer == nil ? "Start 5-minute timer" : "View timer", icon: "timer") {
                            if kitchen.cookTimer == nil { kitchen.startTimer() } else { kitchen.go(.timer) }
                        }
                    }
                    CookButton(kitchen.lastStep ? "Finish recipe" : "Next step", filled: true) { kitchen.next() }
                    if kitchen.step > 0 {
                        CookButton("Previous step") { kitchen.previous() }
                    } else {
                        Color.clear.frame(height: 58).accessibilityHidden(true)
                    }
                }
            }
        }
    }

    private var recipeDone: some View {
        CookRecipeCelebration(recipe: kitchen.recipe) { kitchen.go(.home) }
    }

    private var groceries: some View {
        CookGroceriesPanels(
            toBuy: Grocery.all.filter { kitchen.shopping.contains($0.id) },
            atHome: Grocery.all.filter { !kitchen.shopping.contains($0.id) },
            select: { kitchen.select($0) },
            buy: { kitchen.go(.shopping) }
        )
    }

    private var groceryItem: some View {
        CookReferencePair(leftFraction: 0.49) {
            CookReferencePhoto(name: kitchen.grocery.art, label: kitchen.grocery.name)
        } right: {
            CookReferencePanel {
                let item = kitchen.grocery
                let low = kitchen.shopping.contains(item.id)
                Spacer(minLength: 2)
                Text(low ? "You need to buy this" : "You have this").font(.cookArial(.largeTitle, bold: true))
                Text(low ? "\(item.name) is on your shopping list." : "\(item.name) is in your groceries.").font(.cookArial(.title))
                Spacer(minLength: 16)
                CookButton(low ? "Buy groceries" : "Add to shopping list", filled: true) {
                    if low { kitchen.go(.shopping) } else { kitchen.toggleGrocery() }
                }
                if low { Button("Mark as bought") { kitchen.toggleGrocery() }.font(.cookArial(.title3)).tint(.cookInk) }
            }
        }
    }

    private var shopping: some View {
        CookReferencePair(leftFraction: 0.49) {
            CookReferencePanel {
                Text("What you need").font(.cookArial(.largeTitle, bold: true))
                let items = Grocery.all.filter { kitchen.shopping.contains($0.id) }
                if items.isEmpty { Text("Your shopping list is empty.").font(.cookArial(.title2)) }
                ForEach(items) { item in CookReferenceRow(title: item.name, image: item.art) { kitchen.select(item) } }
            }
        } right: {
            CookReferencePanel(light: true) {
                HStack(spacing: 7) {
                    Text("Uber")
                    Text("Eats").foregroundStyle(Color(red: 0.1, green: 0.34, blue: 0.23))
                }.font(.cookArial(.largeTitle, bold: true)).accessibilityElement(children: .combine)
                HStack(alignment: .top, spacing: 16) {
                    VStack(spacing: 8) { CookArt(name: "co-op", height: 125); Text("Co-op").font(.cookArial(.title2)) }
                    VStack(spacing: 8) { CookArt(name: "waitrose", height: 125); Text("Waitrose").font(.cookArial(.title2)) }
                }
                Text("Choose a shop on Uber Eats.").font(.cookArial(.title2)).multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                Spacer(minLength: 6)
                CookButton("Open Uber Eats", icon: "arrow.up.right.square", filled: true) {
                    voice.cancel()
                    presentation.showsUberEats = true
                }
            }
        }
    }

    private var appliances: some View {
        CookApplianceGrid {
            ForEach(Appliance.all) { appliance in
                if appliance.id == "oven" {
                    TimelineView(.periodic(from: .now, by: 1)) { time in
                        let isOn = Kitchen.remaining(kitchen.ovenTimer, at: time.date) > 0
                        CookApplianceTile(appliance: appliance, status: isOn ? "Oven is on" : "Oven is off") {
                            kitchen.go(.oven)
                        }
                    }
                } else {
                    CookApplianceTile(appliance: appliance, status: "Not connected")
                }
            }
        }
    }

    private var oven: some View {
        TimelineView(.periodic(from: .now, by: 1)) { time in
            let remaining = Kitchen.remaining(kitchen.ovenTimer, at: time.date)
            CookReferencePair(leftFraction: 0.48) {
                CookReferencePanel(centered: true) {
                    HStack(spacing: 14) {
                        if remaining > 0 { Circle().fill(.orange).frame(width: 17, height: 17).accessibilityHidden(true) }
                        Text(remaining > 0 ? "Oven is on" : "Oven is off").font(.cookArial(.largeTitle, bold: true))
                    }
                    CookArt(name: "oven", height: 340, fit: true, label: "Oven illustration")
                        .frame(maxHeight: .infinity)
                }
            } right: {
                CookReferencePanel(light: true, centered: true) {
                    if remaining > 0 {
                        Text("Time left").font(.cookArial(.largeTitle, bold: true))
                        Spacer(minLength: 2)
                        Text(Kitchen.time(remaining)).font(.cookArial(size: titleSize, bold: true)).monospacedDigit()
                        ViewThatFits(in: .horizontal) {
                            HStack { ovenDecrease; ovenIncrease }
                            VStack { ovenDecrease; ovenIncrease }
                        }
                        Spacer(minLength: 10)
                        CookButton("Turn oven off", filled: true) {
                            presentation.ovenWasTurnedOff = true
                            kitchen.ovenTimer = nil
                        }
                    } else {
                        Image(systemName: "power").font(.system(size: 54, weight: .medium)).accessibilityHidden(true)
                        Text(presentation.ovenWasTurnedOff || kitchen.ovenTimer != nil ? "Oven turned off" : "Oven is off").font(.cookArial(.largeTitle, bold: true))
                        if presentation.ovenWasTurnedOff || kitchen.ovenTimer != nil { Text("The oven may still be hot.").font(.cookArial(.title2)) }
                        Spacer(minLength: 9)
                        CookButton("Back to appliances", filled: true) { kitchen.back(to: .appliances) }
                        Button("Start demo oven") {
                            presentation.ovenWasTurnedOff = false
                            kitchen.ovenTimer = Date().addingTimeInterval(750)
                        }.font(.cookArial(.title3)).tint(.cookInk)
                    }
                }
            }
        }
    }

    private var ovenDecrease: some View {
        CookButton("Remove 1 min") { kitchen.ovenTimer = kitchen.ovenTimer?.addingTimeInterval(-60) }
    }

    private var ovenIncrease: some View {
        CookButton("Add 1 min") { kitchen.ovenTimer = kitchen.ovenTimer?.addingTimeInterval(60) }
    }

    private var routine: some View {
        let task = kitchen.routine
        return CookRoutineScreen(
            task: task, finished: kitchen.finished, step: kitchen.routineStep,
            select: { kitchen.select($0) },
            advance: { kitchen.routineNext() },
            goHome: { kitchen.go(.home) },
            reset: { kitchen.routineReset() }
        )
    }

    private var help: some View {
        CookReferencePair(leftFraction: 0.41) {
            CookReferencePanel(light: true, inset: 0) {
                Text("Choose someone").font(.cookArial(.largeTitle, bold: true))
                ForEach(["Dave", "Jason", "Sibill"], id: \.self) { contact in
                    CookReferenceRow(title: contact, image: contact.lowercased(), selected: contact == kitchen.contact, portrait: true) {
                        kitchen.contact = contact
                    }
                }
            }
        } right: {
            CookReferencePanel(centered: true) {
                portrait(kitchen.contact, size: 104)
                Text(kitchen.contact).font(.cookArial(.largeTitle, bold: true))
                Spacer(minLength: 12)
                CookButton("Call \(kitchen.contact) for help", filled: true) { kitchen.call() }
                CookButton("Invite \(kitchen.contact) to cook") { kitchen.invite() }
            }
        }
    }

    private func portrait(_ contact: String, size: CGFloat) -> some View {
        CookArt(name: contact.lowercased(), height: size, fillProposedHeight: true)
            .frame(width: size).clipShape(Circle())
    }

    private var callStatus: some View {
        CookStatusPanel {
            portrait(kitchen.contact, size: kitchen.page == .calling ? 174 : 120)
                .padding(.bottom, kitchen.page == .calling ? 0 : 20)
            switch kitchen.page {
            case .calling:
                Text("Calling \(kitchen.contact)…").font(.cookArial(.largeTitle, bold: true))
                Text("Waiting for \(kitchen.contact) to answer.").font(.cookArial(.title))
                CookButton("Cancel call", icon: "phone.down.fill", filled: true) { kitchen.endCall() }
            case .connected:
                Text("You’re talking to \(kitchen.contact)").font(.cookArial(.largeTitle, bold: true))
                Text("The demo phone call is on.").font(.cookArial(.title))
                CookButton("End call", icon: "phone.down.fill", filled: true) { kitchen.endCall() }
            case .unanswered:
                Text("\(kitchen.contact) did not answer").font(.cookArial(.largeTitle, bold: true))
                Text("You can call again or choose someone else.").font(.cookArial(.title))
                VStack(spacing: 11) {
                    CookButton("Call \(kitchen.contact) again", filled: true) { kitchen.call() }
                    CookButton("Choose someone else") { kitchen.back(to: .help) }
                }
            default:
                Text("Invite sent to \(kitchen.contact)").font(.cookArial(.largeTitle, bold: true))
                Text("Keep cooking while \(kitchen.contact) decides whether to join.").font(.cookArial(.title))
                VStack(spacing: 11) {
                    CookButton("Keep cooking", filled: true) { kitchen.back(to: kitchen.helpReturn) }
                    CookButton("Cancel invite") { kitchen.stopInvite() }
                }
            }
        }
    }

    private var timer: some View {
        TimelineView(.periodic(from: .now, by: 1)) { time in
            let remaining = Kitchen.remaining(kitchen.cookTimer, at: time.date)
            CookStatusPanel {
                CookArt(name: remaining == 0 ? "cooking-timer-finished" : "cooking-timer-running",
                        height: 136, fit: true)
                    .frame(maxWidth: 166)
                Text(remaining == 0 ? "Time is up" : Kitchen.time(remaining))
                    .font(.cookArial(size: titleSize, bold: true)).monospacedDigit()
                if remaining > 0 {
                    Text("The timer is running.").font(.cookArial(size: 31, relativeTo: .title))
                }
                VStack(spacing: 10) {
                    if remaining == 0 {
                        CookButton("Next recipe step", filled: true) { kitchen.cookTimer = nil; kitchen.back(to: .cook); kitchen.next() }
                    } else {
                        CookButton("Back to recipe", filled: true) { kitchen.back(to: .cook) }
                        CookButton("Stop timer") { kitchen.cookTimer = nil; kitchen.back(to: .cook) }
                    }
                }
            }
        }
    }

    private func readStep() {
        voice.readStepAloud(kitchen.currentStep.displayedCopy)
    }

    private func handle(_ action: VoiceCommand) {
        if presentation.showsUberEats {
            presentation.showsUberEats = false
            if action == .back { return }
        }
        let previousStep = narrationStep
        guard kitchen.use(action) else {
            presentation.invalidCommand = "That command isn’t available on this screen."
            return
        }
        presentation.invalidCommand = ""
        presentation.settingsOpen = false
        if kitchen.page == .routine && [.readStep, .nextStep, .previousStep].contains(action) {
            if kitchen.finished.contains(kitchen.routine.id) {
                voice.say("\(kitchen.routine.name) is marked done.")
            } else {
                voice.say(kitchen.routine.instructions[kitchen.routineStep].instruction)
            }
        } else if action == .readStep { readStep() }
        else if narrationStep == nil || narrationStep == previousStep {
            voice.say("Showing " + pageTitle + ".")
        }
    }

    private var voiceSettings: some View {
        CookPanel(light: true) {
            HStack { Text("Voice settings").font(.cookArial(.title, bold: true)); Spacer(); CookButton("Close", navigation: true) { presentation.settingsOpen = false } }
            VStack(alignment: .leading, spacing: 8) {
                Picker("Provider", selection: $voice.provider) {
                    ForEach(VoiceProvider.allCases) { provider in Text(provider.rawValue).tag(provider) }
                }
                Text("Common commands work offline with microphone access. Apple Speech can understand additional phrases. ElevenLabs needs an internet connection.")
            }
            VStack(alignment: .leading, spacing: 10) {
                Text("ElevenLabs API key").font(.cookArial(.title3, bold: true))
                Text(voice.hasKey ? "A key is saved on this iPad." : "No key is saved.")
                SecureField("ElevenLabs API key", text: $presentation.draftKey).textInputAutocapitalization(.never).autocorrectionDisabled(true)
                Button("Save key") {
                    let key = presentation.draftKey.trimmingCharacters(in: .whitespacesAndNewlines)
                    if VoiceKey.save(key) {
                        voice.provider = .eleven
                        presentation.keyStatus = "Key saved on this iPad."
                        presentation.draftKey = ""
                    } else { presentation.keyStatus = "The key couldn’t be saved. Try again." }
                }.disabled(presentation.draftKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                if voice.hasKey {
                    Button("Remove saved key", role: .destructive) {
                        VoiceKey.remove()
                        voice.provider = .apple
                        presentation.keyStatus = "Key removed."
                    }
                }
                if !presentation.keyStatus.isEmpty { Text(presentation.keyStatus) }
            }
            TextField("Type a command", text: $presentation.command)
                .font(.cookArial(.title2)).textFieldStyle(.roundedBorder)
                .submitLabel(.go).onSubmit { voice.accept(presentation.command, onCommand: handle) }
            CookButton("Use typed command") { voice.accept(presentation.command, onCommand: handle) }
                .disabled(presentation.command.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
    }
}


private struct CookUberEatsPage: UIViewControllerRepresentable {
    let url: URL
    let close: () -> Void

    func makeCoordinator() -> Coordinator { Coordinator(close: close) }

    func makeUIViewController(context: Context) -> SFSafariViewController {
        let controller = SFSafariViewController(url: url)
        controller.dismissButtonStyle = .close
        controller.delegate = context.coordinator
        return controller
    }

    func updateUIViewController(_ controller: SFSafariViewController, context: Context) {}

    final class Coordinator: NSObject, SFSafariViewControllerDelegate {
        let close: () -> Void

        init(close: @escaping () -> Void) { self.close = close }

        func safariViewControllerDidFinish(_ controller: SFSafariViewController) { close() }
    }
}
