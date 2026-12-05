//
//  LLMFarm/Lib/ModelPresetDetector.swift
//  LLMFarm
//

import Foundation
import Darwin

struct DetectedModelPreset {
    let familyName: String
    let templateName: String
    let promptFormat: String
    let reversePrompt: String
    let skipTokens: String
    let addBosToken: Bool
    let addEosToken: Bool
    let parseSpecialTokens: Bool
    let autoChatTemplate: Bool
    let temp: Float
    let topK: Int32
    let topP: Float
    let minP: Float
    let repeatPenalty: Float
    let repeatLastN: Int32
    let mirostat: Int32
    let recommendedContext: Int32
    let kvCacheType: String
}

enum ModelPresetDetector {

    /// Определяет длину контекста строго по физической RAM устройства:
    /// 12 ГБ и выше (с учётом погрешности отчёта ядра > 10.5 ГБ) -> 8192,
    /// 8 ГБ и ниже -> 4096.
    static func deviceContextLength() -> Int32 {
        let physicalGB = Double(ProcessInfo.processInfo.physicalMemory) / (1024.0 * 1024.0 * 1024.0)
        return physicalGB >= 10.5 ? 8192 : 4096
    }

    /// Автоматически определяет оптимальные параметры для выбранного файла модели,
    /// настроенные на максимально точные, связные ответы без выдумывания и зацикливания.
    static func detect(from fileName: String) -> DetectedModelPreset {
        let lower = fileName.lowercased()
        let deviceCtx = deviceContextLength()

        if lower.contains("qwen3") || lower.contains("qwen-3") {
            return DetectedModelPreset(
                familyName: "Qwen 3",
                templateName: "ChatML",
                promptFormat: "\n<|im_start|>user\n{{prompt}}<|im_end|>\n<|im_start|>assistant\n",
                reversePrompt: "<|im_end|>",
                skipTokens: "<|im_start|>",
                addBosToken: false,
                addEosToken: false,
                parseSpecialTokens: true,
                autoChatTemplate: true,
                temp: 0.45,
                topK: 20,
                topP: 0.85,
                minP: 0.08,
                repeatPenalty: 1.08,
                repeatLastN: 64,
                mirostat: 0,
                recommendedContext: deviceCtx,
                kvCacheType: "Q8_0"
            )
        }

        if lower.contains("qwen2") || lower.contains("qwen-2") || lower.contains("qwen") {
            return DetectedModelPreset(
                familyName: "Qwen 2.5",
                templateName: "ChatML",
                promptFormat: "\n<|im_start|>user\n{{prompt}}<|im_end|>\n<|im_start|>assistant\n",
                reversePrompt: "<|im_end|>",
                skipTokens: "<|im_start|>",
                addBosToken: false,
                addEosToken: false,
                parseSpecialTokens: true,
                autoChatTemplate: true,
                temp: 0.45,
                topK: 30,
                topP: 0.85,
                minP: 0.08,
                repeatPenalty: 1.08,
                repeatLastN: 64,
                mirostat: 0,
                recommendedContext: deviceCtx,
                kvCacheType: "Q8_0"
            )
        }

        if lower.contains("deepseek") {
            return DetectedModelPreset(
                familyName: "DeepSeek R1",
                templateName: "ChatML",
                promptFormat: "<|User|>{{prompt}}<|Assistant|>",
                reversePrompt: "<|end_of_sentence|>",
                skipTokens: "<|begin_of_sentence|>",
                addBosToken: true,
                addEosToken: false,
                parseSpecialTokens: true,
                autoChatTemplate: true,
                temp: 0.5,
                topK: 30,
                topP: 0.9,
                minP: 0.06,
                repeatPenalty: 1.05,
                repeatLastN: 64,
                mirostat: 0,
                recommendedContext: deviceCtx,
                kvCacheType: "Q8_0"
            )
        }

        if lower.contains("llama-3") || lower.contains("llama3") || lower.contains("llama-4") || lower.contains("llama4") {
            return DetectedModelPreset(
                familyName: "Llama 3",
                templateName: "LLaMa3 Instruct",
                promptFormat: "<|begin_of_text|><|start_header_id|>user<|end_header_id|>\n\n{{prompt}}<|eot_id|><|start_header_id|>assistant<|end_header_id|>\n\n",
                reversePrompt: "<|eot_id|>",
                skipTokens: "<|begin_of_text|>",
                addBosToken: false,
                addEosToken: false,
                parseSpecialTokens: true,
                autoChatTemplate: true,
                temp: 0.45,
                topK: 30,
                topP: 0.85,
                minP: 0.08,
                repeatPenalty: 1.08,
                repeatLastN: 64,
                mirostat: 0,
                recommendedContext: deviceCtx,
                kvCacheType: "Q8_0"
            )
        }

        if lower.contains("gemma") {
            return DetectedModelPreset(
                familyName: "Gemma",
                templateName: "Gemma 2",
                promptFormat: "<start_of_turn>user\n{{prompt}}<end_of_turn>\n<start_of_turn>model\n",
                reversePrompt: "<end_of_turn>",
                skipTokens: "<end_of_turn>",
                addBosToken: true,
                addEosToken: false,
                parseSpecialTokens: true,
                autoChatTemplate: true,
                temp: 0.45,
                topK: 30,
                topP: 0.85,
                minP: 0.08,
                repeatPenalty: 1.05,
                repeatLastN: 64,
                mirostat: 0,
                recommendedContext: deviceCtx,
                kvCacheType: "Q8_0"
            )
        }

        if lower.contains("phi-3") || lower.contains("phi3") || lower.contains("phi-4") || lower.contains("phi4") {
            return DetectedModelPreset(
                familyName: "Phi Instruct",
                templateName: "Custom",
                promptFormat: "<|user|>\n{{prompt}}<|end|>\n<|assistant|>\n",
                reversePrompt: "<|end|>",
                skipTokens: "<|endoftext|>",
                addBosToken: false,
                addEosToken: false,
                parseSpecialTokens: true,
                autoChatTemplate: true,
                temp: 0.4,
                topK: 30,
                topP: 0.85,
                minP: 0.08,
                repeatPenalty: 1.08,
                repeatLastN: 64,
                mirostat: 0,
                recommendedContext: deviceCtx,
                kvCacheType: "Q8_0"
            )
        }

        if lower.contains("mistral") || lower.contains("openhermes") || lower.contains("saiga") {
            let isChatML = lower.contains("openhermes") || lower.contains("saiga")
            return DetectedModelPreset(
                familyName: isChatML ? "ChatML" : "Mistral Instruct",
                templateName: isChatML ? "ChatML" : "Custom",
                promptFormat: isChatML
                    ? "\n<|im_start|>user\n{{prompt}}<|im_end|>\n<|im_start|>assistant\n"
                    : "[INST] {{prompt}} [/INST]",
                reversePrompt: isChatML ? "<|im_end|>" : "</s>",
                skipTokens: isChatML ? "<|im_start|>" : "<s>",
                addBosToken: !isChatML,
                addEosToken: false,
                parseSpecialTokens: true,
                autoChatTemplate: true,
                temp: 0.45,
                topK: 30,
                topP: 0.85,
                minP: 0.08,
                repeatPenalty: 1.08,
                repeatLastN: 64,
                mirostat: 0,
                recommendedContext: deviceCtx,
                kvCacheType: "Q8_0"
            )
        }

        return DetectedModelPreset(
            familyName: "Auto GGUF",
            templateName: "Custom",
            promptFormat: "{{prompt}}",
            reversePrompt: "",
            skipTokens: "",
            addBosToken: true,
            addEosToken: false,
            parseSpecialTokens: true,
            autoChatTemplate: true,
            temp: 0.45,
            topK: 30,
            topP: 0.85,
            minP: 0.08,
            repeatPenalty: 1.08,
            repeatLastN: 64,
            mirostat: 0,
            recommendedContext: deviceCtx,
            kvCacheType: "Q8_0"
        )
    }
}
