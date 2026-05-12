import Foundation

enum MenuData {
    static let allItems: [MenuItem] = {
        var result: [MenuItem] = []
        result.append(contentsOf: beefBurgers)
        result.append(contentsOf: americanStyle)
        result.append(contentsOf: specialBeef)
        result.append(contentsOf: smashBurgers)
        result.append(contentsOf: kidsMeal)
        result.append(contentsOf: chickenBurgers)
        result.append(contentsOf: twuster)
        result.append(contentsOf: chickenTenders)
        result.append(contentsOf: chickenWings)
        result.append(contentsOf: macAndFries)
        result.append(contentsOf: dietAndSalad)
        result.append(contentsOf: frenchFries)
        result.append(contentsOf: sauces)
        return result
    }()

    static func items(in category: MenuCategory) -> [MenuItem] {
        allItems.filter { $0.category == category }
    }

    static var availableCategories: [MenuCategory] {
        MenuCategory.allCases.filter { !items(in: $0).isEmpty }
    }

    static var featured: [MenuItem] {
        allItems.filter { $0.badge != nil }
    }

    private static func sandwichAndMeal(_ sandwich: Int, _ meal: Int) -> [MenuItem.Variant] {
        [.init(size: .sandwichOnly, priceIQD: sandwich), .init(size: .meal, priceIQD: meal)]
    }

    private static func mediumLarge(_ medium: Int, _ large: Int) -> [MenuItem.Variant] {
        [.init(size: .medium, priceIQD: medium), .init(size: .large, priceIQD: large)]
    }

    private static func sixTwelve(_ six: Int, _ twelve: Int) -> [MenuItem.Variant] {
        [.init(size: .sixPieces, priceIQD: six), .init(size: .twelvePieces, priceIQD: twelve)]
    }

    static let beefBurgers: [MenuItem] = [
        .init(id: "classic-burger",
              nameAr: "كلاسيك برجر",
              nameEn: "Classic Burger",
              descriptionAr: "شريحة لحم • طماطم • بصل مكرمل • خس • صوص • مخلل",
              category: .beefBurger,
              variants: sandwichAndMeal(5500, 8000),
              badge: nil,
              imageName: "CLASSIC.BURGER"),
        .init(id: "grill-burger",
              nameAr: "كريل برجر",
              nameEn: "Grill Burger",
              descriptionAr: "شريحة لحم • جبنة شيدر • صوص كوكتيل • خس • مخلل",
              category: .beefBurger,
              variants: sandwichAndMeal(6000, 8500),
              badge: nil,
              imageName: "GRILL.BURGER"),
        .init(id: "double-cheese-burger",
              nameAr: "دبل تشيز برجر",
              nameEn: "Double Cheese Burger",
              descriptionAr: "شريحة لحم • ٢ جبنة شيدر • بصل مكرمل • صوص • خس • مخلل",
              category: .beefBurger,
              variants: sandwichAndMeal(6500, 9000),
              badge: nil,
              imageName: "DOUBLE.CHEESE BURGER"),
        .init(id: "kasap-burger",
              nameAr: "قصاب برجر",
              nameEn: "Kasap Burger",
              descriptionAr: "شريحة لحم • لحم مدخن • جبنة شيدر • قصاب صوص • بصل مكرمل • خس",
              category: .beefBurger,
              variants: sandwichAndMeal(7500, 10000),
              badge: .favorite,
              imageName: "KASAP.BURGER"),
        .init(id: "mexicano-burger",
              nameAr: "مكسيكانو برجر",
              nameEn: "Mexicano Burger",
              descriptionAr: "شريحة لحم • جبنة شيدر • فلفل أحمر مشوي • فلفل هالبينو • صوص لويزيانا • خس • مخلل",
              category: .beefBurger,
              variants: sandwichAndMeal(7000, 9500),
              badge: .hot,
              imageName: "MEXICANO.BURGER"),
        .init(id: "yiyelim-burger",
              nameAr: "ييلم برجر",
              nameEn: "Yiyelim Burger",
              descriptionAr: "شريحة لحم • فطر • جبنة شيدر • ييلم صوص • بصل مكرمل • خس • مخلل",
              category: .beefBurger,
              variants: sandwichAndMeal(7500, 10000),
              badge: nil,
              imageName: "YIYELIM.BURGER")
    ]

