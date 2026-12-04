import Foundation
import Darwin

enum MemoryMonitor {
    /// Возвращает реальный объём доступной приложению оперативной памяти (в байтах)
    /// с учётом Increased Memory Limit на iOS.
    static func availableMemoryBytes() -> UInt64 {
        #if os(iOS)
        return UInt64(os_proc_available_memory())
        #else
        return ProcessInfo.processInfo.physicalMemory
        #endif
    }

    /// Возвращает доступную память в мегабайтах для отображения в UI или проверки перед загрузкой GGUF
    static func availableMemoryMB() -> Int {
        return Int(availableMemoryBytes() / (1024 * 1024))
    }

    /// Проверяет, поместится ли модель заданного размера (в байтах) в память с запасом под KV-кэш
    static func canSafelyLoadModel(fileSizeBytes: UInt64, contextOverheadBytes: UInt64 = 384 * 1024 * 1024) -> Bool {
        let available = availableMemoryBytes()
        return available > (fileSizeBytes + contextOverheadBytes)
    }
}
