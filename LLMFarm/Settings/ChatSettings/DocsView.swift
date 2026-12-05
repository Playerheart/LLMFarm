//
//  LLMFarm/Settings/ChatSettings/DocsView.swift
//  LLMFarm
//

import SwiftUI
import UniformTypeIdentifiers
import SimilaritySearchKit
import SimilaritySearchKitDistilbert
import SimilaritySearchKitMiniLMAll
import SimilaritySearchKitMiniLMMultiQA

struct indexUpdatePopoverContent: View {
    @Binding var importStatus: String
    var body: some View {
        VStack {
            Text(importStatus).padding()
            ThreeDots()
        }
    }
}

struct DocsView: View {

    public var dir: String
    @State var searchText: String = ""
    @State var docsPreviews: [Dictionary<String, String>]
    @State var docSelection: String?
    @State private var isImporting: Bool = false
    @State private var addButtonIcon: String = "plus.app"
    @State private var isIndexUpdatePopoverPresented: Bool = false
    @State private var importStatus = ""

    var ragUrl: URL
    @State var ragDir: String
    @Binding private var chunkSize: Int
    @Binding private var chunkOverlap: Int
    @Binding private var currentModel: EmbeddingModelType
    @Binding private var comparisonAlgorithm: SimilarityMetricType
    @Binding private var chunkMethod: TextSplitterType

    var targetExts = [".pdf", ".txt", ".md", ".log", ".csv", ".json", ".swift", ".py", ".yml", ".yaml"]

    init(docsDir: String,
         ragDir: String,
         chunkSize: Binding<Int>,
         chunkOverlap: Binding<Int>,
         currentModel: Binding<EmbeddingModelType>,
         comparisonAlgorithm: Binding<SimilarityMetricType>,
         chunkMethod: Binding<TextSplitterType>) {
        self.dir = docsDir
        self._docsPreviews = State(initialValue: getFileListByExts(dir: dir, exts: targetExts) ?? [])
        self.ragDir = ragDir
        self.ragUrl = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first?.appendingPathComponent(ragDir) ?? URL(fileURLWithPath: "")
        self._chunkSize = chunkSize
        self._chunkOverlap = chunkOverlap
        self._currentModel = currentModel
        self._comparisonAlgorithm = comparisonAlgorithm
        self._chunkMethod = chunkMethod
    }

    func delete(at offsets: IndexSet) {
        let fileToDelete = offsets.map { self.docsPreviews[$0] }
        _ = removeFile(fileToDelete, dest: dir)
        docsPreviews = getFileListByExts(dir: dir, exts: targetExts) ?? []
        let fname = fileToDelete.first?["file_name"]
        Task {
            await removeFileFromIndex(fileName: fname, ragURL: ragUrl)
        }
    }

    func delete(at elem: Dictionary<String, String>) {
        _ = removeFile([elem], dest: dir)
        self.docsPreviews.removeAll(where: { $0 == elem })
        let fname = elem["file_name"]
        docsPreviews = getFileListByExts(dir: dir, exts: targetExts) ?? []
        Task {
            await removeFileFromIndex(fileName: fname, ragURL: ragUrl)
        }
    }

