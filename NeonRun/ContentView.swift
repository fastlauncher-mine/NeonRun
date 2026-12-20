import SwiftUI
import SpriteKit
import Combine

struct ContentView: View {
    @State private var score = 0
    @State private var best = UserDefaults.standard.integer(forKey: "neonrun.best")
    @State private var isRunning = false
    @State private var isGameOver = false
    @State private var game = NeonScene(size: CGSize(width: 390, height: 700))

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.015, green: 0.015, blue: 0.07), Color(red: 0.07, green: 0.015, blue: 0.16), .black], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            VStack(spacing: 0) {
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 1) {
                        Text("NEON").font(.system(size: 27, weight: .black, design: .rounded)).tracking(4).foregroundStyle(.white)
                        Text("ASCENT").font(.system(size: 11, weight: .heavy)).tracking(5).foregroundStyle(.cyan)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("BEST").font(.system(size: 9, weight: .bold)).tracking(2).foregroundStyle(.white.opacity(0.5))
                        Text("\(best)").font(.system(size: 22, weight: .black, design: .rounded)).foregroundStyle(.white)
                    }
                }
                .padding(.horizontal, 24).padding(.top, 14)
                HStack {
                    Label("\(score)", systemImage: "arrow.up").font(.system(size: 17, weight: .black, design: .rounded)).foregroundStyle(.cyan)
                    Spacer()
                    Text(isRunning ? "CLIMB!" : (isGameOver ? "GAME OVER" : "VERTICAL PLATFORMER"))
                        .font(.system(size: 10, weight: .heavy)).tracking(1.7)
                        .foregroundStyle(isGameOver ? .pink : .white.opacity(0.65))
                }
                .padding(.horizontal, 26).padding(.top, 14).padding(.bottom, 8)
                SpriteView(scene: game)
                    .ignoresSafeArea(edges: .bottom)
                    .overlay {
                        if !isRunning {
                            VStack(spacing: 12) {
                                Image(systemName: isGameOver ? "arrow.counterclockwise" : "figure跳")
                                    .font(.system(size: 34, weight: .black)).foregroundStyle(.cyan).shadow(color: .cyan, radius: 14)
                                Text(isGameOver ? "TRY AGAIN?" : "CLIMB THE NEON TOWER")
                                    .font(.system(size: 18, weight: .black, design: .rounded)).tracking(1).foregroundStyle(.white)
                                Text(isGameOver ? "Height: \(score)  •  Tap to restart" : "Tap to jump  •  Hold left or right to move")
                                    .font(.system(size: 12, weight: .medium)).foregroundStyle(.white.opacity(0.65))
                                    .multilineTextAlignment(.center)
                            }
                            .padding(24).background(.black.opacity(0.68), in: RoundedRectangle(cornerRadius: 20))
                            .overlay(RoundedRectangle(cornerRadius: 20).stroke(.cyan.opacity(0.55), lineWidth: 1))
                            .padding(.horizontal, 28).allowsHitTesting(false)
                        }
                    }
                    .onReceive(game.scorePublisher) { score = $0 }
                    .onReceive(game.gameOverPublisher) {
                        isRunning = false
                        isGameOver = true
                        if score > best {
                            best = score
                            UserDefaults.standard.set(score, forKey: "neonrun.best")
                        }
                    }
                    .onReceive(game.startedPublisher) { isRunning = true; isGameOver = false }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        if !isRunning {
                            score = 0
                            game.start()
                        } else {
                            game.jump()
                        }
                    }
                Text("TAP TO JUMP  •  HOLD SIDES TO STEER")
                    .font(.system(size: 9, weight: .bold)).tracking(1.4)
                    .foregroundStyle(.white.opacity(0.4)).padding(.bottom, 14)
            }
        }
        .statusBarHidden()
    }
}

final class NeonScene: SKScene, SKPhysicsContactDelegate {
    let scorePublisher = NotificationCenter.default.publisher(for: .neonScore).map { $0.object as? Int ?? 0 }.eraseToAnyPublisher()
    let gameOverPublisher = NotificationCenter.default.publisher(for: .neonGameOver).map { _ in () }.eraseToAnyPublisher()
    let startedPublisher = NotificationCenter.default.publisher(for: .neonStarted).map { _ in () }.eraseToAnyPublisher()

