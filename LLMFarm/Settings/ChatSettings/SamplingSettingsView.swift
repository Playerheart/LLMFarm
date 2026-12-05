//
//  LLMFarm/Settings/ChatSettings/SamplingSettingsView.swift
//  LLMFarm
//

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
                    Text("sampling.mode")
                    SettingInfoButton(titleKey: "sampling.mode", descriptionKey: "sampling.mode.desc")
                    Spacer()
                    Picker("", selection: $model_sampling) {
                        ForEach(model_samplings, id: \.self) { method in
                            Text(LocalizedStringKey("sampling.mode." + method)).tag(method)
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
                            if model_temp == 0 { model_temp = 0.45 }
                            mirostat = 0
                        }
                    }
                }

                if model_sampling == "temperature" {
                    HStack {
                        Text("sampling.temp")
                        SettingInfoButton(titleKey: "sampling.temp", descriptionKey: "sampling.temp.desc")
                        Text(String(format: "%.2f", model_temp))
                            .monospacedDigit()
                            .foregroundColor(.secondary)
                        Slider(value: $model_temp, in: 0.0...2.0, step: 0.05)
                    }

                    HStack {
                        Text("sampling.topK")
                        SettingInfoButton(titleKey: "sampling.topK", descriptionKey: "sampling.topK.desc")
                        Spacer()
                        TextField("30", value: $model_top_k, formatter: NumberFormatter())
                            .keyboardType(.numberPad)
                            .frame(width: 70)
                            .multilineTextAlignment(.trailing)
                            .textFieldStyle(.roundedBorder)
                    }

                    HStack {
                        Text("sampling.topP")
                        SettingInfoButton(titleKey: "sampling.topP", descriptionKey: "sampling.topP.desc")
                        Text(String(format: "%.2f", model_top_p))
                            .monospacedDigit()
                            .foregroundColor(.secondary)
                        Slider(value: $model_top_p, in: 0.0...1.0, step: 0.01)
                    }

                    HStack {
                        Text("sampling.minP")
                        SettingInfoButton(titleKey: "sampling.minP", descriptionKey: "sampling.minP.desc")
                        Text(String(format: "%.2f", model_min_p))
                            .monospacedDigit()
                            .foregroundColor(.secondary)
                        Slider(value: $model_min_p, in: 0.0...0.5, step: 0.01)
                    }
                } else if model_sampling == "mirostat" || model_sampling == "mirostat_v2" {
                    HStack {
                        Text("sampling.mirostatTau")
                        SettingInfoButton(titleKey: "sampling.mirostatTau", descriptionKey: "sampling.mirostatTau.desc")
                        Text(String(format: "%.1f", mirostat_tau))
                            .monospacedDigit()
                        Slider(value: $mirostat_tau, in: 0.0...10.0, step: 0.5)
                    }
                    HStack {
                        Text("sampling.mirostatEta")
                        SettingInfoButton(titleKey: "sampling.mirostatEta", descriptionKey: "sampling.mirostatEta.desc")
                        Text(String(format: "%.2f", mirostat_eta))
                            .monospacedDigit()
                        Slider(value: $mirostat_eta, in: 0.01...1.0, step: 0.01)
                    }
                }

                HStack {
                    Text("sampling.repeatPenalty")
                    SettingInfoButton(titleKey: "sampling.repeatPenalty", descriptionKey: "sampling.repeatPenalty.desc")
                    Text(String(format: "%.2f", model_repeat_penalty))
                        .monospacedDigit()
                        .foregroundColor(.secondary)
                    Slider(value: $model_repeat_penalty, in: 1.0...1.5, step: 0.02)
                }

                HStack {
                    Text("sampling.repeatLastN")
                    SettingInfoButton(titleKey: "sampling.repeatLastN", descriptionKey: "sampling.repeatLastN.desc")
                    Spacer()
                    TextField("64", value: $model_repeat_last_n, formatter: NumberFormatter())
                        .keyboardType(.numberPad)
                        .frame(width: 70)
                        .multilineTextAlignment(.trailing)
                        .textFieldStyle(.roundedBorder)
                }

                HStack {
                    Text("sampling.grammar")
                    SettingInfoButton(titleKey: "sampling.grammar", descriptionKey: "sampling.grammar.desc")
                    Spacer()
                    Picker("", selection: $grammar) {
                        ForEach(grammars_previews, id: \.self) { g in
                            Text(g).tag(g)
                        }
                    }
                }
            }
            .padding(.vertical, 4)
        }
        .scrollDismissesKeyboard(.interactively)
    }
}
