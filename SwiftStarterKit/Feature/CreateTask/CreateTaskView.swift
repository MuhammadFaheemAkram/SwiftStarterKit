//
//  CreateTaskView.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import SwiftUI

/// The create/edit form, presented as a sheet. It binds directly to the view model's
/// fields, shows the inline title-validation error, and dismisses itself once the view
/// model reports a successful save.
struct CreateTaskView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: CreateTaskViewModel

    init(viewModel: CreateTaskViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        @Bindable var viewModel = viewModel
        NavigationStack {
            Form {
                Section {
                    AppTextField(
                        title: "Title",
                        text: $viewModel.title,
                        placeholder: "What needs doing?",
                        error: viewModel.titleError
                    )

                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Text("Notes")
                            .font(Theme.Typography.caption)
                            .foregroundStyle(Theme.Colors.secondaryText)
                        TextField("Optional notes", text: $viewModel.notes, axis: .vertical)
                            .lineLimit(3...6)
                    }
                }

                Section {
                    Toggle("Set due date", isOn: hasDueDate)
                    if viewModel.dueDate != nil {
                        DatePicker("Due date", selection: dueDate, displayedComponents: .date)
                    }
                    Toggle("Completed", isOn: $viewModel.isCompleted)
                }

                if let saveError = viewModel.saveError {
                    Section {
                        Text(saveError)
                            .font(Theme.Typography.caption)
                            .foregroundStyle(Theme.Colors.error)
                    }
                }
            }
            .navigationTitle(viewModel.navigationTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task { await viewModel.save() }
                    }
                    .disabled(viewModel.isSaving)
                }
            }
            .onChange(of: viewModel.didSave) { _, didSave in
                if didSave { dismiss() }
            }
        }
    }

    // Bridges the optional `dueDate` to the toggle + date picker: the toggle turns a
    // due date on/off, the picker edits it while present.
    private var hasDueDate: Binding<Bool> {
        Binding(
            get: { viewModel.dueDate != nil },
            set: { viewModel.dueDate = $0 ? (viewModel.dueDate ?? Date()) : nil }
        )
    }

    private var dueDate: Binding<Date> {
        Binding(
            get: { viewModel.dueDate ?? Date() },
            set: { viewModel.dueDate = $0 }
        )
    }
}

#Preview("Create") {
    CreateTaskView(viewModel: AppEnvironment.preview().makeCreateTaskViewModel())
}