    private let player = SKNode()
    private let cameraNode = SKCameraNode()
    private var running = false
    private var grounded = false
    private var moveDirection: CGFloat = 0
    private var highestY: CGFloat = 100
    private var nextPlatformY: CGFloat = 100
    private var lastScore = -1
    private let playerCategory: UInt32 = 1
    private let platformCategory: UInt32 = 2
    private let hazardCategory: UInt32 = 4

    override func didMove(to view: SKView) {
        scaleMode = .resizeFill
        backgroundColor = SKColor(red: 0.018, green: 0.012, blue: 0.075, alpha: 1)
        physicsWorld.gravity = CGVector(dx: 0, dy: -13)
        physicsWorld.contactDelegate = self
        camera = cameraNode
        addChild(cameraNode)
        drawStars()
        makePlayer()
        resetPlatforms()
    }

    private func drawStars() {
        for _ in 0..<70 {
            let star = SKShapeNode(rectOf: CGSize(width: 2, height: 2))
            star.fillColor = .cyan.withAlphaComponent(CGFloat.random(in: 0.12...0.65))
            star.strokeColor = .clear
            star.position = CGPoint(x: CGFloat.random(in: 8...max(9, size.width - 8)), y: CGFloat.random(in: 0...size.height * 3))
            star.zPosition = -5
            addChild(star)
        }
    }

