import SwiftUI

struct GameCard: Identifiable {
    let id: Int
    let title: String
    let subtitle: String
    let artwork: String
    let instructions: [String]

    var isBoard: Bool { id == 7 || id == 8 }
    var isShot: Bool { id == 0 || id == 4 }

    static let all: [GameCard] = [
        GameCard(id: 0, title: "绒面台球", subtitle: "六球清台", artwork: "cover_pool", instructions: [
            "轻点台面调整瞄准方向，转动表冠精调。",
            "点力度设置推杆力量，再点出杆。也可在台面反向拖动出杆。",
            "打进六颗彩球，白球落袋加罚一杆。"
        ]),
        GameCard(id: 1, title: "碎星巡航", subtitle: "三段小行星带", artwork: "cover_space", instructions: [
            "按住底部控制条开火，左右滑动移动飞船。",
            "飞船相对手指移动，手指可以留在画面外。",
            "清空三段航线，避开撞击，护盾共有三格。"
        ]),
        GameCard(id: 2, title: "气垫对决", subtitle: "五分制人机赛", artwork: "cover_hockey", instructions: [
            "在底部控制条滑动球槌，也能直接拖动场地。",
            "球槌相对手指移动，快速挥动可以大力击球。",
            "将球打进上方球门，先得五分获胜。"
        ]),
        GameCard(id: 3, title: "黄铜弹珠", subtitle: "三球挑战", artwork: "cover_pin", instructions: [
            "轻点底部挡板按钮发球。",
            "按住抬起双挡板，松手落下。",
            "三颗弹珠累计得分，撞柱每次得五十分。"
        ]),
        GameCard(id: 4, title: "袖珍果岭", subtitle: "四洞推杆赛", artwork: "cover_golf", instructions: [
            "点球场调整方向，表冠精调瞄准。",
            "点力度调节力量，再点推杆。也能反向拖动推杆。",
            "打完四洞，沙坑减速，箭头表示坡向。"
        ]),
        GameCard(id: 5, title: "木盒 2048", subtitle: "经典数字滑块", artwork: "cover_tiles", instructions: [
            "在棋盘或底部控制条上下左右滑动。",
            "相同数字合成双倍数字，合到 2048 获胜。",
            "满盘且无路可走时结束。原作 Gabriele Cirulli。"
        ]),
        GameCard(id: 6, title: "灰港行动", subtitle: "第一人称仓库拆包战", artwork: "cover_harbor", instructions: [
            "在画面滑动转向，轻点射击，原地按住连发。表冠微调方向。",
            "点前进持续走，再点停步。画面左下角按住拖动，可以横移和后退。",
            "点换弹补充弹匣。靠近包点后，按住拆包直到进度完成。",
            "先赢两回合获胜。点左上角暂停，抬腕返回后手动继续。"
        ]),
        GameCard(id: 7, title: "枫木五子棋", subtitle: "十一道棋盘 · 黑先", artwork: "cover_gomoku", instructions: [
            "轻点大致位置，按住慢拖。点放大可查看局部棋盘，再点全盘返回。",
            "松手保留预选，表冠逐格微调，点落子确认。",
            "你执黑，横竖或斜向连成五子获胜。悔棋会撤回双方最近一轮。"
        ]),
        GameCard(id: 8, title: "翻面黑白棋", subtitle: "八乘八翻子对弈", artwork: "cover_reversi", instructions: [
            "亮点表示可落子。点选后慢拖，点放大可查看局部棋盘。",
            "松手保留预选，表冠切换合法点，点落子确认。",
            "夹住对方的棋子会翻面。无棋可下时自动让行，双方无路时棋子多者获胜。"
        ]),
        GameCard(id: 9, title: "珐琅打砖块", subtitle: "三座砖阵 · 三颗球", artwork: "cover_breakout", instructions: [
            "轻点底部控制条发球，左右拖动接球。",
            "也能转动表冠移动托板，托板边缘会改变反弹角度。",
            "用三颗球打穿三座砖阵。"
        ])
    ]
}

enum ArcadeStyle {
    static let gold = Color(red: 0.96, green: 0.82, blue: 0.60)
    static let paper = Color(red: 1, green: 0.98, blue: 0.94)
    static let muted = Color(red: 0.83, green: 0.81, blue: 0.77)
    static let panel = Color(red: 0.155, green: 0.16, blue: 0.18)
    static let primary = LinearGradient(
        colors: [Color(red: 1, green: 0.9, blue: 0.72), Color(red: 0.91, green: 0.76, blue: 0.51)],
        startPoint: .top, endPoint: .bottom
    )
}
