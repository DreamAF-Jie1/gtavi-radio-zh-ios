import Foundation
import GameController
import UIKit

/// 把手柄输入转成 chiaki 的按键位图并发送
final class GamepadInput {
    static let shared = GamepadInput()

    private var timer: Timer?
    /// 双击 Options 触发 PS 键（iOS 不暴露 PS 键，只能替代）
    private var lastOptionsPress: TimeInterval = 0
    private var lastHomePress: TimeInterval = 0
    private var psPulseUntil: TimeInterval = 0
    var doubleOptionsForPS = true
    private var observers: [NSObjectProtocol] = []
    private(set) var connectedName = ""

    private init() {}

    func start() {
        stop()
        for name in [Notification.Name.GCControllerDidConnect, .GCControllerDidDisconnect] {
            observers.append(NotificationCenter.default.addObserver(
                forName: name, object: nil, queue: .main
            ) { [weak self] _ in
                self?.refreshConnected()
            })
        }
        refreshConnected()
        // 60Hz 轮询发送
        timer = Timer.scheduledTimer(withTimeInterval: 1.0 / 60.0, repeats: true) { _ in
            self.sendCurrentState()
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        for o in observers { NotificationCenter.default.removeObserver(o) }
        observers.removeAll()
        connectedName = ""
    }

    private func refreshConnected() {
        let controllers = GCController.controllers()
        connectedName = controllers.first?.vendorName ?? ""
        for c in controllers {
            c.playerIndex = .index1
            if c.extendedGamepad == nil { continue }
            c.extendedGamepad?.valueChangedHandler = { [weak self] _, _ in
                self?.sendCurrentState()
            }
            // iOS 若暴露 Home(PS) 键，支持"双击 PS"触发
            if let home = c.physicalInputProfile.buttons[GCInputButtonHome] {
                home.pressedChangedHandler = { [weak self] _, _, pressed in
                    guard let self, pressed else { return }
                    let now = ProcessInfo.processInfo.systemUptime
                    if now - self.lastHomePress < 0.4 {
                        self.psPulseUntil = now + 0.15
                    }
                    self.lastHomePress = now
                }
            }
        }
    }

    private func sendCurrentState() {
        guard let pad = GCController.controllers().first?.extendedGamepad else { return }
        var buttons: UInt32 = 0
        // chiaki 按键位：CROSS=0 MOON=1 BOX=2 PYRAMID=3 ←×○△
        if pad.buttonA.isPressed { buttons |= 1 << 0 }   // ✕
        if pad.buttonB.isPressed { buttons |= 1 << 1 }   // ○
        if pad.buttonX.isPressed { buttons |= 1 << 2 }   // □
        if pad.buttonY.isPressed { buttons |= 1 << 3 }   // △
        if pad.dpad.left.isPressed { buttons |= 1 << 4 }
        if pad.dpad.right.isPressed { buttons |= 1 << 5 }
        if pad.dpad.up.isPressed { buttons |= 1 << 6 }
        if pad.dpad.down.isPressed { buttons |= 1 << 7 }
        if pad.leftShoulder.isPressed { buttons |= 1 << 8 }
        if pad.rightShoulder.isPressed { buttons |= 1 << 9 }
        if pad.leftThumbstickButton?.isPressed == true { buttons |= 1 << 10 }
        if pad.rightThumbstickButton?.isPressed == true { buttons |= 1 << 11 }
        if pad.buttonMenu.isPressed {
            buttons |= 1 << 12      // Options
            let now = ProcessInfo.processInfo.systemUptime
            if doubleOptionsForPS, now - lastOptionsPress < 0.35 {
                psPulseUntil = now + 0.15   // 发 150ms 的 PS 脉冲
            }
            lastOptionsPress = now
        }
        if ProcessInfo.processInfo.systemUptime < psPulseUntil {
            buttons |= 1 << 15      // PS
        }
        if pad.buttonOptions?.isPressed == true { buttons |= 1 << 13 } // Share

        func axis(_ v: Float) -> Int16 {
            Int16(max(-1.0, min(1.0, v)) * 32767)
        }
        let lx = axis(pad.leftThumbstick.xAxis.value)
        // PS5 的 Y 轴方向与 iOS GameController 相反，需要取反
        let ly = axis(-pad.leftThumbstick.yAxis.value)
        let rx = axis(pad.rightThumbstick.xAxis.value)
        let ry = axis(-pad.rightThumbstick.yAxis.value)
        let l2 = UInt8(max(0, min(255, Int(pad.leftTrigger.value * 255))))
        let r2 = UInt8(max(0, min(255, Int(pad.rightTrigger.value * 255))))

        gs_chiaki_send_controller(buttons, lx, ly, rx, ry, l2, r2)
    }
}