    static let americanStyle: [MenuItem] = [
        .init(id: "bbq-burger",
              nameAr: "بي بي كيو برجر",
              nameEn: "BBQ Burger",
              descriptionAr: "شريحة لحم • حلقات بصل مقرمش • جبنة شيدر • صوص باربكيو • مخلل",
              category: .americanStyle,
              variants: sandwichAndMeal(7000, 9500),
              badge: nil,
              imageName: "BBQ BURGER"),
        .init(id: "smoky-burger",
              nameAr: "سموكي برجر",
              nameEn: "Smoky Burger",
              descriptionAr: "شريحة لحم • شرائح لحم سموكي • حلقات بصل مقرمش • جبنة شيدر • صوص سموكي • مخلل",
              category: .americanStyle,
              variants: sandwichAndMeal(7000, 9500),
              badge: nil,
              imageName: "SMOKY BURGER"),
        .init(id: "texas-briscet-burger",
              nameAr: "تكساس بريسكيت برجر",
              nameEn: "Texas Briscet Burger",
              descriptionAr: "شريحة لحم • شرائح لحم بريسكيت • جبنة شيدر • صوص تكساس • بصل مكرمل • مخلل",
              category: .americanStyle,
              variants: sandwichAndMeal(7000, 9500),
              badge: nil,
              imageName: "TEXAS BRISCET BURGER")
    ]

    static let specialBeef: [MenuItem] = [
        .init(id: "steak-burger",
              nameAr: "ستيك برجر",
              nameEn: "Steak Burger",
              descriptionAr: "٢ شريحة لحم سبيشال • ٢ جبنة شيدر • سيكريت صوص • بصل مكرمل",
              category: .specialBeef,
              variants: sandwichAndMeal(9000, 11500),
              badge: nil,
              imageName: "STEAK BURGER"),
        .init(id: "dublex-burger",
              nameAr: "دوبليكس برجر",
              nameEn: "Dublex Burger",
              descriptionAr: "٢ شريحة لحم • ٢ لحم مدخن • ٢ جبنة شيدر • دوبليكس صوص • بصل مكرمل",
              category: .specialBeef,
              variants: sandwichAndMeal(8500, 11000),
              badge: nil,
              imageName: "DUBLEX BURGER"),
        .init(id: "triplex-burger",
              nameAr: "تريبليكس برجر",
              nameEn: "Triplex Burger",
              descriptionAr: "٣ شرائح لحم • ٣ جبنة شيدر • تريبليكس صوص • بصل مكرمل",
              category: .specialBeef,
              variants: sandwichAndMeal(9500, 12000),
              badge: nil,
              imageName: "TRIPLEX BURGER")
    ]

    static let smashBurgers: [MenuItem] = [
        .init(id: "smash-burger",
              nameAr: "سماش برجر",
              nameEn: "Smash Burger",
              descriptionAr: "شريحة لحم سماش • جبنة شيدر • بصل مكرمل • خس • مخلل • سماش صوص",
              category: .smashBurger,
              variants: sandwichAndMeal(5500, 8000),
              badge: nil,
              imageName: "SMASH BURGER"),
        .init(id: "dublex-smash",
              nameAr: "دوبليكس سماش",
              nameEn: "Dublex Smash",
              descriptionAr: "٢ شريحة لحم سماش • ٢ جبنة شيدر • بصل مكرمل • سماش صوص",
              category: .smashBurger,
              variants: sandwichAndMeal(7000, 9500),
              badge: nil,
              imageName: "DUBLEX SMASH"),
        .init(id: "triplex-smash",
              nameAr: "تريبليكس سماش",
              nameEn: "Triplex Smash",
              descriptionAr: "٣ شرائح لحم سماش • ٣ جبنة شيدر • بصل مكرمل • سماش صوص",
              category: .smashBurger,
              variants: sandwichAndMeal(8500, 11000),
              badge: nil,
              imageName: "TRIPLEX SMASH"),
        .init(id: "smash-mushroom",
              nameAr: "سماش ماشروم",
              nameEn: "Smash Mushroom",
              descriptionAr: "شريحة لحم سماش • ماشروم • صوص ماشروم • جبن سويسري • بصل مكرمل • مخلل",
              category: .smashBurger,
              variants: sandwichAndMeal(7000, 9500),
              badge: .new,
              imageName: "SMASH MUSHROOM"),
        .init(id: "dublex-smash-mushroom",
              nameAr: "دوبليكس سماش ماشروم",
              nameEn: "Dublex Smash Mushroom",
              descriptionAr: "٢ شريحة لحم سماش • ماشروم • صوص ماشروم • جبن سويسري • جبن شيدر • بصل مكرمل",
              category: .smashBurger,
              variants: sandwichAndMeal(9000, 11500),
              badge: .new,
              imageName: "DUBLEX SMASH MUSHROOM"),
        .init(id: "dublex-smash-jalapeno",
              nameAr: "دوبليكس سماش هالبينو",
              nameEn: "Dublex Smash Jalapeno",
              descriptionAr: "٢ شريحة لحم سماش • هالبينو • صوص بافلو • جبن شيدر • بصل مكرمل",
              category: .smashBurger,
              variants: sandwichAndMeal(8500, 11000),
              badge: .hot,
              imageName: "DUBLEX SMASH JALAPENO")
    ]

