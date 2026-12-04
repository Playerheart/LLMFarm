import SwiftUI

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
                Text("chatSettings.prediction.threads")
                Spacer()
                TextField("0", value: $numberOfThreads, formatter: NumberFormatter())
                    .frame(width: 70)
                    .multilineTextAlignment(.trailing)
                    .textFieldStyle(.roundedBorder)
            }

            HStack {
                Text("chatSettings.prediction.context")
                Spacer()
                TextField("2048", value: $model_context, formatter: NumberFormatter())
                    .frame(width: 80)
                    .multilineTextAlignment(.trailing)
                    .textFieldStyle(.roundedBorder)
            }

            HStack {
                Text("chatSettings.prediction.batch")
                Spacer()
                TextField("512", value: $model_n_batch, formatter: NumberFormatter())
                    .frame(width: 80)
                    .multilineTextAlignment(.trailing)
                    .textFieldStyle(.roundedBorder)
            }

            HStack {
                Text("chatSettings.prediction.maxTokens")
                Spacer()
                TextField("0", value: $n_predict, formatter: NumberFormatter())
                    .frame(width: 80)
                    .multilineTextAlignment(.trailing)
                    .textFieldStyle(.roundedBorder)
            }

            HStack {
                Text("KV-Cache Precision")
                Spacer()
                Picker("KV-Cache Precision", selection: $kv_cache_type) {
                    ForEach(kvCacheTypes, id: \.self) { type in
                        Text(type).tag(type)
                    }
                }
                .pickerStyle(.segmented)
                .frame(maxWidth: 190)
            }

            Toggle("chatSettings.prediction.metal", isOn: $use_metal)

            if has_clip {
                Toggle("chatSettings.prediction.clipMetal", isOn: $use_clip_metal)
            }

            Toggle("Flash Attention", isOn: $flash_attn)
            Toggle("mmap", isOn: $mmap)

            #if !os(iOS)
            Toggle("mlock", isOn: $mlock)
            #endif
        }
        .padding(.vertical, 4)
    }
}
