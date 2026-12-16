import SwiftUI

struct RootView: View {
    @ObservedObject var model: GameModel
    @State private var showInstructions = false

    var body: some View {
        Group {
            if let error = model.error {
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("启动遇到问题").font(.headline)
                        Text(error).font(.footnote)
                        Text("重新打开寸游可重建游戏引擎。").font(.footnote)
                    }.padding()
                }
            } else if !model.ready {
                ProgressView("正在打开寸游")
            } else {
                switch model.state.screen {
                case 2: GameView(model: model).id(model.state.index)
                case 3: pause
                case 4: result
                default: library
                }
            }
        }
        .foregroundStyle(ArcadeStyle.paper)
        .sheet(isPresented: $showInstructions) { InstructionsView(card: model.card) }
    }

    private var library: some View {
        GeometryReader { geometry in
            let compact = geometry.size.width < 180
            let height = min(152, geometry.size.height * 0.57)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 5) {
                    Image(systemName: "square.grid.2x2.fill")
                        .font(.system(size: 11)).foregroundStyle(ArcadeStyle.gold)
                        .accessibilityHidden(true)
                    Text("寸游").font(.system(size: compact ? 15 : 17, weight: .bold))
                }
                .padding(.leading, compact ? 15 : 19)
                .frame(height: compact ? 26 : 32, alignment: .bottom)
                .padding(.bottom, 3)
                .accessibilityAddTraits(.isHeader)
                ScrollViewReader { scroll in
                    ScrollView {
                        LazyVStack(spacing: 7) {
                            ForEach(GameCard.all) { card in
                                Button { model.open(card.id) } label: {
                                    GamePoster(card: card, compact: compact)
                                        .frame(height: height)
                                }
                                .buttonStyle(PosterStyle())
                                .id(card.id)
                                .accessibilityLabel(card.title + "，" + card.subtitle)
                                .accessibilityHint("轻点开始游戏")
                                .accessibilityIdentifier("game-\(card.id)")
                            }
                        }
                        .padding(.horizontal, compact ? 4 : 6)
                        .padding(.bottom, 12)
                    }
                    .onAppear {
                        if model.state.index != 0 { scroll.scrollTo(model.state.index, anchor: .top) }
                    }
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height, alignment: .top)
        }
        .ignoresSafeArea()
    }

    private var pause: some View {
        ScrollView {
            VStack(spacing: 6) {
                HStack(spacing: 9) {
                    Image(model.card.artwork)
                        .resizable().scaledToFill().frame(width: 40, height: 40)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 1) {
                        Text("已暂停").font(.system(size: 18, weight: .bold))
                        Text(model.state.title).font(.caption2).foregroundStyle(ArcadeStyle.muted)
                    }.lineLimit(1).minimumScaleFactor(0.84)
                    Spacer(minLength: 0)
                }.padding(.horizontal, 5).padding(.bottom, 3)
                ActionButton("继续游戏", icon: "play.fill", prominent: true) { model.send("resume") }
                    .accessibilityIdentifier("resume")
                HStack(spacing: 5) {
                    ActionButton("玩法", icon: "questionmark.circle") { showInstructions = true }
                    ActionButton("选游戏", icon: "square.grid.2x2.fill") { model.send("leave") }
                        .accessibilityLabel("返回游戏库").accessibilityIdentifier("leave")
                }
                VStack(spacing: 0) {
                    Toggle("声音", isOn: Binding(get: { model.state.sound }, set: { model.send("settings", ["sound": $0]) }))
                        .frame(minHeight: 44)
                    Divider()
                    Toggle("触觉", isOn: Binding(get: { model.state.haptics }, set: { model.send("settings", ["haptics": $0]) }))
                        .frame(minHeight: 44)
                    if model.state.haptics {
                        Divider()
                        Button { model.send("settings", ["level": (model.state.level + 1) % 3]) } label: {
                            HStack {
                                Text("强度")
                                Spacer()
                                Text(["轻柔", "标准", "鲜明"][model.state.level])
                                    .foregroundStyle(ArcadeStyle.gold)
                                Image(systemName: "arrow.triangle.2.circlepath").font(.caption2)
                            }.frame(maxWidth: .infinity, minHeight: 44).contentShape(Rectangle())
                        }
                        .buttonStyle(.plain).accessibilityHint("轻点切换触觉强度")
                    }
                }
                .font(.system(size: 14, weight: .medium))
                .padding(.horizontal, 10)
                .background(ArcadeStyle.panel, in: RoundedRectangle(cornerRadius: 17, style: .continuous))
                .padding(.top, 4)
                if !model.state.record.isEmpty {
                    Text(model.state.record).font(.footnote).foregroundStyle(ArcadeStyle.gold)
                }
            }.padding(.horizontal, 6).padding(.vertical, 8)
        }
    }

    private var result: some View {
        ScrollView {
            VStack(spacing: 7) {
                Text(model.state.result).font(.system(.title2, design: .rounded, weight: .bold))
                    .foregroundStyle(ArcadeStyle.gold)
                Text(model.state.summary).font(.body).multilineTextAlignment(.center)
                if !model.state.record.isEmpty {
                    Text((model.state.newRecord ? "新纪录 · " : "") + model.state.record)
                        .font(.footnote).foregroundStyle(ArcadeStyle.muted)
                }
                ActionButton("再玩一局", icon: "arrow.clockwise", prominent: true) { model.send("replay") }
                    .padding(.top, 5)
                ActionButton("返回游戏库", icon: "square.grid.2x2.fill") { model.send("leave") }
            }.padding(.horizontal, 6).padding(.vertical, 10)
        }
    }
}

