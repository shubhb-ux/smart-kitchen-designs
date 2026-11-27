import Foundation
import SwiftUI

struct CookingStep {
    let title: String
    let instruction: String
    let art: String
    var demonstration: String? = nil
    var displayInstruction: String? = nil

    var displayedCopy: String { displayInstruction ?? instruction }
}

struct Recipe: Identifiable {
    let id: String
    let name: String
    let art: String
    let ingredients: [String]
    let steps: [CookingStep]

    static let all = [
        Recipe(id: "tomato", name: "Tomato pasta", art: "recipe-finish-tomato",
               ingredients: ["Tomato pasta sauce", "Cooked penne"], steps: [
            .init(title: "Put sauce in a pan", instruction: "Pour the sauce into the pan.", art: "recipe-art-step1", displayInstruction: "Put sauce in a pan."),
            .init(title: "Stir the sauce", instruction: "Use a wooden spoon.", art: "recipe-art-step2", demonstration: "recipe-demo-stir-the-sauce", displayInstruction: "Stir the sauce. Use a wooden spoon."),
            .init(title: "Let the sauce simmer", instruction: "Set the hob to low heat.", art: "recipe-art-step3", displayInstruction: "Let the sauce simmer. Set the hob to low heat."),
            .init(title: "Add the cooked pasta", instruction: "Tip the pasta into the sauce.", art: "recipe-art-step4", displayInstruction: "Add the cooked pasta."),
            .init(title: "Turn off the hob", instruction: "Turn your hob control to Off.", art: "recipe-art-step5", displayInstruction: "Turn off the hob.")
        ]),
        Recipe(id: "pesto", name: "Pesto pasta", art: "recipe-finish-pesto", ingredients: ["Cooked penne", "Basil pesto"], steps: [
            .init(title: "Put the pasta in a bowl", instruction: "Tip the cooked penne into a serving bowl.", art: "recipe-art-pesto-step1"),
            .init(title: "Add the pesto", instruction: "Spoon the basil pesto onto the pasta.", art: "recipe-art-pesto-step2", demonstration: "recipe-demo-add-the-pesto"),
            .init(title: "Mix the pasta and pesto", instruction: "Stir until the pasta is coated in pesto.", art: "recipe-art-pesto-step3", displayInstruction: "Mix the pasta and pesto. Stir until the pasta is coated in pesto.")
        ]),
        Recipe(id: "salad", name: "Protein salad", art: "recipe-finish-salad",
               ingredients: ["Salad leaves", "Cherry tomatoes & chickpeas", "Cooked chicken"], steps: [
            .init(title: "Start with salad leaves", instruction: "Put the salad leaves into a bowl.", art: "recipe-art-salad-step1", displayInstruction: "Start with salad leaves. Put the salad leaves into a bowl."),
            .init(title: "Add tomatoes and chickpeas", instruction: "Tip the tomatoes and chickpeas onto the leaves.", art: "recipe-art-salad-step2", demonstration: "recipe-demo-add-tomatoes-and-chickpeas", displayInstruction: "Add tomatoes and chickpeas."),
            .init(title: "Add the chicken", instruction: "Place the cooked chicken slices on top.", art: "recipe-art-salad-step3")
        ])
    ]
}

struct Grocery: Identifiable {
    let id: String
    let name: String
    let art: String
    static let all = [
        Grocery(id: "cornflour", name: "Cornflour", art: "cornflour"),
        Grocery(id: "penne", name: "Penne", art: "dry-penne"),
        Grocery(id: "flour", name: "Flour", art: "flour"),
        Grocery(id: "olives", name: "Black olives", art: "olives"),
        Grocery(id: "spaghetti", name: "Spaghetti", art: "spaghetti"),
        Grocery(id: "macaroni", name: "Macaroni", art: "macaroni"),
        Grocery(id: "cheese", name: "Cheese", art: "cheese"),
        Grocery(id: "tomatoes", name: "Tomatoes", art: "tomatoes"),
        Grocery(id: "green-chillies", name: "Green chillies", art: "green-chillies")
    ]
}

struct Appliance: Identifiable {
    let id: String
    let name: String

    static let all = [
        Appliance(id: "microwave", name: "Microwave"),
        Appliance(id: "kettle", name: "Kettle"),
        Appliance(id: "hob", name: "Hob"),
        Appliance(id: "extractor", name: "Extractor fan"),
        Appliance(id: "oven", name: "Oven"),
        Appliance(id: "toaster", name: "Toaster"),
        Appliance(id: "blender", name: "Blender"),
        Appliance(id: "moka-pot", name: "Coffee maker")
    ]
}

struct Routine: Identifiable {
    let id: String
    let name: String
    let symbol: String
    let instructions: [(instruction: String, artwork: String)]
    static let all = [
        Routine(id: "laundry", name: "Laundry", symbol: "basket", instructions: [
            ("Put clothes in the washing machine.", "routine-load-laundry"),
            ("Close the washing machine door.", "routine-close-door"),
            ("Press Start.", "routine-start-washer")
        ]),
        Routine(id: "plants", name: "Water plants", symbol: "drop", instructions: [("Water your plants.", "routine-water-plants")]),
        Routine(id: "vacuum", name: "Vacuum", symbol: "sparkles", instructions: [("Vacuum the floor.", "routine-vacuum")]),
        Routine(id: "read", name: "Read", symbol: "book", instructions: [("Read your book.", "routine-read")])
    ]
}