    static let kidsMeal: [MenuItem] = [
        .init(id: "kids-meal",
              nameAr: "وجبة الأطفال",
              nameEn: "Kids Meal",
              descriptionAr: "ستربس دجاج ٢ • عصير • خبز • بطاطا",
              category: .kidsMeal,
              variants: [.init(size: .single, priceIQD: 6000)],
              badge: nil,
              imageName: "KIDS I MEAL")
    ]

    static let chickenBurgers: [MenuItem] = [
        .init(id: "smoky-chicken-burger",
              nameAr: "سموكي تشيكن برجر",
              nameEn: "Smoky Chicken Burger",
              descriptionAr: "دجاج مقرمش • حبش مدخن • جبن شيدر • خس • صوص مدخن • مخلل",
              category: .chickenBurger,
              variants: sandwichAndMeal(7000, 9500),
              badge: nil,
              imageName: "SMOKY CHICKEN BURGER"),
        .init(id: "rab-chicken",
              nameAr: "راب تشيكن",
              nameEn: "Rab Chicken",
              descriptionAr: "دجاج مقرمش • مايونيز • جبن شيدر • خس • مخلل",
              category: .chickenBurger,
              variants: sandwichAndMeal(6000, 8500),
              badge: nil,
              imageName: "RAB CHICKEN"),
        .init(id: "strips-burger",
              nameAr: "ستربس برجر",
              nameEn: "Strips Burger",
              descriptionAr: "دجاج مقرمش • مايونيز • خس • مخلل",
              category: .chickenBurger,
              variants: sandwichAndMeal(6000, 8500),
              badge: nil,
              imageName: "STRIPS BURGER"),
        .init(id: "sweet-mayo-burger",
              nameAr: "سويت مايو برجر",
              nameEn: "Sweet Mayo Burger",
              descriptionAr: "دجاج مقرمش • مايونيز بالفلفل الأحمر • خس • مخلل",
              category: .chickenBurger,
              variants: sandwichAndMeal(6500, 9000),
              badge: nil,
              imageName: "SWEET MAYO BURGER"),
        .init(id: "coleslaw-burger",
              nameAr: "كولسلو برجر",
              nameEn: "Coleslaw Burger",
              descriptionAr: "دجاج مقرمش • كولسلو • جبن شيدر • مخلل",
              category: .chickenBurger,
              variants: sandwichAndMeal(6500, 9000),
              badge: nil,
              imageName: "COLESLAW BURGER"),
        .init(id: "buffalo-chicken-burger",
              nameAr: "بافلو برجر",
              nameEn: "Buffalo Burger",
              descriptionAr: "دجاج مقرمش • صوص بافلو • هالبينو • خس • مخلل",
              category: .chickenBurger,
              variants: sandwichAndMeal(6500, 9000),
              badge: .hot,
              imageName: "BUFFALO BURGER")
    ]

    static let twuster: [MenuItem] = [
        .init(id: "sweet-chili-twuster",
              nameAr: "سويت تشيلي تويستر",
              nameEn: "Sweet Chili Twuster",
              descriptionAr: "دجاج مقرمش • صوص سويت تشيلي • جبن شيدر • خس • مخلل",
              category: .twuster,
              variants: sandwichAndMeal(6000, 8500),
              badge: nil,
              imageName: "SWEET CHILI"),
        .init(id: "classic-twuster",
              nameAr: "كلاسيك تويستر",
              nameEn: "Classic Twuster",
              descriptionAr: "دجاج مقرمش • مايونيز • جبن شيدر • خس • مخلل",
              category: .twuster,
              variants: sandwichAndMeal(5000, 7500),
              badge: nil,
              imageName: "CLASSIC")
    ]

