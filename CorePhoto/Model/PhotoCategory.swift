import Foundation

enum PhotoCategory: String, CaseIterable, Identifiable, Hashable {
    case pets
    case food
    case nature
    case other

    var id: String { rawValue }

    var title: String {
        switch self {
        case .pets: "Питомцы"
        case .food: "Еда"
        case .nature: "Природа"
        case .other: "Другое"
        }
    }

    var icon: String {
        switch self {
        case .pets: "pawprint.fill"
        case .food: "fork.knife"
        case .nature: "leaf.fill"
        case .other: "square.grid.2x2.fill"
        }
    }

    private static let petKeywords: Set<String> = [
        "dog", "puppy", "golden retriever", "labrador", "poodle", "beagle",
        "bulldog", "terrier", "shepherd", "husky", "corgi", "dalmatian",
        "chihuahua", "pug", "rottweiler", "boxer", "collie", "spaniel",
        "dachshund", "pomeranian", "malamute", "schnauzer", "doberman",
        "cat", "kitten", "tabby", "persian", "siamese", "egyptian cat",
        "tiger cat", "hamster", "guinea pig", "rabbit", "hare",
        "parrot", "macaw", "cockatoo", "parakeet", "goldfish",
        "canine", "feline", "pet", "domestic"
    ]

    private static let foodKeywords: Set<String> = [
        "pizza", "burger", "hamburger", "cheeseburger", "hotdog", "hot dog",
        "sandwich", "taco", "burrito", "sushi", "ramen", "noodle",
        "salad", "soup", "steak", "barbecue", "grill",
        "cake", "pie", "cookie", "donut", "doughnut", "ice cream",
        "chocolate", "candy", "pastry", "bread", "bagel", "pretzel",
        "coffee", "espresso", "latte", "tea", "juice", "smoothie",
        "fruit", "banana", "apple", "orange", "strawberry", "grape",
        "pineapple", "watermelon", "lemon", "mango", "peach",
        "broccoli", "carrot", "corn", "mushroom", "pepper", "tomato",
        "potato", "french fries", "frying pan", "wok", "plate",
        "meat loaf", "carbonara", "guacamole", "pomegranate",
        "food", "meal", "dish", "cuisine", "restaurant"
    ]

    private static let natureKeywords: Set<String> = [
        "mountain", "volcano", "cliff", "ridge", "valley", "canyon",
        "lake", "river", "ocean", "sea", "waterfall", "geyser", "pond",
        "beach", "coast", "shore", "seashore", "lakeside",
        "forest", "jungle", "rainforest", "wood", "grove",
        "flower", "daisy", "rose", "sunflower", "tulip", "orchid",
        "lily", "lotus", "poppy", "dandelion", "bouquet",
        "tree", "palm", "oak", "pine", "willow", "redwood",
        "sky", "cloud", "sunset", "sunrise", "rainbow",
        "meadow", "field", "garden", "park", "landscape",
        "coral reef", "reef", "alp", "promontory"
    ]

    static func from(label: String) async -> PhotoCategory {
        let lower = label.lowercased()
        if petKeywords.contains(where: { lower.contains($0) }) { return .pets }
        if foodKeywords.contains(where: { lower.contains($0) }) { return .food }
        if natureKeywords.contains(where: { lower.contains($0) }) { return .nature }
        return .other
    }
}
