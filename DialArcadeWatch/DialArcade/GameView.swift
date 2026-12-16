import SwiftUI

struct GameView: View {
    @ObservedObject var model: GameModel
    @State private var power = 0.42
    @State private var showPower = false
    @State private var zoomed = false
    @State private var crown = 0.0
    @FocusState private var arenaFocused: Bool

    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 2) {
                header(compact: geometry.size.width < 180)
                GameArena(model: model, zoomed: zoomed) { arenaFocused = true }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .focusable()
                    .focused($arenaFocused)
                    .digitalCrownRotation($crown, from: -100000, through: 100000, by: 1,
                                          sensitivity: .low, isContinuous: true, isHapticFeedbackEnabled: false)
                    .onChange(of: crown) { old, value in
                        let gain = model.card.isBoard ? 8.0 : model.state.index == 6 ? 7.0 : 5.0
                        model.send("crown", ["delta": (value - old) * gain])
                    }
                controls
            }
            .padding(.horizontal, geometry.size.width < 180 ? 3 : 6)
            .padding(.top, geometry.size.width < 180 ? 0 : 4)
            .padding(.bottom, 6)
            .frame(width: geometry.size.width, height: geometry.size.height)
            .background(.black)
        }
        .ignoresSafeArea()
        .onAppear { arenaFocused = true }
        .sheet(isPresented: $showPower) { PowerView(power: $power, title: model.state.index == 0 ? "出杆力度" : "推杆力度") }
        .onChange(of: showPower) { _, shown in if !shown { arenaFocused = true } }
    }

    private func header(compact: Bool) -> some View {
        HStack(spacing: 0) {
            Button { model.send("pause") } label: {
                Image(systemName: "pause.fill").font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(ArcadeStyle.paper)
                    .frame(width: 31, height: 31)
                    .background(ArcadeStyle.panel, in: Circle())
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain).accessibilityLabel("暂停游戏").accessibilityIdentifier("pause")
            VStack(alignment: .leading, spacing: 2) {
                Text(model.state.title)
                    .font(.system(size: compact ? 12 : 14, weight: .bold))
                    .padding(.trailing, compact ? 46 : 56)
                    .foregroundStyle(ArcadeStyle.paper)
                Text(headerStatus)
                    .font(.system(size: compact ? 11 : 12, weight: .medium, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(ArcadeStyle.gold)
            }
            .lineLimit(1).minimumScaleFactor(0.75)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 4)
        }.frame(height: 44)
    }

    private var headerStatus: String {
        if model.state.index == 6 {
            return "生命 \(model.state.health)  弹 \(model.state.ammo)  \(model.state.remaining)秒"
        }
        return model.state.status
    }

    @ViewBuilder private var controls: some View {
        if model.card.isBoard {
            HStack(spacing: 4) {
                compactButton("悔棋", icon: "arrow.uturn.backward", id: "undo") { model.send("undo") }
                    .disabled(!model.state.canUndo)
                compactButton(zoomed ? "全盘" : "放大", icon: zoomed ? "minus.magnifyingglass" : "plus.magnifyingglass", id: "zoom") { zoomed.toggle() }
                Button { model.send("commit") } label: {
                    VStack(spacing: 1) {
                        Text(model.state.thinking ? "思考中" : "落子").font(.system(size: 13, weight: .semibold))
                        if !model.state.coordinate.isEmpty { Text(model.state.coordinate).font(.system(size: 11, weight: .medium, design: .monospaced)) }
                    }
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .foregroundStyle(model.state.valid ? .black : ArcadeStyle.paper.opacity(0.5))
                    .background {
                        if model.state.valid { Capsule().fill(ArcadeStyle.primary) }
                        else { Capsule().fill(ArcadeStyle.panel) }
                    }
                }
                .buttonStyle(.plain).disabled(!model.state.valid)
                .accessibilityLabel("落子 " + model.state.coordinate).accessibilityIdentifier("commit")
            }.frame(height: 44)
        } else if model.card.isShot {
            HStack(spacing: 4) {
                Button { showPower = true } label: {
                    VStack(spacing: 1) {
                        Text("力度").font(.system(size: 11))
                        Text(power, format: .percent.precision(.fractionLength(0))).font(.system(size: 15, weight: .bold, design: .rounded)).monospacedDigit()
                            .foregroundStyle(ArcadeStyle.gold)
                    }.frame(maxWidth: .infinity, minHeight: 44)
                        .background(ArcadeStyle.panel, in: Capsule())
                }.buttonStyle(.plain).accessibilityIdentifier("power")
                ActionButton(model.state.index == 0 ? "出杆" : "推杆", icon: "arrow.up.right", prominent: true) {
                    model.send("shoot", ["power": power])
                }.disabled(model.state.moving).opacity(model.state.moving ? 0.55 : 1).accessibilityIdentifier("shoot")
            }.frame(height: 44)
        } else if model.state.index == 6 {
            HStack(spacing: 4) {
                compactButton(model.state.autoWalk ? "停步" : "前进", icon: model.state.autoWalk ? "stop.fill" : "figure.walk", id: "walk") { model.send("walk") }
                if model.state.canUse {
                    ControlPad(model: model, title: "按住拆包", mode: .use)
                        .overlay(alignment: .bottom) { ProgressView(value: model.state.useRatio).tint(ArcadeStyle.gold).padding(.horizontal, 6) }
                }
                compactButton(model.state.reload > 0 ? "换弹中" : "换弹", icon: "arrow.clockwise", id: "reload") { model.send("reload") }
                    .disabled(model.state.reload > 0)
            }.frame(height: 44)
        } else {
            ControlPad(model: model, title: padTitle, mode: .pad).frame(height: 44)
        }
    }

    private var padTitle: String {
        switch model.state.index {
        case 1: return "按住开火 · 滑动飞行"
        case 2: return "滑动控制球槌"
        case 3: return "按住挡板 · 轻点发球"
        case 5: return "上下左右滑动"
        default: return "左右接球 · 轻点发球"
        }
    }

    private func compactButton(_ title: String, icon: String, id: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 2) {
                Image(systemName: icon).font(.system(size: 13, weight: .medium))
                Text(title).font(.system(size: 11, weight: .medium)).lineLimit(1).minimumScaleFactor(0.85)
            }.frame(minWidth: 44, maxWidth: .infinity, minHeight: 44)
                .background(ArcadeStyle.panel, in: RoundedRectangle(cornerRadius: 17, style: .continuous))
        }.buttonStyle(.plain).accessibilityLabel(title).accessibilityIdentifier(id)
    }
}

