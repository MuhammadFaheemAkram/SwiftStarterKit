//
//  TaskRow.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import SwiftUI

/// A single task row: a completion toggle, the title, and an optional due date. The
/// toggle uses `.borderless` so it captures its own taps while the enclosing
/// `NavigationLink` still handles taps elsewhere on the row.
struct TaskRow: View {
    let task: TaskItem
    let onToggle: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Button(action: onToggle) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(task.isCompleted ? Theme.Colors.accent : Theme.Colors.secondaryText)
            }
            .buttonStyle(.borderless)
            .accessibilityLabel(task.isCompleted ? "Mark as not done" : "Mark as done")

            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(task.title)
                    .font(Theme.Typography.body)
                    .strikethrough(task.isCompleted, color: Theme.Colors.secondaryText)
                    .foregroundStyle(task.isCompleted ? Theme.Colors.secondaryText : Theme.Colors.primaryText)

                if let dueDate = task.dueDate {
                    Label {
                        Text(dueDate, format: .dateTime.month(.abbreviated).day().year())
                    } icon: {
                        Image(systemName: "calendar")
                    }
                    .font(Theme.Typography.caption)
                    .foregroundStyle(Theme.Colors.secondaryText)
                }
            }
        }
        .padding(.vertical, Theme.Spacing.xs)
    }
}

#Preview {
    List {
        TaskRow(task: .new(title: "Open task with a due date", dueDate: .now)) {}
        TaskRow(task: .new(title: "Completed task", isCompleted: true)) {}
    }
    .listStyle(.plain)
}
