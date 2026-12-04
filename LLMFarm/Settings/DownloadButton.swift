import SwiftUI
import Foundation

final class FileDownloadManager: NSObject, ObservableObject {

    static let shared = FileDownloadManager()

    enum Status: Equatable {
        case idle
        case downloading
        case downloaded
        case failed(String)
    }

    @Published private(set) var progressByKey: [String: Double] = [:]
    @Published private(set) var statusByKey: [String: Status] = [:]

    private let lock = NSLock()
    private var session: URLSession!
    private var downloadTasks: [Int: String] = [:]
    private var destinations: [String: URL] = [:]
    private var completions: [String: (URL) -> Void] = [:]
    private var tasksByKey: [String: URLSessionDownloadTask] = [:]

    private override init() {
        super.init()
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 60
        config.timeoutIntervalForResource = 3600
        config.waitsForConnectivity = true
        self.session = URLSession(configuration: config, delegate: self, delegateQueue: nil)
    }

    func start(url: URL, destination: URL, key: String, onComplete: ((URL) -> Void)? = nil) {
        lock.lock()
        if tasksByKey[key] != nil {
            lock.unlock()
            return
        }
        destinations[key] = destination
        completions[key] = onComplete

        let task = session.downloadTask(with: url)
        tasksByKey[key] = task
        downloadTasks[task.taskIdentifier] = key
        lock.unlock()

        DispatchQueue.main.async {
            self.progressByKey[key] = 0.0
            self.statusByKey[key] = .downloading
        }
        task.resume()
    }

    func cancel(key: String) {
        lock.lock()
        let task = tasksByKey.removeValue(forKey: key)
        destinations.removeValue(forKey: key)
        completions.removeValue(forKey: key)
        if let taskId = task?.taskIdentifier {
            downloadTasks.removeValue(forKey: taskId)
        }
        lock.unlock()

        task?.cancel()

        DispatchQueue.main.async {
            self.statusByKey[key] = .idle
            self.progressByKey[key] = 0.0
        }
    }

    func status(for key: String) -> Status { statusByKey[key] ?? .idle }
    func progress(for key: String) -> Double { progressByKey[key] ?? 0.0 }
}

extension FileDownloadManager: URLSessionDownloadDelegate {

    func urlSession(_ session: URLSession,
                    downloadTask: URLSessionDownloadTask,
                    didWriteData bytesWritten: Int64,
                    totalBytesWritten: Int64,
                    totalBytesExpectedToWrite: Int64) {
        lock.lock()
        let key = downloadTasks[downloadTask.taskIdentifier]
        lock.unlock()

        guard let key = key, totalBytesExpectedToWrite > 0 else { return }
        let p = Double(totalBytesWritten) / Double(totalBytesExpectedToWrite)
        DispatchQueue.main.async {
            self.progressByKey[key] = min(max(p, 0.0), 1.0)
        }
    }

    func urlSession(_ session: URLSession,
                    downloadTask: URLSessionDownloadTask,
                    didFinishDownloadingTo location: URL) {
        lock.lock()
        let key = downloadTasks[downloadTask.taskIdentifier]
        let destination = key.flatMap { destinations[$0] }
        let completion = key.flatMap { completions[$0] }
        lock.unlock()

        guard let key = key, let destination = destination else { return }

        let attributes = try? FileManager.default.attributesOfItem(atPath: location.path)
        let size = (attributes?[.size] as? NSNumber)?.int64Value ?? 0
        let minModelSize: Int64 = 1_000_000

        if size < minModelSize {
            let text = (try? String(contentsOf: location, encoding: .utf8)) ?? "<binary data>"
            let preview = String(text.prefix(200))
            let errText = String(
                format: NSLocalizedString("download.error.corrupted", comment: ""),
                size,
                preview
            )
            DispatchQueue.main.async {
                self.statusByKey[key] = .failed(errText)
                self.progressByKey[key] = 0.0
            }
            return
        }

        do {
            let parentDir = destination.deletingLastPathComponent()
            if !FileManager.default.fileExists(atPath: parentDir.path) {
                try FileManager.default.createDirectory(at: parentDir, withIntermediateDirectories: true)
            }
            if FileManager.default.fileExists(atPath: destination.path) {
                try FileManager.default.removeItem(at: destination)
            }
            try FileManager.default.copyItem(at: location, to: destination)

            DispatchQueue.main.async {
                self.progressByKey[key] = 1.0
                self.statusByKey[key] = .downloaded
                completion?(destination)
            }
        } catch {
            DispatchQueue.main.async {
                self.statusByKey[key] = .failed(error.localizedDescription)
            }
        }
    }