private struct PowerView: View {
    @Binding var power: Double
    let title: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 5) {
            Text(title).font(.headline)
            Text(power, format: .percent.precision(.fractionLength(0)))
                .font(.system(.title, design: .rounded, weight: .medium)).monospacedDigit()
            Slider(value: $power, in: 0.08...1, step: 0.01)
                .accessibilityLabel(title).frame(minHeight: 44)
            ActionButton("完成", icon: "checkmark", prominent: true) { dismiss() }
        }.padding(.horizontal, 8)
    }
}

private struct GameArena: View {
    @ObservedObject var model: GameModel
    let zoomed: Bool
    let focus: () -> Void
    @State private var touching = false
    @State private var walking = false
    @State private var heldCrop: [Double]?
    @GestureState private var gestureActive = false

    private var viewport: [Double] {
        if let heldCrop { return heldCrop }
        let crop = model.state.crop
        guard zoomed, model.card.isBoard else { return crop }
        let n = model.state.index == 7 ? 11 : 8
        let cell = model.state.selected < 0 ? n * n / 2 : model.state.selected
        let spacing = 204.0 / Double(model.state.index == 7 ? 10 : 8)
        let offset = model.state.index == 7 ? 0.0 : 0.5
        let centerX = 78 + (Double(cell % n) + offset) * spacing
        let centerY = 78 + (Double(cell / n) + offset) * spacing
        let width = crop[2] / 1.75
        let height = crop[3] / 1.75
        return [max(crop[0], min(crop[0] + crop[2] - width, centerX - width / 2)),
                max(crop[1], min(crop[1] + crop[3] - height, centerY - height / 2)), width, height]
    }

