//
//  LLMFarm/Settings/ChatSettings/PredictionSettingsView.swift
//  LLMFarm
//

import SwiftUI

struct SettingInfoButton: View {
    let titleKey: LocalizedStringKey
    let descriptionKey: LocalizedStringKey
    @State private var isPresented = false

    var body: some View {
        Button {
            isPresented.toggle()
        } label: {
            Image(systemName: "info.circle")
                .foregroundColor(.accentColor)
        }
        .buttonStyle(.borderless)
        .popover(isPresented: $isPresented) {
            VStack(alignment: .leading, spacing: 8) {
                Text(titleKey)
                    .font(.headline)
                Text(descriptionKey)
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding()
            .frame(maxWidth: 320)
            .presentationCompactAdaptation(.popover)
        }
    }
}

struct PredictionSettingsView: View {

    @Binding var model_context: Int32
    @Binding var model_n_batch: Int32
    @Binding var n_predict: Int32
    @Binding var numberOfThreads: Int32
    @Binding var use_metal: Bool
    @Binding var use_clip_metal: Bool
    @Binding var mlock: Bool
    @Binding var mmap: Bool
    @Binding var flash_attn: Bool
    @Binding var kv_cache_type: String
    @Binding var model_inference: String
    @Binding var model_inference_inner: String
    @Binding var has_clip: Bool

    private let kvCacheTypes = ["F16", "Q8_0", "Q4_0"]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("prediction.threads")
                SettingInfoButton(titleKey: "prediction.threads", descriptionKey: "prediction.threads.desc")
                Spacer()
                TextField("0", value: $numberOfThreads, formatter: NumberFormatter())
                    .keyboardType(.numberPad)
                    .frame(width: 70)
                    .multilineTextAlignment(.trailing)
                    .textFieldStyle(.roundedBorder)
            }

            HStack {
                Text("prediction.context")
                SettingInfoButton(titleKey: "prediction.context", descriptionKey: "prediction.context.desc")
                Spacer()
                TextField("4096", value: $model_context, formatter: NumberFormatter())
                    .keyboardType(.numberPad)
                    .frame(width: 80)
                    .multilineTextAlignment(.trailing)
                    .textFieldStyle(.roundedBorder)
            }

            HStack {
                Text("prediction.batchSize")
                SettingInfoButton(titleKey: "prediction.batchSize", descriptionKey: "prediction.batchSize.desc")
                Spacer()
                TextField("512", value: $model_n_batch, formatter: NumberFormatter())
                    .keyboardType(.numberPad)
                    .frame(width: 80)
                    .multilineTextAlignment(.trailing)
                    .textFieldStyle(.roundedBorder)
            }

            HStack {
                Text("prediction.predictCount")
                SettingInfoButton(titleKey: "prediction.predictCount", descriptionKey: "prediction.predictCount.desc")
                Spacer()
                TextField("0", value: $n_predict, formatter: NumberFormatter())
                    .keyboardType(.numberPad)
                    .frame(width: 80)
                    .multilineTextAlignment(.trailing)
                    .textFieldStyle(.roundedBorder)
            }

            HStack {
                Text("prediction.kvCache")
                SettingInfoButton(titleKey: "prediction.kvCache", descriptionKey: "prediction.kvCache.desc")
                Spacer()
                Picker("", selection: $kv_cache_type) {
                    ForEach(kvCacheTypes, id: \.self) { type in
                        Text(type).tag(type)
                    }
                }
                .pickerStyle(.segmented)
                .frame(maxWidth: 190)
            }

            Toggle(isOn: $use_metal) {
                HStack(spacing: 6) {
                    Text("prediction.metal")
                    SettingInfoButton(titleKey: "prediction.metal", descriptionKey: "prediction.metal.desc")
                }
            }

            if has_clip {
                Toggle(isOn: $use_clip_metal) {
                    HStack(spacing: 6) {
                        Text("prediction.clipMetal")
                        SettingInfoButton(titleKey: "prediction.clipMetal", descriptionKey: "prediction.clipMetal.desc")
                    }
                }
            }

            Toggle(isOn: $flash_attn) {
                HStack(spacing: 6) {
                    Text("prediction.flashAttn")
                    SettingInfoButton(titleKey: "prediction.flashAttn", descriptionKey: "prediction.flashAttn.desc")
                }
            }

            Toggle(isOn: $mmap) {
                HStack(spacing: 6) {
                    Text("prediction.mmap")
                    SettingInfoButton(titleKey: "prediction.mmap", descriptionKey: "prediction.mmap.desc")
                }
            }

            #if !os(iOS)
            Toggle(isOn: $mlock) {
                HStack(spacing: 6) {
                    Text("prediction.mlock")
                    SettingInfoButton(titleKey: "prediction.mlock", descriptionKey: "prediction.mlock.desc")
                }
            }
            #endif
        }
        .padding(.vertical, 4)
    }
}
