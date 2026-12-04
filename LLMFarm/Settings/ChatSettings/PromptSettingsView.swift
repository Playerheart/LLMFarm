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

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                GroupBox(label: Text("GGUF Metadata Template")) {
                    VStack(alignment: .leading, spacing: 6) {
                        Toggle("Auto-detect Chat Template from GGUF", isOn: $auto_chat_template)
                        Text("Использует встроенный шаблон чата из метаданных .gguf файла вместо ручного формата ниже.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 4)
                }

                GroupBox(label: Text("chatSettings.prompt.format")) {
                    VStack(alignment: .leading, spacing: 8) {
                        TextEditor(text: $prompt_format)
                            .frame(minHeight: 110)
                            .font(.system(.body, design: .monospaced))
                            .disabled(auto_chat_template)
                            .opacity(auto_chat_template ? 0.5 : 1.0)

                        HStack {
                            Text("Reverse Prompt")
                            Spacer()
                            TextField("<|im_end|>", text: $reverse_prompt)
                                .textFieldStyle(.roundedBorder)
                                .frame(maxWidth: 180)
                        }

                        HStack {
                            Text("Skip Tokens")
                            Spacer()
                            TextField("<|im_start|>", text: $skip_tokens)
                                .textFieldStyle(.roundedBorder)
                                .frame(maxWidth: 180)
                        }
                    }
                    .padding(.vertical, 4)
                }

                GroupBox(label: Text("chatSettings.prompt.tokens")) {
                    VStack(alignment: .leading, spacing: 8) {
                        Toggle("Add BOS Token", isOn: $add_bos_token)
                        Toggle("Add EOS Token", isOn: $add_eos_token)
                        Toggle("Parse Special Tokens", isOn: $parse_special_tokens)
                    }
                    .padding(.vertical, 4)
                }
            }
            .padding(.vertical, 4)
        }
    }
}
