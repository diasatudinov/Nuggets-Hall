//
//  ZZAchievementsViewModel.swift
//  Nuggets-Hall
//
//  Created by Dias Atudinov on 08.10.2025.
//


import SwiftUI

class ZZAchievementsViewModel: ObservableObject {
    
    @Published var achievements: [NEGAchievement] = [
        NEGAchievement(image: "achieve1ImageNH", title: "achieve1TextNH", isAchieved: false),
        NEGAchievement(image: "achieve2ImageNH", title: "achieve2TextNH", isAchieved: false),
        NEGAchievement(image: "achieve3ImageNH", title: "achieve3TextNH", isAchieved: false),
        NEGAchievement(image: "achieve4ImageNH", title: "achieve4TextNH", isAchieved: false),
        NEGAchievement(image: "achieve5ImageNH", title: "achieve5TextNH", isAchieved: false),
    ] {
        didSet {
            saveAchievementsItem()
        }
    }
        
    init() {
        loadAchievementsItem()
    }
    
    private let userDefaultsAchievementsKey = "achievementsKeyNH"
    
    func achieveToggle(_ achive: NEGAchievement) {
        guard let index = achievements.firstIndex(where: { $0.id == achive.id })
        else {
            return
        }
        achievements[index].isAchieved.toggle()
        
    }
   
    
    
    func saveAchievementsItem() {
        if let encodedData = try? JSONEncoder().encode(achievements) {
            UserDefaults.standard.set(encodedData, forKey: userDefaultsAchievementsKey)
        }
        
    }
    
    func loadAchievementsItem() {
        if let savedData = UserDefaults.standard.data(forKey: userDefaultsAchievementsKey),
           let loadedItem = try? JSONDecoder().decode([NEGAchievement].self, from: savedData) {
            achievements = loadedItem
        } else {
            print("No saved data found")
        }
    }
}

struct NEGAchievement: Codable, Hashable, Identifiable {
    var id = UUID()
    var image: String
    var title: String
    var isAchieved: Bool
}
