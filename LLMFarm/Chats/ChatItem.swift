//
//  LLMFarm/Chats/ChatItem.swift
//  LLMFarm
//

import SwiftUI

struct ChatItem: View {

    var chatImage: String = ""
    var chatTitle: String = ""
    var message: String = ""
    var time: String = ""
    var model: String = ""
    var chat: String = ""
    var model_size: String = ""
    @Binding var model_name: String
    @Binding var title: String
    var close_chat: () -> Void

    private var resolvedSymbolName: String {
        let legacyMap: [String: String] = [
            "ava0": "bubble.left.and.bubble.right.fill",
            "ava1": "cpu.fill",
            "ava2": "sparkles",
            "ava3": "doc.text.magnifyingglass",
            "ava4": "chevron.left.forwardslash.chevron.right",
            "ava5": "brain.head.profile",
            "ava6": "waveform",
            "ava7": "lightbulb.fill"
        ]
        if let mapped = legacyMap[chatImage] {
            return mapped
        }
        return chatImage.isEmpty ? "bubble.left.and.bubble.right.fill" : chatImage
    }

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color.accentColor.opacity(0.14))
                    .frame(width: 48, height: 48)
                Image(systemName: resolvedSymbolName)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.accentColor)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(chatTitle.isEmpty ? NSLocalizedString("chat.defaultTitle", comment: "") : chatTitle)
                    .font(.headline)
                    .lineLimit(1)

                HStack(spacing: 6) {
                    if !model.isEmpty {
                        Text(GetFileNameWithoutExt(fileName: model))
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                    }
                    if !model_size.isEmpty && model_size != "0.00" {
                        Text("• \(model_size) GB")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                            .monospacedDigit()
                    }
                }
            }

            Spacer(minLength: 0)
        }
        .padding(.vertical, 4)
    }
}
