import Foundation

/// Sceglie i nomi in base alla tradizione associata alla provenienza.
enum CharacterNameGenerator {
    private struct NamePool {
        let male: [String]
        let female: [String]
        let surnames: [String]
    }

    private enum Tradition {
        case english, french, spanish, portuguese, italian, dutch, german
        case nordic, slavic, greek, turkish, arabic, persian, kurdish
        case haitian, chinese, japanese, korean, southAsian, southeastAsian
        case thai, vietnamese, indonesian, yoruba, akan, eastAfrican
        case westAfrican, zulu, malagasy, hawaiian, maori, polynesian
        case melanesian, micronesian, indigenousAmerican
    }

    static func generate(
        gender: ProtagonistGender,
        origin: HistoricalOrigin?
    ) -> (firstName: String, lastName: String) {
        let pool = namePool(for: tradition(for: origin))
        let firstNames = gender == .male ? pool.male : pool.female

        return (
            firstNames.randomElement() ?? "Alex",
            pool.surnames.randomElement() ?? "Morgan"
        )
    }

    private static func tradition(for origin: HistoricalOrigin?) -> Tradition {
        guard let origin else { return .english }
        let id = origin.id

        switch id {
        case "haiti":
            return .haitian
        case "france", "monaco":
            return .french
        case "spain", "andorra", "mexico", "guatemala", "el_salvador", "honduras",
            "nicaragua", "costa_rica", "chiapas", "soconusco", "peru", "bolivia",
            "chile", "venezuela", "new_granada", "ecuador", "united_granada",
            "united_provinces_rio_de_la_plata":
            return .spanish
        case "portugal", "brazil":
            return .portuguese
        case "netherlands", "dutch_guiana", "java_dutch":
            return .dutch
        case "kingdom-sardinia", "two-sicilies", "papal-states", "tuscany", "parma",
            "modena", "lucca", "san-marino", "malta":
            return .italian
        case "switzerland", "luxembourg", "austrian-empire", "prussia", "bavaria",
            "saxony", "hanover", "wurttemberg", "baden", "hesse-darmstadt",
            "hesse-kassel", "brunswick", "nassau", "mecklenburg-schwerin",
            "mecklenburg-strelitz", "oldenburg", "german-minor-states",
            "german-free-cities", "liechtenstein":
            return .german
        case "sweden-norway", "denmark", "iceland-faroes-greenland":
            return .nordic
        case "russian-empire", "congress-poland", "krakow", "serbia", "wallachia",
            "moldavia", "montenegro":
            return .slavic
        case "greek-insurrection", "ionian-islands":
            return .greek
        case "ottoman-empire", "ottoman_empire_middle_east":
            return .turkish
        case "qajar_persia":
            return .persian
        case "soran_kurdish_principality", "bab an_kurdish_principality":
            return .kurdish
        case "morocco", "algiers", "tunisia", "tripolitania", "egypt", "egypt_muhammad_ali",
            "second_saudi_state", "yemen_zaidi_imamate", "muscat_oman", "kuwait_sheikhdom",
            "bahrain_sheikhdom", "qatar_tribal_communities", "trucial_coast",
            "hejaz_sherifate_mecca", "ottoman_syria", "ottoman_baghdad", "ottoman_basra",
            "oman_zanzibar":
            return .arabic
        case "united_states", "upper_canada", "nova_scotia", "new_brunswick",
            "prince_edward_island", "newfoundland", "ruperts_land",
            "northwest_territories_british", "oregon_country", "british_honduras",
            "united-kingdom", "new_south_wales", "van_diemens_land", "norfolk_island",
            "cape_colony", "sierra_leone":
            return .english
        case "french_guiana", "senegal":
            return .french
        case "british_guiana":
            return .english
        case "araucania_mapuche", "patagonia_indigenous", "aboriginal_australian_polities",
            "new_zealand_maori_polities", "rapa_nui":
            return id == "new_zealand_maori_polities" ? .maori : .indigenousAmerican
        case "qing_china":
            return .chinese
        case "japan":
            return .japanese
        case "joseon_korea":
            return .korean
        case "british_india", "hyderabad", "mysore", "sikh_empire", "maratha_principalities",
            "nepal", "bhutan", "ceylon":
            return .southAsian
        case "burma":
            return .southeastAsian
        case "siam":
            return .thai
        case "vietnam":
            return .vietnamese
        case "cambodia", "vientiane", "luang_prabang":
            return .southeastAsian
        case "brunei", "aceh", "yogyakarta":
            return .indonesian
        case "bukhara", "khiva", "kokand", "kazakh_hordes":
            return .persian
        case "ethiopia":
            return .eastAfrican
        case "swahili_coast":
            return .eastAfrican
        case "sokoto", "bornu", "futa_jallon":
            return .westAfrican
        case "ashanti":
            return .akan
        case "dahomey", "oyo", "benin_kingdom":
            return .yoruba
        case "kingdom_kongo", "lunda", "portuguese_angola":
            return .westAfrican
        case "zulu":
            return .zulu
        case "merina":
            return .malagasy
        case "portuguese_mozambique":
            return .eastAfrican
        case "hawaiian_kingdom":
            return .hawaiian
        case "tahiti_pomare_kingdom", "tonga_polities", "samoan_polities",
            "marquesas_polities", "cook_islands_polities", "society_islands_polities":
            return .polynesian
        case "fiji_polities", "papua_new_guinea_polities", "solomon_islands_polities",
            "vanuatu_polities", "new_caledonia_polities":
            return .melanesian
        case "caroline_islands_polities", "marshall_islands_polities",
            "caroline_palawan_micronesia":
            return .micronesian
        case "mosquito_coast":
            return .indigenousAmerican
        default:
            return tradition(for: origin.region)
        }
    }

