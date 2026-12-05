//
//  LLMFarm/Settings/ChatSettings/PromptSettingsView.swift
//  LLMFarm
//

import SwiftUI

struct PromptSettingsView: View {

    @Binding var prompt_format: String
    @Binding var warm_prompt: String
    @Binding var skip_tokens: String
    @Binding var reverse_prompt: String
    @Binding var add_bos_token: Bool
    @Binding var add_eos_token: Bool
    @Binding var parse_special_tokens: Bool
    @Binding var auto_chat_template: Bool
    @Binding var model_inference: String

    @State private var showManualFormat: Bool = false

    private func dismissKeyboard() {
        #if os(iOS)
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        #endif
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                GroupBox(label: HStack {
                    Text("promptSettings.autoTemplate.title")
                    SettingInfoButton(titleKey: "promptSettings.autoTemplate.title", descriptionKey: "promptSettings.autoTemplate.desc")
                }) {
                    Toggle("promptSettings.autoTemplate.toggle", isOn: $auto_chat_template)
                        .padding(.vertical, 4)
                }

                GroupBox(label: HStack {
                    Text("promptSettings.section.format")
                    SettingInfoButton(titleKey: "promptSettings.section.format", descriptionKey: "promptSettings.section.format.desc")
                }) {
                    VStack(alignment: .leading, spacing: 10) {
                        if !auto_chat_template || showManualFormat {
                            TextEditor(text: $prompt_format)
                                .frame(minHeight: 100)
                                .font(.system(.footnote, design: .monospaced))
                                .padding(4)
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(Color.secondary.opacity(0.25), lineWidth: 1)
                                )
                        } else {
                            Button {
                                withAnimation {
                                    showManualFormat = true
                                }
                            } label: {
                                HStack {
                                    Text("Редактировать шаблон вручную")
                                        .font(.caption)
                                        .foregroundColor(.accentColor)
                                    Spacer()
                                    Image(systemName: "chevron.down")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                            .buttonStyle(.borderless)
                        }

                        HStack {
                            Text("promptSettings.reversePrompts")
                            SettingInfoButton(titleKey: "promptSettings.reversePrompts", descriptionKey: "promptSettings.reversePrompts.desc")
                            Spacer()
                            TextField("<|im_end|>", text: $reverse_prompt)
                                .textFieldStyle(.roundedBorder)
                                .frame(maxWidth: 160)
                        }

                        HStack {
                            Text("promptSettings.skipTokens")
                            SettingInfoButton(titleKey: "promptSettings.skipTokens", descriptionKey: "promptSettings.skipTokens.desc")
                            Spacer()
                            TextField("<|im_start|>", text: $skip_tokens)
                                .textFieldStyle(.roundedBorder)
                                .frame(maxWidth: 160)
                        }
                    }
                    .padding(.vertical, 4)
                }

                GroupBox(label: Text("promptSettings.section.options")) {
                    VStack(alignment: .leading, spacing: 8) {
                        Toggle(isOn: $add_bos_token) {
                            HStack(spacing: 6) {
                                Text("promptSettings.bos")
                                SettingInfoButton(titleKey: "promptSettings.bos", descriptionKey: "promptSettings.bos.desc")
                            }
                        }
                        Toggle(isOn: $add_eos_token) {
                            HStack(spacing: 6) {
                                Text("promptSettings.eos")
                                SettingInfoButton(titleKey: "promptSettings.eos", descriptionKey: "promptSettings.eos.desc")
                            }
                        }
                        Toggle(isOn: $parse_special_tokens) {
                            HStack(spacing: 6) {
                                Text("promptSettings.parseSpecial")
                                SettingInfoButton(titleKey: "promptSettings.parseSpecial", descriptionKey: "promptSettings.parseSpecial.desc")
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .padding(.vertical, 4)
        }
        .scrollDismissesKeyboard(.interactively)
        .contentShape(Rectangle())
        .onTapGesture {
            dismissKeyboard()
        }
    }
}
