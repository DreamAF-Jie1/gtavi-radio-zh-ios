import Foundation

/// C 视频回调 → Swift（必须是全局函数指针，不能是方法）
let gsVideoTrampolineSwift: gs_video_cb_t = { data, size, framesLost, _, _ in
    guard let data, size > 0 else { return }
    let buffer = Data(bytes: data, count: Int(size))
    StreamingVideoState.shared.push(buffer, framesLost: Int32(framesLost))
}
