//
//  LLMFarm/Settings/ChatSettings/SettingsHeaderView.swift
//  LLMFarm
//

import SwiftUI

struct SettingsHeaderView: View {

    @Binding var add_chat_dialog: Bool
    @Binding var edit_chat_dialog: Bool
    @Binding var model_title: String
    @Binding var model_not_selected_alert: Bool
    var save_chat_settings: () -> Void
    var onBackToBasic: (() -> Void)? = nil

    var body: some View {
        HStack {
            if let onBack = onBackToBasic {
                Button {
                    onBack()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text("chatSettings.advanced.backShort")
                    }
                }
                .buttonStyle(.borderless)
            } else {
                Button("settingsHeader.cancel") {
                    add_chat_dialog = false
                    edit_chat_dialog = false
                }
                .buttonStyle(.borderless)
            }

            Spacer()

            Text(edit_chat_dialog ? "settingsHeader.title.edit" : "settingsHeader.title.add")
                .font(.headline)
                .lineLimit(1)

            Spacer()

            Button(edit_chat_dialog ? "settingsHeader.save" : "settingsHeader.add") {
                save_chat_settings()
            }
            .fontWeight(.semibold)
            .buttonStyle(.borderless)
            .alert("settingsHeader.modelNotSelected.title", isPresented: $model_not_selected_alert) {
                Button("settingsHeader.modelNotSelected.ok", role: .cancel) { }
            }
        }
        .padding(.vertical, 8)
    }
}
