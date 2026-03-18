//
//  TaskManagerApp.swift
//  TaskManager
//
//  Created by Macbook Pro on 17/03/26.
//

import SwiftUI
import CoreData

@main
struct TaskManagerApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .preferredColorScheme(.dark) 
        }
    }
}
