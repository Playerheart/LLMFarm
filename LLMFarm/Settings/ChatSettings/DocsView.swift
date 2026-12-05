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
        VStack(spacing: 12) {
            Text(importStatus)
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .padding()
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
    @State private var addButtonIcon: String = "plus.circle.fill"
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
            addButtonIcon = "plus.circle.fill"
        }
    }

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

    private var localizedSectionTitle: String {
        let title = NSLocalizedString("docs.section.title", comment: "")
        return title == "docs.section.title" ? "Документы и логи для RAG" : title
    }

    private var localizedEmptyTitle: String {
        let title = NSLocalizedString("docs.empty.addFile", comment: "")
        return title == "docs.empty.addFile" ? "Добавить документ или лог" : title
    }

    var body: some View {
        GroupBox(label: HStack {
            Text(localizedSectionTitle)
            Spacer()
            Button {
                isImporting = true
            } label: {
                Label("rag.banner.addFile", systemImage: addButtonIcon)
                    .font(.subheadline)
            }
            .buttonStyle(.borderless)
        }) {
            VStack {
                if docsPreviews.isEmpty {
                    Spacer()
                    VStack(spacing: 12) {
                        Button {
                            isImporting = true
                        } label: {
                            Image(systemName: "doc.badge.plus")
                                .foregroundColor(.accentColor)
                                .font(.system(size: 42))
                        }
                        .buttonStyle(.borderless)
                        Text(localizedEmptyTitle)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                    Spacer()
                } else {
                    List(selection: $docSelection) {
                        ForEach(docsPreviews, id: \.self) { model in
                            ModelInfoItem(
                                modelIcon: model["icon"] ?? "doc.text",
                                file_name: model["file_name"] ?? "",
                                orig_file_name: model["file_name"] ?? "",
                                description: model["description"] ?? ""
                            )
                            .contextMenu {
                                Button(role: .destructive) {
                                    delete(at: model)
                                } label: {
                                    Label("docs.contextMenu.delete", systemImage: "trash")
                                }
                            }
                        }
                        .onDelete(perform: delete)
                        .listRowBackground(Color.clear)
                    }
                    .scrollContentBackground(.hidden)
                    #if os(macOS)
                    .listStyle(.sidebar)
                    #else
                    .listStyle(.plain)
                    #endif
                }
            }
            .frame(maxHeight: .infinity)
            .onAppear {
                docsPreviews = getFileListByExts(dir: dir, exts: targetExts) ?? []
            }
            .fileImporter(
                isPresented: $isImporting,
                allowedContentTypes: [.item],
                allowsMultipleSelection: false
            ) { result in
                Task {
                    do {
                        guard let selectedFile: URL = try result.get().first else { return }
                        isIndexUpdatePopoverPresented = true
                        importStatus = "Копирование \(selectedFile.lastPathComponent)…"

                        guard let localSandboxURL = importDocument(from: selectedFile) else {
                            isIndexUpdatePopoverPresented = false
                            return
                        }

                        addButtonIcon = "checkmark.circle.fill"
                        delayIconChange()
                        importStatus = "Индексация \(localSandboxURL.lastPathComponent)…"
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
                        isIndexUpdatePopoverPresented = false
                    } catch {
                        isIndexUpdatePopoverPresented = false
                        print("Unable to read file contents: \(error.localizedDescription)")
                    }
                }
            }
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
