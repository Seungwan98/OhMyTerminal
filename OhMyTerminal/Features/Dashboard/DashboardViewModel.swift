//
//  DashboardViewModel.swift
//  OhMyTerminal
//
//  Created by Antigravity on 1/29/26.
//

import Foundation
import Combine

class DashboardViewModel: ObservableObject {
    @Published var savedProfiles: [ServerProfile] = []
    
    init() {
        loadProfiles()
    }
    
    func addProfile(_ profile: ServerProfile) {
        if let index = savedProfiles.firstIndex(where: { $0.id == profile.id }) {
            savedProfiles[index] = profile
        } else {
            savedProfiles.append(profile)
        }
        saveProfiles()
    }
    
    func deleteProfile(at offsets: IndexSet) {
        savedProfiles.remove(atOffsets: offsets)
        saveProfiles()
    }
    
    private func loadProfiles() {
        if let data = UserDefaults.standard.data(forKey: "serverProfiles"),
           let decoded = try? JSONDecoder().decode([ServerProfile].self, from: data) {
            savedProfiles = decoded
        } else {
            // Initial Seed
            savedProfiles = [ServerProfile.preview]
        }
    }
    
    private func saveProfiles() {
        if let encoded = try? JSONEncoder().encode(savedProfiles) {
            UserDefaults.standard.set(encoded, forKey: "serverProfiles")
        }
    }
}