private struct GamePoster: View {
    let card: GameCard
    let compact: Bool

    var body: some View {
        GeometryReader { size in
            ZStack(alignment: .bottomLeading) {
                Image(card.artwork)
                    .resizable().scaledToFill()
                    .frame(width: size.size.width, height: size.size.height)
                    .clipped()
                LinearGradient(stops: [
                    .init(color: .clear, location: 0.23),
                    .init(color: .black.opacity(0.38), location: 0.55),
                    .init(color: .black.opacity(0.90), location: 1)
                ], startPoint: .top, endPoint: .bottom)
                HStack(alignment: .center, spacing: 4) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(card.title)
                            .font(.system(size: compact ? 17 : 20, weight: .bold, design: .rounded))
                            .foregroundStyle(ArcadeStyle.paper)
                        Text(card.subtitle)
                            .font(.system(size: compact ? 11.5 : 13, weight: .medium))
                            .foregroundStyle(ArcadeStyle.muted)
                    }
                    .lineLimit(1).minimumScaleFactor(0.82)
                    Spacer(minLength: 0)
                    Image(systemName: "play.fill")
                        .font(.system(size: compact ? 10 : 12, weight: .bold))
                        .foregroundStyle(.black).padding(.leading, 1)
                        .frame(width: compact ? 25 : 30, height: compact ? 25 : 30)
                        .background(ArcadeStyle.primary, in: Circle())
                }
                .padding(compact ? 10 : 13)
            }
            .clipShape(RoundedRectangle(cornerRadius: compact ? 18 : 22, style: .continuous))
            .contentShape(Rectangle())
        }
    }
}

private struct PosterStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.78 : 1)
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.964 : 1)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.13), value: configuration.isPressed)
    }
}

struct InstructionsView: View {
    let card: GameCard
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(card.title).font(.headline).foregroundStyle(ArcadeStyle.gold)
                ForEach(card.instructions, id: \.self) { Text($0).font(.body).fixedSize(horizontal: false, vertical: true) }
                ActionButton("知道了", icon: "checkmark", prominent: true) { dismiss() }
            }.padding(.horizontal, 8).padding(.bottom, 14)
        }
    }
}

struct ActionButton: View {
    let title: String
    let icon: String
    var prominent = false
    let action: () -> Void

    init(_ title: String, icon: String, prominent: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.prominent = prominent
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: icon).font(.system(size: 12, weight: .semibold))
                Text(title).font(.system(size: prominent ? 15 : 13, weight: .semibold))
                    .lineLimit(1).minimumScaleFactor(0.82)
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .foregroundStyle(prominent ? .black : ArcadeStyle.paper)
            .background {
                if prominent { Capsule().fill(ArcadeStyle.primary) }
                else { Capsule().fill(ArcadeStyle.panel) }
            }
            .contentShape(Rectangle())
        }.buttonStyle(.plain)
    }
}