    static let chickenTenders: [MenuItem] = [
        .init(id: "honey-mustard-tenders",
              nameAr: "هني ماسترد تندرز",
              nameEn: "Honey Mustard Tenders",
              descriptionAr: "قطع دجاج مقرمش • صوص هني ماسترد",
              category: .chickenTender,
              variants: mediumLarge(6500, 9500),
              badge: nil,
              imageName: "HONEY MUSTARD TENDERS"),
        .init(id: "bbq-tenders",
              nameAr: "بي بي كيو تندرز",
              nameEn: "BBQ Tenders",
              descriptionAr: "قطع دجاج مقرمش • صوص باربكيو",
              category: .chickenTender,
              variants: mediumLarge(6500, 9500),
              badge: nil,
              imageName: "BBQ TENDERS"),
        .init(id: "parmesan-tenders",
              nameAr: "بارميزان تندرز",
              nameEn: "Parmesan Tenders",
              descriptionAr: "قطع دجاج مقرمش • صوص بارميزان",
              category: .chickenTender,
              variants: mediumLarge(6500, 9500),
              badge: nil,
              imageName: "PARMESAN TENDERS"),
        .init(id: "buffalo-tenders",
              nameAr: "بافلو تندرز",
              nameEn: "Buffalo Tenders",
              descriptionAr: "قطع دجاج مقرمش • صوص بافلو",
              category: .chickenTender,
              variants: mediumLarge(6500, 9500),
              badge: .hot,
              imageName: "BUFFALO TENDERS")
    ]

    static let chickenWings: [MenuItem] = [
        .init(id: "parmesan-wings",
              nameAr: "بارميزان وينقز",
              nameEn: "Parmesan Wings",
              descriptionAr: "أجنحة دجاج مقرمش • صوص بارميزان",
              category: .chickenWings,
              variants: sixTwelve(6000, 9500),
              badge: nil,
              imageName: "PARMESAN WINGS"),
        .init(id: "buffalo-wings",
              nameAr: "بافلو وينقز",
              nameEn: "Buffalo Wings",
              descriptionAr: "أجنحة دجاج مقرمش • صوص بافلو",
              category: .chickenWings,
              variants: sixTwelve(6000, 9500),
              badge: .hot,
              imageName: "BUFFALO WINGS"),
        .init(id: "honey-mustard-wings",
              nameAr: "هني ماسترد وينقز",
              nameEn: "Honey Mustard Wings",
              descriptionAr: "أجنحة دجاج مقرمش • صوص هني ماسترد",
              category: .chickenWings,
              variants: sixTwelve(6000, 9500),
              badge: nil,
              imageName: "HONEY MUSTARD WINGS"),
        .init(id: "bbq-wings",
              nameAr: "بي بي كيو وينقز",
              nameEn: "BBQ Wings",
              descriptionAr: "أجنحة دجاج مقرمش • صوص باربكيو",
              category: .chickenWings,
              variants: sixTwelve(6000, 9500),
              badge: nil,
              imageName: "BBQ WINGS")
    ]

    static let macAndFries: [MenuItem] = [
        .init(id: "mac-and-cheese",
              nameAr: "ماك آند تشيز",
              nameEn: "Mac and Cheese",
              descriptionAr: "دجاج مقرمش • معكرونة • مكس جبن • بطاطا • شيدر صوص",
              category: .macAndFries,
              variants: [.init(size: .single, priceIQD: 6000)],
              badge: nil,
              imageName: "MAC AND CHEESE"),
        .init(id: "american-fries-meat",
              nameAr: "أمريكان فرايز ميت",
              nameEn: "American Fries Meat",
              descriptionAr: "لحم مفروم متبل • بطاطا • معكرونة • صوص شيدر • باربكيو صوص",
              category: .macAndFries,
              variants: [.init(size: .single, priceIQD: 6000)],
              badge: nil,
              imageName: "AMERICAN FRIES MEAT"),
        .init(id: "chicken-bomb",
              nameAr: "تشيكن بومب",
              nameEn: "Chicken Bomb",
              descriptionAr: "دجاج مقرمش • بطاطا • صوص كوكتيل • سويت مايو صوص",
              category: .macAndFries,
              variants: [.init(size: .single, priceIQD: 6000)],
              badge: .new,
              imageName: "CHICKEN BOMB")
    ]

