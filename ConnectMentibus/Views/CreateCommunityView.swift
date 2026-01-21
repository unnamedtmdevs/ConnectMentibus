//
//  CreateCommunityView.swift
//  ConnectMentibus
//
//  Created by Simon Bakhanets on 21.01.2026.
//

import SwiftUI

struct CreateCommunityView: View {
    @EnvironmentObject var communityViewModel: CommunityViewModel
    @Environment(\.presentationMode) var presentationMode
    
    @State private var name = ""
    @State private var description = ""
    @State private var selectedCategory = "Technology"
    @State private var tags = ""
    @State private var isPrivate = false
    
    let brandColor = Color(hex: "147B45")
    let categories = CommunityCategory.allCases.map { $0.rawValue }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Basic Information")) {
                    TextField("Community Name", text: $name)
                    
                    TextEditor(text: $description)
                        .frame(height: 100)
                        .overlay(
                            Group {
                                if description.isEmpty {
                                    Text("Description")
                                        .foregroundColor(.gray.opacity(0.5))
                                        .padding(.top, 8)
                                        .padding(.leading, 5)
                                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                                }
                            }
                        )
                }
                
                Section(header: Text("Category")) {
                    Picker("Category", selection: $selectedCategory) {
                        ForEach(categories, id: \.self) { category in
                            Text(category).tag(category)
                        }
                    }
                }
                
                Section(header: Text("Tags (comma separated)")) {
                    TextField("e.g., iOS, Swift, Mobile", text: $tags)
                }
                
                Section(header: Text("Privacy")) {
                    Toggle("Private Community", isOn: $isPrivate)
                }
                
                Section {
                    Button(action: createCommunity) {
                        Text("Create Community")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(isFormValid ? brandColor : Color.gray)
                            .cornerRadius(10)
                    }
                    .disabled(!isFormValid)
                    .listRowBackground(Color.clear)
                }
            }
            .navigationTitle("New Community")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
    }
    
    var isFormValid: Bool {
        !name.isEmpty && !description.isEmpty
    }
    
    func createCommunity() {
        let tagArray = tags.split(separator: ",").map { String($0).trimmingCharacters(in: .whitespaces) }
        
        communityViewModel.createCommunity(
            name: name,
            description: description,
            category: selectedCategory,
            tags: tagArray,
            isPrivate: isPrivate
        )
        
        presentationMode.wrappedValue.dismiss()
    }
}
