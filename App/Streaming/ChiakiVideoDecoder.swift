import AVFoundation
import CoreMedia
import Foundation
import UIKit

/// 把 chiaki 送来的 Annex-B 码流转成 CMSampleBuffer，喂给 AVSampleBufferDisplayLayer
final class ChiakiVideoDecoder {
    let layer = AVSampleBufferDisplayLayer()

    private var formatDescription: CMVideoFormatDescription?
    private var sps: Data?
    private var pps: Data?
    private var vps: Data?
    var isHEVC = false
    /// 1080p60 → 60fps 时间基
    private var fps: Int32 = 60
    private var frameIndex: Int64 = 0
    private(set) var frameCount: Int64 = 0

    init() {
        layer.videoGravity = .resizeAspect
        layer.backgroundColor = UIColor.black.cgColor
    }

    /// 处理一帧编码数据（Annex-B，IDR 帧内含 SPS/PPS）
    func push(_ data: Data, framesLost: Int32 = 0) {
        let nalus = Self.splitAnnexB(data)
        guard !nalus.isEmpty else { return }

        for nalu in nalus {
            guard let first = nalu.first else { continue }
            let type = first & 0x1F
            if type == 7 { sps = nalu }
            else if type == 8 { pps = nalu }
            else if type == 32 { vps = nalu }
            else if type == 33 { sps = nalu; isHEVC = true }
            else if type == 34 { pps = nalu }
        }

        if let s = sps, let p = pps {
            let newFormat = isHEVC
                ? Self.makeHEVCFormat(vps: vps, sps: s, pps: p)
                : Self.makeFormat(sps: s, pps: p)
            if let newFormat, formatDescription == nil {
                formatDescription = newFormat
                layer.flush()
            }
        }
        guard let fd = formatDescription else { return }

        // chiaki 会单独回调一次 SPS/PPS（profile.header），那种包不含 VCL NAL，不能送显示层
        let hasSlice = nalus.contains { nalu in
            guard let h = nalu.first else { return false }
            let type = h & 0x1F
            return type == 1 || type == 5
        }
        guard hasSlice else { return }

        // Annex-B → AVCC（4 字节长度前缀）
        var avcc = Data(capacity: data.count + nalus.count * 4)
        for nalu in nalus {
            var len = UInt32(nalu.count).bigEndian
            withUnsafeBytes(of: &len) { avcc.append(contentsOf: $0) }
            avcc.append(nalu)
        }

        var block: CMBlockBuffer?
        let status = CMBlockBufferCreateWithMemoryBlock(
            allocator: kCFAllocatorDefault,
            memoryBlock: nil,
            blockLength: avcc.count,
            blockAllocator: kCFAllocatorDefault,
            customBlockSource: nil,
            offsetToData: 0,
            dataLength: avcc.count,
            flags: 0,
            blockBufferOut: &block
        )
        guard status == kCMBlockBufferNoErr, let block else { return }
        avcc.withUnsafeBytes { raw in
            _ = CMBlockBufferReplaceDataBytes(
                with: raw.baseAddress!, blockBuffer: block,
                offsetIntoDestination: 0, dataLength: avcc.count
            )
        }

        var sampleBuffer: CMSampleBuffer?
        // 无 PTS 可用：用主机时钟 + DisplayImmediately，避免等待排程
        var timing = CMSampleTimingInfo(
            duration: CMTime(value: 1, timescale: fps),
            presentationTimeStamp: CMClockGetTime(CMClockGetHostTimeClock()),
            decodeTimeStamp: .invalid
        )
        var size = avcc.count
        let created = CMSampleBufferCreateReady(
            allocator: kCFAllocatorDefault,
            dataBuffer: block,
            formatDescription: fd,
            sampleCount: 1,
            sampleTimingEntryCount: 1,
            sampleTimingArray: &timing,
            sampleSizeEntryCount: 1,
            sampleSizeArray: &size,
            sampleBufferOut: &sampleBuffer
        )
        guard created == noErr, let sb = sampleBuffer else { return }
        if let attachments = CMSampleBufferGetSampleAttachmentsArray(sb, createIfNecessary: true),
           CFArrayGetCount(attachments) > 0 {
            let dict = unsafeBitCast(CFArrayGetValueAtIndex(attachments, 0), to: CFMutableDictionary.self)
            CFDictionarySetValue(dict,
                                 Unmanaged.passUnretained(kCMSampleAttachmentKey_DisplayImmediately).toOpaque(),
                                 Unmanaged.passUnretained(kCFBooleanTrue).toOpaque())
        }

        frameIndex += 1
        frameCount += 1
        if layer.status == .failed {
            layer.flush()
        }
        layer.enqueue(sb)
    }

    func reset() {
        formatDescription = nil
        sps = nil
        pps = nil
        frameIndex = 0
        layer.flush()
    }

    // MARK: - helpers

    private static func splitAnnexB(_ data: Data) -> [Data] {
        var out: [Data] = []
        var i = data.startIndex
        var start: Data.Index?
        while i < data.endIndex {
            if i + 3 < data.endIndex,
               data[i] == 0, data[i + 1] == 0, data[i + 2] == 0, data[i + 3] == 1 {
                if let s = start, s < i {
                    out.append(data.subdata(in: s..<i))
                }
                i += 4
                start = i
                continue
            }
            i += 1
        }
        if let s = start, s < data.endIndex {
            out.append(data.subdata(in: s..<data.endIndex))
        }
        return out.filter { !$0.isEmpty }
    }

    private static func makeHEVCFormat(vps: Data?, sps: Data, pps: Data) -> CMVideoFormatDescription? {
        var sets: [Data] = []
        if let vps { sets.append(vps) }
        sets.append(sps)
        sets.append(pps)
        var pointers: [UnsafePointer<UInt8>] = []
        var sizes: [Int] = []
        var storage: [Data] = sets
        for i in 0..<storage.count {
            storage[i].withUnsafeBytes { raw in
                if let base = raw.bindMemory(to: UInt8.self).baseAddress {
                    pointers.append(base)
                    sizes.append(storage[i].count)
                }
            }
        }
        var fd: CMVideoFormatDescription?
        _ = CMVideoFormatDescriptionCreateFromHEVCParameterSets(
            allocator: kCFAllocatorDefault,
            parameterSetCount: pointers.count,
            parameterSetPointers: pointers,
            parameterSetSizes: sizes,
            nalUnitHeaderLength: 4,
            extensions: nil,
            formatDescriptionOut: &fd)
        return fd
    }

    private static func makeFormat(sps: Data, pps: Data) -> CMVideoFormatDescription? {
        var fd: CMVideoFormatDescription?
        sps.withUnsafeBytes { spsPtr in
            pps.withUnsafeBytes { ppsPtr in
                let pointers: [UnsafePointer<UInt8>] = [
                    spsPtr.bindMemory(to: UInt8.self).baseAddress!,
                    ppsPtr.bindMemory(to: UInt8.self).baseAddress!,
                ]
                let sizes: [Int] = [sps.count, pps.count]
                _ = CMVideoFormatDescriptionCreateFromH264ParameterSets(
                    allocator: kCFAllocatorDefault,
                    parameterSetCount: 2,
                    parameterSetPointers: pointers,
                    parameterSetSizes: sizes,
                    nalUnitHeaderLength: 4,
                    formatDescriptionOut: &fd
                )
            }
        }
        return fd
    }
}
