//
//  ContentView.swift
//  TaskManager
//
//  Created by Macbook Pro on 17/03/26.
//
import SwiftUI
import CoreData

struct ContentView: View {
    
    @StateObject private var viewModel = TaskViewModel()
    
    @State private var newTaskTitle = ""
    @State private var selectedDate = Date()
    @State private var searchText = ""
    
    @State private var selectedTask: Task?
    @State private var updatedTitle = ""
    @State private var showEditSheet = false

    var body: some View {
        NavigationView {
            
            VStack {
                
                // 🔍 Search
                TextField("Search tasks...", text: $searchText)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding()
                    .onChange(of: searchText) {
                        viewModel.fetchTasks(searchText: searchText)
                    }

                // ➕ Add Task
                VStack(spacing: 10) {
                    
                    TextField("Enter task...", text: $newTaskTitle)
                        .textFieldStyle(RoundedBorderTextFieldStyle())

                    DatePicker("Select Date",
                               selection: $selectedDate,
                               displayedComponents: [.date, .hourAndMinute])

                    Button(action: {
                        if !newTaskTitle.isEmpty {
                            viewModel.addTask(title: newTaskTitle, date: selectedDate)
                            newTaskTitle = ""
                        }
                    }) {
                        Text("Add Task")
                            .frame(maxWidth: .infinity)
                    }
                    .padding()
                    .background(Color(red: 0.8, green: 0.75, blue: 1.0)) // 💜 Lavender
                    .foregroundColor(.black)
                    .cornerRadius(10)
                    .shadow(radius: 3)
                }
                .padding()

                // 📋 Task List
                List {
                    ForEach(viewModel.tasks, id: \.self) { task in
                        
                        VStack(alignment: .leading) {
                            
                            HStack {
                                Text(task.name ?? "No Title")
                                    .strikethrough(task.isCompleted, color: .gray)
                                
                                Spacer()
                                
                                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                                    .onTapGesture {
                                        viewModel.toggleTask(task)
                                    }
                            }
                            .onTapGesture {
                                selectedTask = task
                                updatedTitle = task.name ?? ""
                                showEditSheet = true
                            }

                            if let date = task.date {
                                Text(date, style: .date)
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                    .onDelete(perform: viewModel.deleteTask)
                }
            }
            .navigationTitle("Tasks 💜")
            .sheet(isPresented: $showEditSheet) {
                
                VStack(spacing: 15) {
                    
                    Text("Edit Task")
                        .font(.headline)

                    TextField("Update task...", text: $updatedTitle)
                        .textFieldStyle(RoundedBorderTextFieldStyle())

                    Button("Save") {
                        if let task = selectedTask {
                            viewModel.updateTask(task, newTitle: updatedTitle)
                        }
                        showEditSheet = false
                    }
                    .padding()
                    .background(Color(red: 0.8, green: 0.75, blue: 1.0))
                    .cornerRadius(10)
                }
                .padding()
            }
        }
    }
}

