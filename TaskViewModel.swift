//
//  TaskViewModel.swift
//  TaskManager
//
//  Created by Macbook Pro on 17/03/26.
//
import SwiftUI
import CoreData
import UserNotifications
import Combine

class TaskViewModel: ObservableObject {
    
    @Published var tasks: [Task] = []
    
    private let context = PersistenceController.shared.container.viewContext
    
    init() {
        fetchTasks()
        requestNotificationPermission()
    }
    
   
    func fetchTasks(searchText: String = "") {
        let request: NSFetchRequest<Task> = Task.fetchRequest()
        
        if !searchText.isEmpty {
            request.predicate = NSPredicate(format: "name CONTAINS[cd] %@", searchText)
        }
        
        request.sortDescriptors = [NSSortDescriptor(key: "date", ascending: true)]
        
        do {
            tasks = try context.fetch(request)
        } catch {
            print("Error fetching: \(error)")
        }
    }
    
   
    func addTask(title: String, date: Date) {
        let newTask = Task(context: context)
        newTask.name = title
        newTask.date = date
        newTask.isCompleted = false
        
        saveContext()
        scheduleNotification(taskTitle: title, taskDate: date)
        fetchTasks()
    }
    
   
    func deleteTask(at offsets: IndexSet) {
        for index in offsets {
            let task = tasks[index]
            context.delete(task)
        }
        saveContext()
        fetchTasks()
    }
    
    
    func toggleTask(_ task: Task) {
        task.isCompleted.toggle()
        saveContext()
        fetchTasks()
    }
    
 
    func updateTask(_ task: Task, newTitle: String) {
        task.name = newTitle
        saveContext()
        fetchTasks()
    }
    
    private func saveContext() {
        do {
            try context.save()
        } catch {
            print("Error saving: \(error)")
        }
    }
    

    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }
    
    func scheduleNotification(taskTitle: String, taskDate: Date) {
        let content = UNMutableNotificationContent()
        content.title = "Task Reminder"
        content.body = taskTitle
        
        let triggerDate = Calendar.current.dateComponents([.year,.month,.day,.hour,.minute], from: taskDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: triggerDate, repeats: false)
        
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }
}