    private static func tradition(for region: HistoricalRegion) -> Tradition {
        switch region {
        case .northAmerica: .english
        case .europe: .german
        case .centralAmerica, .southAmerica: .spanish
        case .africa: .westAfrican
        case .asia: .southAsian
        case .middleEast: .arabic
        case .oceania: .polynesian
        }
    }

    private static func namePool(for tradition: Tradition) -> NamePool {
        switch tradition {
        case .english:
            NamePool(
                male: ["James", "Thomas", "William", "John", "Henry", "Samuel", "Elias", "Charles"],
                female: ["Mary", "Elizabeth", "Anne", "Sarah", "Eleanor", "Clara", "Jane", "Catherine"],
                surnames: ["Bennett", "Carter", "Miller", "Morgan", "Reed", "Turner", "Walker", "Wright"])
        case .french:
            NamePool(
                male: ["Étienne", "Louis", "Jean", "Pierre", "Jacques", "Henri", "Antoine", "Lucien"],
                female: ["Marie", "Jeanne", "Claire", "Louise", "Marguerite", "Élise", "Amélie", "Adèle"],
                surnames: ["Moreau", "Laurent", "Lefèvre", "Dubois", "Bernard", "Roux", "Garnier", "Petit"])
        case .spanish:
            NamePool(
                male: ["José", "Juan", "Miguel", "Francisco", "Diego", "Manuel", "Antonio", "Rafael"],
                female: ["María", "Isabel", "Carmen", "Josefa", "Juana", "Catalina", "Inés", "Rosa"],
                surnames: ["García", "Rodríguez", "Martínez", "López", "González", "Pérez", "Sánchez", "Morales"])
        case .portuguese:
            NamePool(
                male: ["João", "Manuel", "António", "José", "Francisco", "Pedro", "Joaquim", "Tomás"],
                female: ["Maria", "Ana", "Isabel", "Joana", "Francisca", "Teresa", "Rita", "Catarina"],
                surnames: ["Silva", "Santos", "Pereira", "Costa", "Oliveira", "Rodrigues", "Almeida", "Ferreira"])
        case .italian:
            NamePool(
                male: ["Giovanni", "Giuseppe", "Antonio", "Luigi", "Carlo", "Pietro", "Francesco", "Domenico"],
                female: ["Maria", "Giovanna", "Rosa", "Caterina", "Lucia", "Teresa", "Anna", "Elena"],
                surnames: ["Rossi", "Bianchi", "Romano", "Moretti", "Conti", "Ricci", "Marino", "Ferrari"])
        case .dutch:
            NamePool(
                male: ["Jan", "Pieter", "Willem", "Hendrik", "Cornelis", "Dirk", "Hendrikus", "Maarten"],
                female: ["Maria", "Anna", "Johanna", "Elisabeth", "Catharina", "Petronella", "Geertruida", "Neeltje"],
                surnames: ["de Vries", "Jansen", "Bakker", "Visser", "Smit", "de Boer", "Mulder", "van Dijk"])
        case .german:
            NamePool(
                male: ["Johann", "Friedrich", "Karl", "Georg", "Heinrich", "Wilhelm", "Franz", "Ludwig"],
                female: ["Anna", "Maria", "Katharina", "Elisabeth", "Margarethe", "Therese", "Johanna", "Clara"],
                surnames: ["Müller", "Schmidt", "Weber", "Fischer", "Meyer", "Wagner", "Becker", "Hoffmann"])
        case .nordic:
            NamePool(
                male: ["Anders", "Erik", "Lars", "Nils", "Johan", "Magnus", "Oskar", "Sven"],
                female: ["Anna", "Ingrid", "Karin", "Maja", "Brita", "Astrid", "Sofia", "Lena"],
                surnames: ["Andersson", "Johansson", "Lindberg", "Nielsen", "Olsen", "Eriksson", "Hansen", "Larsson"])
        case .slavic:
            NamePool(
                male: ["Aleksandr", "Ivan", "Nikolai", "Mikhail", "Pavel", "Dimitri", "Stefan", "Marek"],
                female: ["Anna", "Anastasia", "Elena", "Katarina", "Milena", "Mariya", "Zofia", "Jelena"],
                surnames: ["Ivanov", "Petrov", "Kowalski", "Novak", "Popov", "Marković", "Dvořák", "Volkov"])
        case .greek:
            NamePool(
                male: ["Nikolaos", "Georgios", "Dimitrios", "Ioannis", "Andreas", "Theodoros", "Petros", "Alexandros"],
                female: ["Eleni", "Maria", "Aikaterini", "Sophia", "Dimitra", "Theodora", "Agathi", "Anastasia"],
                surnames: [
                    "Papadopoulos", "Georgiou", "Nikolaidis", "Kostopoulos", "Alexiou", "Dimitriou", "Pappas", "Vlachos"
                ])
        case .turkish:
            NamePool(
                male: ["Mehmed", "Mustafa", "Ahmed", "Hüseyin", "Ali", "Hasan", "Osman", "İbrahim"],
                female: ["Fatma", "Ayşe", "Emine", "Hatice", "Zeynep", "Meryem", "Aişe", "Safiye"],
                surnames: ["Demir", "Kaya", "Yılmaz", "Çelik", "Özdemir", "Şahin", "Arslan", "Aydın"])
        case .arabic:
            NamePool(
                male: ["Ahmad", "Ali", "Hassan", "Ibrahim", "Yusuf", "Omar", "Abdullah", "Khalil"],
                female: ["Amina", "Fatima", "Layla", "Zahra", "Maryam", "Khadija", "Hana", "Salma"],
                surnames: ["Haddad", "Nasser", "Khalil", "Mansour", "Saleh", "Farah", "Sabbagh", "Hussein"])
        case .persian:
            NamePool(
                male: ["Ali", "Reza", "Hassan", "Jafar", "Mehdi", "Abbas", "Rahim", "Karim"],
                female: ["Fatemeh", "Zahra", "Maryam", "Parvaneh", "Shirin", "Leila", "Afsaneh", "Mahin"],
                surnames: ["Farahani", "Hosseini", "Rahimi", "Karimi", "Mohammadi", "Sadeghi", "Kazemi", "Nouri"])
        case .kurdish:
            NamePool(
                male: ["Kawa", "Azad", "Dara", "Hassan", "Soran", "Karim", "Rashid", "Omar"],
                female: ["Avin", "Berfin", "Dilan", "Rojin", "Shirin", "Zilan", "Leyla", "Narin"],
                surnames: ["Barzani", "Hama", "Rashid", "Soran", "Salih", "Hassan", "Karim", "Ahmad"])
        case .haitian:
            NamePool(
                male: ["Jean", "Joseph", "Pierre", "François", "Jacques", "Louis", "Étienne", "Antoine"],
                female: ["Marie", "Élisabeth", "Cécile", "Jeanne", "Rosalie", "Suzanne", "Claire", "Marguerite"],
                surnames: ["Jean-Baptiste", "Pierre", "Joseph", "Louis", "Michel", "Laurent", "Baptiste", "François"])
        case .chinese:
            NamePool(
                male: ["Wei", "Ming", "Jun", "Yong", "Hao", "Jian", "Guang", "Zhi"],
                female: ["Mei", "Lan", "Ying", "Hua", "Xiu", "Lian", "Jing", "Fang"],
                surnames: ["Wang", "Li", "Zhang", "Liu", "Chen", "Yang", "Huang", "Zhao"])
        case .japanese:
            NamePool(
                male: ["Haruto", "Hiroshi", "Takeshi", "Akira", "Kenji", "Masaru", "Noboru", "Shigeru"],
                female: ["Hana", "Yuki", "Aiko", "Kiyo", "Sakura", "Mitsuko", "Tomi", "Fumi"],
                surnames: ["Sato", "Suzuki", "Takahashi", "Tanaka", "Watanabe", "Ito", "Yamamoto", "Nakamura"])
        case .korean:
            NamePool(
                male: ["Seung", "Min-jun", "Ji-ho", "Joon", "Hyun", "Dae", "Sung", "Tae"],
                female: ["Hye-jin", "Seo-yeon", "Ji-yeon", "Eun", "Min", "Young", "Soon", "Hana"],
                surnames: ["Kim", "Lee", "Park", "Choi", "Jung", "Kang", "Yoon", "Jang"])
        case .southAsian:
            NamePool(
                male: ["Ravi", "Arjun", "Dev", "Hari", "Rajan", "Vikram", "Krishna", "Mohan"],
                female: ["Anika", "Devi", "Lakshmi", "Meera", "Priya", "Sita", "Gauri", "Kiran"],
                surnames: ["Sharma", "Patel", "Singh", "Rao", "Nair", "Khan", "Das", "Joshi"])
        case .southeastAsian:
            NamePool(
                male: ["Aung", "Min", "Sok", "Chan", "Vannak", "Kham", "Som", "Boun"],
                female: ["Mya", "Sanda", "Sophea", "Dara", "Nary", "Khamla", "Keo", "Noy"],
                surnames: ["Aung", "Sok", "Chan", "Kham", "Phan", "Mao", "Vong", "Boun"])
        case .thai:
            NamePool(
                male: ["Chai", "Somchai", "Prasert", "Somsak", "Anan", "Suriya", "Prayut", "Kiet"],
                female: ["Malee", "Suda", "Dao", "Kanya", "Pim", "Siri", "Ratri", "Nuan"],
                surnames: ["Srisai", "Boonmee", "Chaiyaporn", "Sukhum", "Saeng", "Thong", "Prasert", "Wong"])
        case .vietnamese:
            NamePool(
                male: ["Minh", "Huy", "An", "Duc", "Thanh", "Bao", "Quang", "Tuan"],
                female: ["Lan", "Linh", "Mai", "Hoa", "Thao", "Ngoc", "Anh", "Yen"],
                surnames: ["Nguyen", "Tran", "Le", "Pham", "Hoang", "Huynh", "Phan", "Vu"])
        case .indonesian:
            NamePool(
                male: ["Ismail", "Hassan", "Darma", "Jaya", "Raden", "Sutanto", "Wira", "Agus"],
                female: ["Siti", "Ayu", "Dewi", "Ratna", "Sari", "Rukmini", "Intan", "Wulan"],
                surnames: ["Wibowo", "Santoso", "Wijaya", "Siregar", "Putra", "Hidayat", "Pratama", "Sulaiman"])
        case .yoruba:
            NamePool(
                male: ["Akin", "Ade", "Babatunde", "Femi", "Olu", "Taiwo", "Kola", "Seyi"],
                female: ["Ayo", "Bisi", "Yetunde", "Tola", "Funke", "Dayo", "Folake", "Morayo"],
                surnames: ["Adebayo", "Ogun", "Adeyemi", "Ojo", "Akin", "Fashola", "Bello", "Okafor"])
        case .akan:
            NamePool(
                male: ["Kofi", "Kwame", "Yaw", "Kojo", "Kwaku", "Kwabena", "Ato", "Kobina"],
                female: ["Ama", "Akosua", "Abena", "Adwoa", "Afia", "Yaa", "Esi", "Akua"],
                surnames: ["Mensah", "Owusu", "Asante", "Boateng", "Osei", "Appiah", "Agyeman", "Tetteh"])
        case .eastAfrican:
            NamePool(
                male: ["Juma", "Hassan", "Bakari", "Salim", "Hamisi", "Abdalla", "Baraka", "Said"],
                female: ["Asha", "Zainabu", "Rehema", "Fatuma", "Neema", "Mwanaidi", "Jamila", "Saada"],
                surnames: ["Hassan", "Mohamed", "Juma", "Abdalla", "Ali", "Bakari", "Mussa", "Said"])
        case .westAfrican:
            NamePool(
                male: ["Amadou", "Ibrahim", "Musa", "Samba", "Boubacar", "Sekou", "Oumar", "Lamine"],
                female: ["Aïssata", "Aminata", "Mariama", "Fatou", "Awa", "Mariam", "Kadiatou", "Fanta"],
                surnames: ["Diallo", "Traoré", "Sow", "Keita", "Barry", "Camara", "Diarra", "Sy"])
        case .zulu:
            NamePool(
                male: ["Bhekizizwe", "Mandla", "Sipho", "Themba", "Mzi", "Nkosinathi", "Jabulani", "Sibusiso"],
                female: ["Nomusa", "Thandiwe", "Zanele", "Nandi", "Lindiwe", "Busisiwe", "Nomvula", "Ayanda"],
                surnames: ["Dlamini", "Zulu", "Khumalo", "Ndlovu", "Mthembu", "Mokoena", "Sithole", "Nkosi"])
        case .malagasy:
            NamePool(
                male: ["Andry", "Raja", "Rasoa", "Hery", "Rivo", "Solo", "Mamy", "Tiana"],
                female: ["Voara", "Soa", "Fara", "Mialy", "Lalao", "Hanitra", "Noro", "Malala"],
                surnames: ["Rakoto", "Rasolo", "Ramanitra", "Andrian", "Rabe", "Rasoa", "Rajaonar", "Randria"])
        case .hawaiian:
            NamePool(
                male: ["Kamehameha", "Keawe", "Kalanikūpule", "Lono", "Koa", "Makoa", "Keoni", "Kahai"],
                female: ["Kaʻahumanu", "Keōpūolani", "Kapiʻolani", "Liliha", "Mele", "Leimomi", "Pua", "Nani"],
                surnames: ["Kalama", "Kekūanaōʻa", "Kaʻōanaʻeha", "Keawe", "Māʻalo", "ʻŌpūnui", "Kahōʻano", "Pākī"])
        case .maori:
            NamePool(
                male: ["Tāne", "Rangi", "Wiremu", "Hōne", "Matiu", "Pita", "Tū", "Hemi"],
                female: ["Hine", "Mere", "Kiri", "Aroha", "Ruiha", "Māhina", "Miriama", "Ani"],
                surnames: ["Te Rangi", "Ngata", "Te Heuheu", "Tāwhiao", "Pōtatau", "Te Wherowhero", "Manu", "Raukawa"])
        case .polynesian:
            NamePool(
                male: ["Tupua", "Māʻilikūkahi", "Tavita", "Tupou", "Mataʻafa", "Teriʻitua", "Maui", "Tane"],
                female: ["Salamasina", "Sina", "Mele", "Lavinia", "Pōmare", "Tupua", "Moana", "Tiare"],
                surnames: ["Tupua", "Tupou", "Pōmare", "Mataʻafa", "Teriʻitua", "Māʻilikūkahi", "Tamasese", "Leota"])
        case .melanesian:
            NamePool(
                male: ["Tari", "Malo", "Ratu", "Saki", "Moses", "Tavola", "Nabou", "Kalo"],
                female: ["Litia", "Mere", "Sera", "Tala", "Miri", "Salote", "Mara", "Kesa"],
                surnames: ["Ratu", "Nabou", "Tavola", "Kalo", "Mata", "Saki", "Vula", "Tari"])
        case .micronesian:
            NamePool(
                male: ["Lazarus", "Takeshi", "Moses", "Eli", "Mwai", "Taro", "Joses", "Ruben"],
                female: ["Maria", "Rita", "Lina", "Mere", "Tina", "Mwai", "Saina", "Rosa"],
                surnames: ["Santos", "Mori", "Moses", "Taro", "Lazarus", "Ruben", "Eli", "Joses"])
        case .indigenousAmerican:
            NamePool(
                male: ["Tupac", "Atahualpa", "Kallfü", "Caupolicán", "Aukan", "Nahuel", "Tupaq", "Pachacuti"],
                female: ["Quilla", "Anahí", "Rayen", "Killa", "Pachamama", "Yma", "Chaska", "Sayen"],
                surnames: ["Antilef", "Huenchul", "Puel", "Quispe", "Yupanqui", "Huilipan", "Catrileo", "Coñuepan"])
        }
    }
}
