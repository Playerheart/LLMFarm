import SwiftUI

struct SamplingSettingsView: View {

    @Binding var model_sampling: String
    @Binding var model_samplings: [String]
    @Binding var model_temp: Float
    @Binding var model_top_k: Int32
    @Binding var model_top_p: Float
    @Binding var model_min_p: Float
    @Binding var model_repeat_last_n: Int32
    @Binding var model_repeat_penalty: Float
    @Binding var mirostat: Int32
    @Binding var mirostat_tau: Float
    @Binding var mirostat_eta: Float
    @Binding var tfs_z: Float
    @Binding var typical_p: Float
    @Binding var grammar: String
    @Binding var model_inference: String
    @Binding var grammars_previews: [String]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("chatSettings.sampling.method")
                    Spacer()
                    Picker("Sampling", selection: $model_sampling) {
                        ForEach(model_samplings, id: \.self) { method in
                            Text(method).tag(method)
                        }
                    }
                    .onChange(of: model_sampling) { newValue in
                        switch newValue {
                        case "greedy":
                            model_temp = 0.0
                            mirostat = 0
                        case "mirostat":
                            mirostat = 1
                        case "mirostat_v2":
                            mirostat = 2
                        default:
                            if model_temp == 0 { model_temp = 0.7 }
                            mirostat = 0
                        }
                    }
                }

                if model_sampling == "temperature" {
                    HStack {
                        Text("Temperature: \(String(format: "%.2f", model_temp))")
                        Slider(value: $model_temp, in: 0.0...2.0, step: 0.05)
                    }

                    HStack {
                        Text("Top-K")
                        Spacer()
                        TextField("40", value: $model_top_k, formatter: NumberFormatter())
                            .frame(width: 70)
                            .multilineTextAlignment(.trailing)
                            .textFieldStyle(.roundedBorder)
                    }

                    HStack {
                        Text("Top-P: \(String(format: "%.2f", model_top_p))")
                        Slider(value: $model_top_p, in: 0.0...1.0, step: 0.01)
                    }

                    HStack {
                        Text("Min-P: \(String(format: "%.2f", model_min_p))")
                        Slider(value: $model_min_p, in: 0.0...0.5, step: 0.01)
                    }
                } else if model_sampling == "mirostat" || model_sampling == "mirostat_v2" {
                    HStack {
                        Text("Mirostat Tau: \(String(format: "%.1f", mirostat_tau))")
                        Slider(value: $mirostat_tau, in: 0.0...10.0, step: 0.5)
                    }
                    HStack {
                        Text("Mirostat Eta: \(String(format: "%.2f", mirostat_eta))")
                        Slider(value: $mirostat_eta, in: 0.01...1.0, step: 0.01)
                    }
                }

                HStack {
                    Text("Repeat Penalty: \(String(format: "%.2f", model_repeat_penalty))")
                    Slider(value: $model_repeat_penalty, in: 1.0...1.5, step: 0.05)
                }

                HStack {
                    Text("Repeat Last N")
                    Spacer()
                    TextField("64", value: $model_repeat_last_n, formatter: NumberFormatter())
                        .frame(width: 70)
                        .multilineTextAlignment(.trailing)
                        .textFieldStyle(.roundedBorder)
                }

                HStack {
                    Text("Grammar")
                    Spacer()
                    Picker("Grammar", selection: $grammar) {
                        ForEach(grammars_previews, id: \.self) { g in
                            Text(g).tag(g)
                        }
                    }
                }
            }
            .padding(.vertical, 4)
        }
    }
}
