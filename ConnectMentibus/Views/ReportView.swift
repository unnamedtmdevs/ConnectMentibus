//
//  ReportView.swift
//  ConnectMentibus
//
//  Created by Simon Bakhanets on 21.01.2026.
//

import SwiftUI

struct ReportView: View {
    let contentType: ReportContentType
    let contentId: UUID
    @Environment(\.presentationMode) var presentationMode
    
    @State private var selectedReason: ReportReason = .spam
    @State private var description = ""
    @State private var showingConfirmation = false
    
    let brandColor = Color(hex: "147B45")
    let dataService = DataService.shared
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Why are you reporting this \(contentType.rawValue.lowercased())?")) {
                    Picker("Reason", selection: $selectedReason) {
                        ForEach(ReportReason.allCases, id: \.self) { reason in
                            HStack {
                                Image(systemName: reason.icon)
                                Text(reason.rawValue)
                            }
                            .tag(reason)
                        }
                    }
                    .pickerStyle(.inline)
                }
                
                Section(header: Text("Additional Details (Optional)")) {
                    TextEditor(text: $description)
                        .frame(height: 100)
                }
                
                Section {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("What happens next?")
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        Label("Your report is reviewed within 24 hours", systemImage: "clock.fill")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                        
                        Label("Multiple reports trigger automatic review", systemImage: "shield.fill")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                        
                        Label("Violating content is removed immediately", systemImage: "trash.fill")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .padding(.vertical, 5)
                }
                
                Section {
                    Button(action: submitReport) {
                        HStack {
                            Spacer()
                            Image(systemName: "flag.fill")
                            Text("Submit Report")
                                .font(.headline)
                            Spacer()
                        }
                        .foregroundColor(.white)
                        .padding()
                        .background(brandColor)
                        .cornerRadius(10)
                    }
                    .listRowBackground(Color.clear)
                }
            }
            .navigationTitle("Report Content")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
            .alert(isPresented: $showingConfirmation) {
                Alert(
                    title: Text("Report Submitted"),
                    message: Text("Thank you for helping keep our community safe. We'll review this report within 24 hours."),
                    dismissButton: .default(Text("OK")) {
                        presentationMode.wrappedValue.dismiss()
                    }
                )
            }
        }
    }
    
    func submitReport() {
        dataService.reportContent(
            contentType: contentType,
            contentId: contentId,
            reason: selectedReason,
            description: description
        )
        showingConfirmation = true
    }
}
