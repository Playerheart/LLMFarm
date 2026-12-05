//
//  LLMFarm/Settings/ChatSettings/RagSettingsView.swift
//  LLMFarm
//

import SwiftUI
import SimilaritySearchKit
import SimilaritySearchKitDistilbert
import SimilaritySearchKitMiniLMAll
import SimilaritySearchKitMiniLMMultiQA

struct RagSettingsView: View {

    public var ragDir: String
    var ragUrl: URL

    @Binding var chunkSize: Int
    @Binding var chunkOverlap: Int
    @Binding var currentModel: EmbeddingModelType
    @Binding var comparisonAlgorithm: SimilarityMetricType
    @Binding var chunkMethod: TextSplitterType
    @Binding var ragTop: Int

    @State private var searchText: String = ""
    @State private var statusText: String = ""
    @State private var isWorking: Bool = false

    private let embeddingModels: [EmbeddingModelType] = [.minilmMultiQA, .minilmAll, .distilbert]
    private let similarityMetrics: [SimilarityMetricType] = [.dotproduct, .cosine, .euclidian]
    private let textSplitters: [TextSplitterType] = [.recursive, .token, .character]

    init(ragDir: String,
         chunkSize: Binding<Int>,
         chunkOverlap: Binding<Int>,
         currentModel: Binding<EmbeddingModelType>,
         comparisonAlgorithm: Binding<SimilarityMetricType>,
         chunkMethod: Binding<TextSplitterType>,
         ragTop: Binding<Int>) {
        self.ragDir = ragDir
        self.ragUrl = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first?.appendingPathComponent(ragDir) ?? URL(fileURLWithPath: "")
        self._chunkSize = chunkSize
        self._chunkOverlap = chunkOverlap
        self._currentModel = currentModel
        self._comparisonAlgorithm = comparisonAlgorithm
        self._chunkMethod = chunkMethod
        self._ragTop = ragTop
    }

    private func dismissKeyboard() {
        #if os(iOS)
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        #endif
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                GroupBox(label: Text("rag.section.settings")) {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("rag.chunkSize")
                            SettingInfoButton(titleKey: "rag.chunkSize", descriptionKey: "rag.chunkSize.desc")
                            Spacer()
                            TextField("256", value: $chunkSize, formatter: NumberFormatter())
                                .keyboardType(.numberPad)
                                .frame(width: 70)
                                .multilineTextAlignment(.trailing)
                                .textFieldStyle(.roundedBorder)
                        }

                        HStack {
                            Text("rag.chunkOverlap")
                            SettingInfoButton(titleKey: "rag.chunkOverlap", descriptionKey: "rag.chunkOverlap.desc")
                            Spacer()
                            TextField("100", value: $chunkOverlap, formatter: NumberFormatter())
                                .keyboardType(.numberPad)
                                .frame(width: 70)
                                .multilineTextAlignment(.trailing)
                                .textFieldStyle(.roundedBorder)
                        }

                        HStack {
                            Text("rag.embeddingModel")
                            SettingInfoButton(titleKey: "rag.embeddingModel", descriptionKey: "rag.embeddingModel.desc")
                            Spacer()
                            Picker("", selection: $currentModel) {
                                ForEach(embeddingModels, id: \.self) { m in
                                    Text(String(describing: m)).tag(m)
                                }
                            }
                        }

                        HStack {
                            Text("rag.similarityMetric")
                            SettingInfoButton(titleKey: "rag.similarityMetric", descriptionKey: "rag.similarityMetric.desc")
                            Spacer()
                            Picker("", selection: $comparisonAlgorithm) {
                                ForEach(similarityMetrics, id: \.self) { metric in
                                    Text(String(describing: metric)).tag(metric)
                                }
                            }
                        }

                        HStack {
                            Text("rag.textSplitter")
                            SettingInfoButton(titleKey: "rag.textSplitter", descriptionKey: "rag.textSplitter.desc")
                            Spacer()
                            Picker("", selection: $chunkMethod) {
                                ForEach(textSplitters, id: \.self) { splitter in
                                    Text(String(describing: splitter)).tag(splitter)
                                }
                            }
                        }

                        HStack {
                            Text("rag.maxAnswers")
                            SettingInfoButton(titleKey: "rag.maxAnswers", descriptionKey: "rag.maxAnswers.desc")
                            Spacer()
                            TextField("3", value: $ragTop, formatter: NumberFormatter())
                                .keyboardType(.numberPad)
                                .frame(width: 70)
                                .multilineTextAlignment(.trailing)
                                .textFieldStyle(.roundedBorder)
                        }
                    }
                    .padding(.vertical, 4)
                }

                GroupBox(label: Text("rag.section.debug")) {
                    VStack(alignment: .leading, spacing: 10) {
                        Button {
                            dismissKeyboard()
                            Task {
                                isWorking = true
                                updateIndexComponents(currentModel: currentModel, comparisonAlgorithm: comparisonAlgorithm, chunkMethod: chunkMethod)
                                await BuildNewIndex(searchUrl: ragUrl.appendingPathComponent("docs"), chunkSize: chunkSize, chunkOverlap: chunkOverlap)
                                saveIndex(url: ragUrl, name: "RAG_index")
                                statusText = NSLocalizedString("rag.debug.loaded", comment: "")
                                isWorking = false
                            }
                        } label: {
                            Label("rag.debug.rebuildIndex", systemImage: "arrow.triangle.2.circlepath")
                        }
                        .disabled(isWorking)

                        Button {
                            dismissKeyboard()
                            Task {
                                isWorking = true
                                updateIndexComponents(currentModel: currentModel, comparisonAlgorithm: comparisonAlgorithm, chunkMethod: chunkMethod)
                                await loadExistingIndex(url: ragUrl, name: "RAG_index")
                                statusText = NSLocalizedString("rag.debug.loaded", comment: "")
                                isWorking = false
                            }
                        } label: {
                            Label("rag.debug.loadIndex", systemImage: "tray.and.arrow.down")
                        }
                        .disabled(isWorking)

                        HStack {
                            TextField("rag.debug.searchPlaceholder", text: $searchText)
                                .textFieldStyle(.roundedBorder)
                            Button {
                                dismissKeyboard()
                                Task {
                                    isWorking = true
                                    updateIndexComponents(currentModel: currentModel, comparisonAlgorithm: comparisonAlgorithm, chunkMethod: chunkMethod)
                                    await loadExistingIndex(url: ragUrl, name: "RAG_index")
                                    let results = await searchIndexWithQuery(query: searchText, top: ragTop) ?? []
                                    statusText = "\(results.count)"
                                    isWorking = false
                                }
                            } label: {
                                Image(systemName: "magnifyingglass")
                            }
                            .buttonStyle(.borderedProminent)
                            .disabled(isWorking || searchText.isEmpty)
                        }

                        if !statusText.isEmpty {
                            Text(statusText)
                                .font(.caption)
                                .foregroundColor(.secondary)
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