@MainActor
final class Kitchen: ObservableObject {
    enum Page: String {
        case home, recipes, ingredients, cook, done, groceries, grocery, shopping, appliances, oven, routine, help
        case timer, calling, connected, unanswered, invited, video
    }

    @Published var page: Page = .home
    @Published var recipe = Recipe.all[0]
    @Published var step = 0
    @Published var grocery = Grocery.all[0]
    @Published var shopping: Set<String>
    @Published var finished: Set<String>
    @Published var routine = Routine.all[0]
    @Published var routineStep = 0
    @Published var contact = "Dave"
    @Published var cookTimer: Date? { didSet { store.set(cookTimer, forKey: "cookTimer") } }
    @Published var ovenTimer: Date? { didSet { store.set(ovenTimer, forKey: "ovenTimer") } }
    @Published var inviteReady = false
    private var history = [Page]()
    private var activity: Task<Void, Never>?
    private var attempts = 0
    private var origin: Page = .cook
    private let store: UserDefaults

    init(defaults: UserDefaults = .standard) {
        store = defaults
        shopping = Set(defaults.stringArray(forKey: "shopping") ?? ["cornflour", "penne"])
        finished = Set(defaults.stringArray(forKey: "finished") ?? ["plants"])
        cookTimer = defaults.object(forKey: "cookTimer") as? Date
        ovenTimer = defaults.object(forKey: "ovenTimer") as? Date
    }

    var currentStep: CookingStep { recipe.steps[step] }
    var lastStep: Bool { step == recipe.steps.count - 1 }

    func go(_ target: Page, replace: Bool = false) {
        guard target != page else { return }
        if target == .help && ![.calling, .connected, .unanswered, .invited, .video].contains(page) { origin = page }
        if !replace { history.append(page) }
        page = target
    }

    func back(to target: Page? = nil) {
        if page == .calling { activity?.cancel() }
        if let target {
            if let index = history.lastIndex(of: target) { history.removeSubrange(index...) }
            else if !history.isEmpty { history.removeLast() }
            page = target
        } else { page = history.popLast() ?? .home }
    }

    func begin(_ selected: Recipe) {
        recipe = selected
        step = 0
        cookTimer = nil
        go(.cook)
    }

    func next() {
        if lastStep { go(.done) }
        else { step += 1 }
    }

    func previous() { if step > 0 { step -= 1 } }

    func select(_ item: Grocery) {
        grocery = item
        go(.grocery)
    }

    func toggleGrocery() {
        if shopping.contains(grocery.id) { shopping.remove(grocery.id) }
        else { shopping.insert(grocery.id) }
        store.set(Array(shopping), forKey: "shopping")
    }

    func select(_ task: Routine) {
        guard routine.id != task.id else { return }
        routine = task
        routineStep = 0
    }

    func routineNext() {
        guard !finished.contains(routine.id) else { return }
        if routineStep + 1 < routine.instructions.count { routineStep += 1 }
        else {
            finished.insert(routine.id)
            store.set(Array(finished), forKey: "finished")
        }
    }

    func routineReset() {
        finished.remove(routine.id)
        routineStep = 0
        store.set(Array(finished), forKey: "finished")
    }

    func startTimer() {
        cookTimer = Date().addingTimeInterval(300)
        go(.timer)
    }

    func call() {
        activity?.cancel()
        attempts += 1
        let answer = !attempts.isMultiple(of: 2)
        go(.calling)
        activity = Task {
            try? await Task.sleep(for: .seconds(3))
            guard !Task.isCancelled, page == .calling else { return }
            go(answer ? .connected : .unanswered, replace: true)
        }
    }

    func invite() {
        activity?.cancel()
        inviteReady = false
        go(.invited)
        activity = Task {
            try? await Task.sleep(for: .seconds(6))
            guard !Task.isCancelled else { return }
            if page == .invited { go(.video, replace: true) }
            else { inviteReady = true }
        }
    }

    func stopInvite() {
        activity?.cancel()
        inviteReady = false
        back(to: .help)
    }

    var helpReturn: Page { origin }
    func endCall() {
        activity?.cancel()
        inviteReady = false
        back(to: origin)
    }

    func use(_ command: VoiceCommand) -> Bool {
        switch command {
        case .home: go(.home)
        case .recipes: go(.recipes)
        case .groceries: go(.groceries)
        case .shopping: go(.shopping)
        case .appliances: go(.appliances)
        case .oven: go(.oven)
        case .routine: go(.routine)
        case .help: go(.help)
        case .back: back()
        case .nextStep:
            if page == .routine {
                routineNext()
                return true
            }
            guard [.cook, .video, .timer].contains(page) else { return false }
            if page == .timer { go(.cook, replace: true) }
            next()
        case .previousStep:
            if page == .routine {
                if !finished.contains(routine.id) { routineStep = max(0, routineStep - 1) }
                return true
            }
            guard [.cook, .video].contains(page) else { return false }
            previous()
        case .readStep: return [.cook, .video, .routine].contains(page)
        case .timer:
            guard [.cook, .video, .timer].contains(page) else { return false }
            if let cookTimer, cookTimer > Date() { go(.timer) }
            else { startTimer() }
        }
        return true
    }

    static func remaining(_ deadline: Date?, at now: Date) -> Int {
        guard let deadline else { return 0 }
        return max(0, Int(ceil(deadline.timeIntervalSince(now))))
    }

    static func time(_ seconds: Int) -> String {
        String(format: "%d min %02d sec", seconds / 60, seconds % 60)
    }
}