    private func delayIconChange() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            addButtonIcon = "plus.app"
        }
    }

    /// Импортирует любой текстовый/лог-файл (включая файлы без расширения)
    /// в песочницу чата, при необходимости добавляя `.txt` для корректной индексации.
    private func importDocument(from selectedFile: URL) -> URL? {
        let hasAccess = selectedFile.startAccessingSecurityScopedResource()
        defer {
            if hasAccess {
                selectedFile.stopAccessingSecurityScopedResource()
            }
        }
        guard let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return nil
        }
        let destinationDir = documentsPath.appendingPathComponent(dir)
        try? FileManager.default.createDirectory(at: destinationDir, withIntermediateDirectories: true)

        var targetName = selectedFile.lastPathComponent
        let ext = selectedFile.pathExtension.lowercased()
        if ext.isEmpty || !targetExts.contains("." + ext) {
            targetName += ".txt"
        }

        let destinationFile = destinationDir.appendingPathComponent(targetName)
        do {
            if FileManager.default.fileExists(atPath: destinationFile.path) {
                try FileManager.default.removeItem(at: destinationFile)
            }
            try FileManager.default.copyItem(at: selectedFile, to: destinationFile)
            return destinationFile
        } catch {
            print("DocsView import error: \(error.localizedDescription)")
            return nil
        }
    }

    var body: some View {
        GroupBox(label: Text("docs.section.title")) {
            HStack {
                Spacer()
                Button {
                    isImporting.toggle()
                } label: {
                    Image(systemName: addButtonIcon)
                        .font(.title2)
                }
                .buttonStyle(.borderless)
                .frame(alignment: .trailing)
                .padding([.top, .trailing])
                .fileImporter(
                    isPresented: $isImporting,
                    allowedContentTypes: [.item],
                    allowsMultipleSelection: false
                ) { result in
                    Task {
                        do {
                            guard let selectedFile: URL = try result.get().first else { return }
                            isIndexUpdatePopoverPresented = true
                            importStatus = String(
                                format: NSLocalizedString("docs.import.copying", comment: ""),
                                selectedFile.lastPathComponent
                            )

                            guard let localSandboxURL = importDocument(from: selectedFile) else {
                                isIndexUpdatePopoverPresented = false
                                return
                            }

                            addButtonIcon = "checkmark"
                            delayIconChange()
                            importStatus = String(
                                format: NSLocalizedString("docs.import.addingToIndex", comment: ""),
                                localSandboxURL.lastPathComponent
                            )
                            docsPreviews = getFileListByExts(dir: dir, exts: targetExts) ?? []
                            await addFileToIndex(
                                fileURL: localSandboxURL,
                                ragURL: ragUrl,
                                currentModel: currentModel,
                                comparisonAlgorithm: comparisonAlgorithm,
                                chunkMethod: chunkMethod,
                                customChunkSize: chunkSize,
                                customChunkOverlap: chunkOverlap
                            )
                            importStatus = String(
                                format: NSLocalizedString("docs.import.done", comment: ""),
                                localSandboxURL.lastPathComponent
                            )
                            isIndexUpdatePopoverPresented = false
                        } catch {
                            isIndexUpdatePopoverPresented = false
                            print("Unable to read file contents: \(error.localizedDescription)")
                        }
                    }
                }
            }
            VStack {
                List(selection: $docSelection) {
                    ForEach(docsPreviews, id: \.self) { model in
                        ModelInfoItem(
                            modelIcon: model["icon"] ?? "doc.text",
                            file_name: model["file_name"] ?? "",
                            orig_file_name: model["file_name"] ?? "",
                            description: model["description"] ?? ""
                        )
                        .contextMenu {
                            Button {
                                delete(at: model)
                            } label: {
                                Text("docs.contextMenu.delete")
                            }
                        }
                    }
                    .onDelete(perform: delete)
                    .listRowBackground(Color.gray.opacity(0))
                }
                .scrollContentBackground(.hidden)
                .onAppear {
                    docsPreviews = getFileListByExts(dir: dir, exts: targetExts) ?? []
                }
                #if os(macOS)
                .listStyle(.sidebar)
                #else
                .listStyle(InsetListStyle())
                #endif

                if docsPreviews.isEmpty {
                    VStack(spacing: 8) {
                        Button {
                            isImporting.toggle()
                        } label: {
                            Image(systemName: "plus.square.dashed")
                                .foregroundColor(.secondary)
                                .font(.system(size: 40))
                        }
                        .buttonStyle(.borderless)
                        .controlSize(.large)
                        Text("docs.empty.addFile")
                            .font(.title3)
                            .frame(maxWidth: .infinity)
                    }
                    .opacity(0.5)
                    .frame(maxWidth: .infinity, alignment: .center)
                }
            }
            .frame(maxHeight: .infinity)
        }
        .sheet(isPresented: $isIndexUpdatePopoverPresented) {
            indexUpdatePopoverContent(importStatus: $importStatus)
                .presentationDetents([.height(200)])
        }
        .onChange(of: dir) { newDir in
            docsPreviews = getFileListByExts(dir: newDir, exts: targetExts) ?? []
        }
    }
}