    var body: some View {
        GeometryReader { geometry in
            let crop = viewport
            let scale = min(geometry.size.width / crop[2], geometry.size.height / crop[3])
            let width = crop[2] * scale
            let height = crop[3] * scale
            ZStack {
                Color.black
                if let image = model.image {
                    Image(decorative: image, scale: 2)
                        .resizable().interpolation(.medium)
                        .frame(width: model.state.crop[2] * scale, height: model.state.crop[3] * scale)
                        .offset(x: (model.state.crop[0] + model.state.crop[2] / 2 - crop[0] - crop[2] / 2) * scale,
                                y: (model.state.crop[1] + model.state.crop[3] / 2 - crop[1] - crop[3] / 2) * scale)
                } else { ProgressView() }
            }
            .frame(width: width, height: height).clipped()
            .clipShape(RoundedRectangle(cornerRadius: zoomed ? 8 : 4, style: .continuous))
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0).updating($gestureActive) { _, active, _ in active = true }
                .onChanged { value in
                    if !touching {
                        focus()
                        heldCrop = crop
                        touching = true
                        walking = model.state.index == 6 && value.startLocation.x < width * 0.30 && value.startLocation.y > height * 0.65
                        if model.state.index == 6 {
                            model.send(walking ? "walkBegin" : "lookBegin")
                        } else {
                            var start = point(value.startLocation, crop: crop, width: width, height: height)
                            start["zoomed"] = zoomed
                            model.send("down", start)
                        }
                    }
                    if model.state.index == 6 {
                        model.send(walking ? "walkMove" : "lookMove", ["dx": value.translation.width, "dy": value.translation.height])
                    } else {
                        model.send("move", point(value.location, crop: crop, width: width, height: height))
                    }
                }
                .onEnded { value in
                    if model.state.index == 6 {
                        model.send(walking ? "walkEnd" : "lookEnd", ["dx": value.translation.width, "dy": value.translation.height])
                    } else {
                        model.send("up", point(value.location, crop: crop, width: width, height: height))
                    }
                    touching = false
                    heldCrop = nil
                })
            .onChange(of: gestureActive) { _, active in
                if !active {
                    Task { @MainActor in
                        await Task.yield()
                        if touching { model.send("cancel"); touching = false; heldCrop = nil }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(model.state.title + "游戏区域")
        .accessibilityValue(model.state.status)
        .accessibilityIdentifier("arena")
        .accessibilityAdjustableAction { direction in
            model.send("crown", ["delta": direction == .increment ? 8 : -8])
        }
        .onDisappear { if touching { model.send("cancel") } }
    }

    private func point(_ point: CGPoint, crop: [Double], width: Double, height: Double) -> [String: Any] {
        ["x": crop[0] + point.x / max(1, width) * crop[2],
         "y": crop[1] + point.y / max(1, height) * crop[3]]
    }
}

private struct ControlPad: View {
    enum Mode { case pad, use }
    @ObservedObject var model: GameModel
    let title: String
    let mode: Mode
    @State private var touching = false
    @GestureState private var gestureActive = false

    var body: some View {
        GeometryReader { geometry in
            Text(title).font(.system(size: 12, weight: .semibold, design: .rounded))
                .lineLimit(1).minimumScaleFactor(0.78)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .foregroundStyle(mode == .use ? .black : ArcadeStyle.paper)
                .background {
                    if mode == .use { Capsule().fill(ArcadeStyle.primary) }
                    else { Capsule().fill(touching ? ArcadeStyle.panel.opacity(0.6) : ArcadeStyle.panel) }
                }
                .contentShape(Rectangle())
                .gesture(DragGesture(minimumDistance: 0).updating($gestureActive) { _, active, _ in active = true }
                    .onChanged { value in
                        if !touching { touching = true; model.send(mode == .use ? "useBegin" : "padBegin") }
                        if mode == .pad {
                            model.send("padMove", ["dx": value.translation.width * 1.55, "dy": value.translation.height * 1.55])
                        } else if value.location.x < -12 || value.location.x > geometry.size.width + 12 || value.location.y < -15 || value.location.y > geometry.size.height + 15 {
                            model.send("useEnd"); touching = false
                        }
                    }
                    .onEnded { value in
                        if touching {
                            model.send(mode == .use ? "useEnd" : "padEnd", ["dx": value.translation.width * 1.55, "dy": value.translation.height * 1.55])
                        }
                        touching = false
                    })
                .onChange(of: gestureActive) { _, active in
                    if !active {
                        Task { @MainActor in
                            await Task.yield()
                            if touching { model.send("cancel"); touching = false }
                        }
                    }
                }
        }
        .frame(minHeight: 44)
        .accessibilityLabel(title).accessibilityIdentifier(mode == .use ? "defuse" : "control-pad")
        .onDisappear { if touching { model.send("cancel") } }
    }
}