    func urlSession(_ session: URLSession,
                    task: URLSessionTask,
                    didCompleteWithError error: Error?) {
        lock.lock()
        let key = downloadTasks.removeValue(forKey: task.taskIdentifier)
        if let key = key {
            tasksByKey.removeValue(forKey: key)
            destinations.removeValue(forKey: key)
            completions.removeValue(forKey: key)
        }
        lock.unlock()

        guard let key = key else { return }
        if let error = error {
            DispatchQueue.main.async {
                if (error as NSError).code != NSURLErrorCancelled {
                    self.statusByKey[key] = .failed(error.localizedDescription)
                }
            }
        }
    }
}

struct DownloadButton: View {

    @Binding var modelName: String
    @Binding var modelUrl: String
    @Binding var filename: String
    @Binding var status: String

    @ObservedObject private var manager = FileDownloadManager.shared

    @State private var showQwen3Warning: Bool = false
    @State private var showExitWarning: Bool = false
    @State private var errorMessage: String? = nil

    private var fileKey: String { filename }

    private var isQwen3: Bool {
        let lowerFile = filename.lowercased()
        let lowerName = modelName.lowercased()
        return lowerFile.contains("qwen3") || lowerName.contains("qwen3")
    }

    private func startDownload() {
        status = "downloading"
        guard let url = URL(string: modelUrl) else {
            status = "download"
            errorMessage = String(format: NSLocalizedString("download.error.invalidURL", comment: ""), modelUrl)
            return
        }
        let fileURL = getFileURLFormPathStr(dir: "models", filename: filename)
        manager.start(url: url, destination: fileURL, key: fileKey) { _ in
            status = "downloaded"
        }
    }

    var body: some View {
        VStack {
            switch status {
            case "download":
                Button(action: {
                    if isQwen3 {
                        showQwen3Warning = true
                    } else {
                        showExitWarning = true
                    }
                }) {
                    Image(systemName: "icloud.and.arrow.down")
                }
                .buttonStyle(.borderless)

            case "downloading":
                Button(action: {
                    manager.cancel(key: fileKey)
                    status = "download"
                }) {
                    HStack {
                        Image(systemName: "stop.circle.fill")
                        Text("\(Int(manager.progress(for: fileKey) * 100))%")
                            .padding(.trailing, -20)
                            .monospacedDigit()
                    }
                }
                .buttonStyle(.borderless)

            case "downloaded":
                Image(systemName: "checkmark.circle.fill")

            default:
                Text("download.status.unknown")
            }
        }
        .onAppear {
            if manager.status(for: fileKey) == .downloading {
                status = "downloading"
            }
        }
        .alert("download.qwen3.title", isPresented: $showQwen3Warning) {
            Button("download.qwen3.button.no", role: .cancel) { }
            Button("download.qwen3.button.continue") {
                showExitWarning = true
            }
        } message: {
            Text("download.qwen3.message")
        }
        .alert("download.exit.title", isPresented: $showExitWarning) {
            Button("download.exit.button.cancel", role: .cancel) { }
            Button("download.exit.button.start") {
                startDownload()
            }
        } message: {
            Text("download.exit.message")
        }
        .alert("download.error.title", isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button("download.error.button.ok", role: .cancel) {
                errorMessage = nil
            }
        } message: {
            Text(errorMessage ?? "")
        }
        .onChange(of: manager.status(for: fileKey)) { newStatus in
            switch newStatus {
            case .downloaded:
                status = "downloaded"
            case .failed(let msg):
                errorMessage = msg
                status = "download"
            case .idle:
                if status == "downloading" { status = "download" }
            case .downloading:
                status = "downloading"
            }
        }
    }
}