    static let dietAndSalad: [MenuItem] = [
        .init(id: "sesar-salad",
              nameAr: "سيزر سلطة",
              nameEn: "Sesar Salad",
              descriptionAr: "قطع دجاج مقرمش • خبز محمص • سيزر صوص • خس أمريكي",
              category: .dietAndSalad,
              variants: [.init(size: .single, priceIQD: 5000)],
              badge: nil,
              imageName: "SESAR SALAD"),
        .init(id: "diet-chicken-meal",
              nameAr: "وجبة دايت دجاج",
              nameEn: "Diet Chicken Meal",
              descriptionAr: "دجاج مشوي • ماش بطاطا • خس أمريكي • طماطم • مخلل • ملفوف أحمر",
              category: .dietAndSalad,
              variants: [.init(size: .single, priceIQD: 6500)],
              badge: nil,
              imageName: "DIET CHICKEN MEAL")
    ]

    static let frenchFries: [MenuItem] = [
        .init(id: "sauce-fries-family",
              nameAr: "صوص فرايز عائلي",
              nameEn: "Sauce Fries Family",
              descriptionAr: "بطاطا عائلي • شيدر صوص • باربكيو صوص",
              category: .frenchFries,
              variants: [.init(size: .withoutSauce, priceIQD: 3500), .init(size: .withSauce, priceIQD: 4500)],
              badge: nil,
              imageName: "SAUCE FRIES big"),
        .init(id: "sauce-fries",
              nameAr: "صوص فرايز",
              nameEn: "Sauce Fries",
              descriptionAr: "بطاطا • شيدر صوص • باربكيو صوص",
              category: .frenchFries,
              variants: [.init(size: .withoutSauce, priceIQD: 2000), .init(size: .withSauce, priceIQD: 2500)],
              badge: nil,
              imageName: "SAUCE FRIES"),
        .init(id: "onion-rings",
              nameAr: "أونيون رينقز",
              nameEn: "Onion Rings",
              descriptionAr: "حلقات بصل مقرمش",
              category: .frenchFries,
              variants: [.init(size: .single, priceIQD: 4000)],
              badge: nil,
              imageName: "ONION RINGS"),
        .init(id: "cheese-stick",
              nameAr: "تشيز ستيك",
              nameEn: "Cheese Stick",
              descriptionAr: "أصابع جبن مقرمشة",
              category: .frenchFries,
              variants: [.init(size: .single, priceIQD: 4000)],
              badge: nil,
              imageName: "CHEESE STICK")
    ]

    static let sauces: [MenuItem] = [
        .init(id: "buffalo-sauce", nameAr: "صوص بافلو", nameEn: "Buffalo Sauce",
              descriptionAr: "صوص بافلو حار",
              category: .sauces, variants: [.init(size: .single, priceIQD: 750)], badge: nil, imageName: "Buffalo sauce"),
        .init(id: "ranch-sauce", nameAr: "صوص رانش", nameEn: "Ranch Sauce",
              descriptionAr: "صوص رانش كريمي",
              category: .sauces, variants: [.init(size: .single, priceIQD: 750)], badge: nil, imageName: "Ranch dressing"),
        .init(id: "bbq-sauce", nameAr: "صوص باربكيو", nameEn: "BBQ Sauce",
              descriptionAr: "صوص باربكيو دخاني",
              category: .sauces, variants: [.init(size: .single, priceIQD: 750)], badge: nil, imageName: "Barbecue sauce"),
        .init(id: "honey-mustard-sauce", nameAr: "صوص هني ماسترد", nameEn: "Honey Mustard Sauce",
              descriptionAr: "صوص هني ماسترد",
              category: .sauces, variants: [.init(size: .single, priceIQD: 750)], badge: nil, imageName: "Honey mustard sauce"),
        .init(id: "jalapeno-strips", nameAr: "هالبينو شرائح", nameEn: "Jalapeno Strips",
              descriptionAr: "شرائح هالبينو حارة",
              category: .sauces, variants: [.init(size: .single, priceIQD: 750)], badge: nil, imageName: "Jalapeno slices")
    ]
}