    private func makePlayer() {
        let pixels = [
            "00111100",
            "01111110",
            "11011011",
            "11111111",
            "01111110",
            "00111100",
            "00100100",
            "01100110"
        ]
        let unit: CGFloat = 5
        for (row, line) in pixels.enumerated() {
            for (col, bit) in line.enumerated() where bit == "1" {
                let pixel = SKShapeNode(rectOf: CGSize(width: unit - 0.5, height: unit - 0.5))
                pixel.fillColor = (row == 2 && (col == 2 || col == 5)) ? .white : SKColor(red: 0.0, green: 0.88, blue: 1, alpha: 1)
                pixel.strokeColor = .clear
                pixel.position = CGPoint(x: (CGFloat(col) - 3.5) * unit, y: (3.5 - CGFloat(row)) * unit)
                pixel.glowWidth = 2
                player.addChild(pixel)
            }
        }
        player.position = CGPoint(x: size.width / 2, y: 145)
        player.zPosition = 10
        player.physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: 35, height: 42))
        player.physicsBody?.allowsRotation = false
        player.physicsBody?.linearDamping = 0
        player.physicsBody?.friction = 0
        player.physicsBody?.restitution = 0
        player.physicsBody?.categoryBitMask = playerCategory
        player.physicsBody?.collisionBitMask = platformCategory
        player.physicsBody?.contactTestBitMask = platformCategory | hazardCategory
        addChild(player)
    }

    private func resetPlatforms() {
        enumerateChildNodes(withName: "platform") { node, _ in node.removeFromParent() }
        makePlatform(x: size.width / 2, y: 100, width: 120)
        nextPlatformY = 100
        for index in 1...9 {
            nextPlatformY += 92
            let x = CGFloat.random(in: 45...max(46, size.width - 45))
            makePlatform(x: x, y: nextPlatformY, width: CGFloat.random(in: 76...112))
        }
    }

    private func makePlatform(x: CGFloat, y: CGFloat, width: CGFloat) {
        let platform = SKNode()
        platform.name = "platform"
        let base = SKShapeNode(rectOf: CGSize(width: width, height: 13), cornerRadius: 5)
        base.fillColor = SKColor(red: 0.35, green: 0.08, blue: 0.75, alpha: 1)
        base.strokeColor = .cyan
        base.lineWidth = 1.5
        base.glowWidth = 8
        platform.addChild(base)
        let highlight = SKShapeNode(rectOf: CGSize(width: width - 12, height: 2), cornerRadius: 1)
        highlight.fillColor = .white.withAlphaComponent(0.7)
        highlight.strokeColor = .clear
        highlight.position = CGPoint(x: 0, y: 4)
        platform.addChild(highlight)
        platform.position = CGPoint(x: x, y: y)
        platform.physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: width, height: 13))
        platform.physicsBody?.isDynamic = false
        platform.physicsBody?.friction = 0
        platform.physicsBody?.categoryBitMask = platformCategory
        platform.physicsBody?.collisionBitMask = playerCategory
        platform.physicsBody?.contactTestBitMask = playerCategory
        platform.zPosition = 2
        addChild(platform)
    }

    func start() {
        removeAllActions()
        running = true
        grounded = false
        moveDirection = 0
        highestY = 145
        lastScore = -1
        player.position = CGPoint(x: size.width / 2, y: 145)
        player.physicsBody?.velocity = .zero
        player.physicsBody?.isDynamic = true
        cameraNode.position = CGPoint(x: size.width / 2, y: size.height / 2)
        resetPlatforms()
        NotificationCenter.default.post(name: .neonScore, object: 0)
        NotificationCenter.default.post(name: .neonStarted, object: nil)
    }

    func jump() {
        guard running else { return }
        if grounded {
            player.physicsBody?.velocity.dy = 0
            player.physicsBody?.applyImpulse(CGVector(dx: 0, dy: 370))
            grounded = false
        }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard running, let touch = touches.first else { return }
        let x = touch.location(in: self).x
        if x < size.width * 0.34 { moveDirection = -1 }
        else if x > size.width * 0.66 { moveDirection = 1 }
        else { jump() }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard running, let touch = touches.first else { return }
        let x = touch.location(in: self).x
        moveDirection = x < size.width * 0.4 ? -1 : (x > size.width * 0.6 ? 1 : 0)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) { moveDirection = 0 }
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) { moveDirection = 0 }

    override func update(_ currentTime: TimeInterval) {
        guard running else { return }
        player.physicsBody?.velocity.dx = moveDirection * 250
        if player.position.x < -15 { player.position.x = size.width + 15 }
        if player.position.x > size.width + 15 { player.position.x = -15 }

        if player.position.y > highestY {
            highestY = player.position.y
            let value = max(0, Int((highestY - 145) / 10))
            if value != lastScore {
                lastScore = value
                NotificationCenter.default.post(name: .neonScore, object: value)
            }
        }

        let targetY = max(size.height / 2, player.position.y + size.height * 0.18)
        if targetY > cameraNode.position.y {
            cameraNode.position.y += (targetY - cameraNode.position.y) * 0.12
        }

        while nextPlatformY < cameraNode.position.y + size.height {
            nextPlatformY += CGFloat.random(in: 82...108)
            let x = CGFloat.random(in: 45...max(46, size.width - 45))
            makePlatform(x: x, y: nextPlatformY, width: CGFloat.random(in: 72...108))
        }

        enumerateChildNodes(withName: "platform") { node, _ in
            if node.position.y < self.cameraNode.position.y - self.size.height { node.removeFromParent() }
        }

        if player.position.y < cameraNode.position.y - size.height * 0.62 {
            endGame()
        }
    }

    func didBegin(_ contact: SKPhysicsContact) {
        guard running else { return }
        let a = contact.bodyA.categoryBitMask
        let b = contact.bodyB.categoryBitMask
        if (a == playerCategory && b == platformCategory) || (b == playerCategory && a == platformCategory) {
            if (player.physicsBody?.velocity.dy ?? 0) <= 0 { grounded = true }
        } else if (a == playerCategory && b == hazardCategory) || (b == playerCategory && a == hazardCategory) {
            endGame()
        }
    }

    private func endGame() {
        guard running else { return }
        running = false
        player.physicsBody?.velocity = .zero
        player.physicsBody?.isDynamic = false
        NotificationCenter.default.post(name: .neonGameOver, object: nil)
    }
}

private extension Notification.Name {
    static let neonScore = Notification.Name("neonrun.score")
    static let neonGameOver = Notification.Name("neonrun.gameover")
    static let neonStarted = Notification.Name("neonrun.started")
}
