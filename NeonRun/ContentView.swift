import SwiftUI
import SpriteKit
import Combine

struct ContentView: View {
    @State private var score = 0
    @State private var best = UserDefaults.standard.integer(forKey: "neonrun.best")
    @State private var isGameOver = false
    @State private var isRunning = false
    @State private var game = NeonScene(size: CGSize(width: 390, height: 700))

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.025, green: 0.02, blue: 0.10), Color(red: 0.08, green: 0.025, blue: 0.18), .black], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("NEON").font(.system(size: 28, weight: .black, design: .rounded)).tracking(4).foregroundStyle(.white)
                        Text("RUN").font(.system(size: 15, weight: .heavy, design: .rounded)).tracking(8).foregroundStyle(Color.cyan)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 3) {
                        Text("BEST").font(.system(size: 10, weight: .bold)).tracking(2).foregroundStyle(.white.opacity(0.55))
                        Text("\(best)").font(.system(size: 23, weight: .black, design: .rounded)).foregroundStyle(.white)
                    }
                }
                .padding(.horizontal, 26).padding(.top, 18)

                HStack {
                    Label("\(score)", systemImage: "sparkle").font(.system(size: 18, weight: .bold, design: .rounded)).foregroundStyle(.cyan)
                    Spacer()
                    Text(isRunning ? "RUNNING" : (isGameOver ? "GAME OVER" : "READY?"))
                        .font(.system(size: 11, weight: .heavy)).tracking(2)
                        .foregroundStyle(isGameOver ? .pink : .white.opacity(0.65))
                }
                .padding(.horizontal, 28).padding(.top, 22)

                SpriteView(scene: game)
                    .ignoresSafeArea(edges: .bottom)
                    .overlay {
                        if !isRunning {
                            VStack(spacing: 12) {
                                Image(systemName: isGameOver ? "bolt.slash.fill" : "bolt.fill")
                                    .font(.system(size: 34, weight: .black))
                                    .foregroundStyle(.cyan)
                                    .shadow(color: .cyan, radius: 16)
                                Text(isGameOver ? "NICE TRY!" : "READY TO RUN?")
                                    .font(.system(size: 22, weight: .black, design: .rounded))
                                    .tracking(2).foregroundStyle(.white)
                                Text(isGameOver ? "Your score: \(score)" : "Tap the screen to jump over blocks")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundStyle(.white.opacity(0.65))
                            }
                            .padding(28)
                            .background(.black.opacity(0.55), in: RoundedRectangle(cornerRadius: 22))
                            .overlay(RoundedRectangle(cornerRadius: 22).stroke(.cyan.opacity(0.5), lineWidth: 1))
                            .allowsHitTesting(false)
                        }
                    }
                    .onReceive(game.scorePublisher) { value in
                        score = value
                    }
                    .onReceive(game.gameOverPublisher) {
                        isRunning = false
                        isGameOver = true
                        if score > best {
                            best = score
                            UserDefaults.standard.set(score, forKey: "neonrun.best")
                        }
                    }
                    .onReceive(game.startedPublisher) {
                        isRunning = true
                        isGameOver = false
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        if !isRunning {
                            score = 0
                            game.start()
                        } else {
                            game.jump()
                        }
                    }

                Text("TAP TO JUMP  •  AVOID THE GLOWING BLOCKS")
                    .font(.system(size: 9, weight: .bold)).tracking(1.6)
                    .foregroundStyle(.white.opacity(0.38))
                    .padding(.bottom, 18)
            }
        }
        .statusBarHidden()
    }
}

final class NeonScene: SKScene, SKPhysicsContactDelegate {
    let scorePublisher = NotificationCenter.default.publisher(for: .neonScore).map { $0.object as? Int ?? 0 }.eraseToAnyPublisher()
    let gameOverPublisher = NotificationCenter.default.publisher(for: .neonGameOver).map { _ in () }.eraseToAnyPublisher()
    let startedPublisher = NotificationCenter.default.publisher(for: .neonStarted).map { _ in () }.eraseToAnyPublisher()

    private let player = SKShapeNode(rectOf: CGSize(width: 38, height: 48), cornerRadius: 9)
    private var ground: CGFloat = 110
    private var running = false
    private var jumping = false
    private var score = 0
    private var lastSpawn: TimeInterval = 0
    private var lastScoreTime: TimeInterval = 0

    override func didMove(to view: SKView) {
        scaleMode = .resizeFill
        backgroundColor = SKColor(red: 0.025, green: 0.015, blue: 0.09, alpha: 1)
        physicsWorld.gravity = CGVector(dx: 0, dy: -16)
        physicsWorld.contactDelegate = self
        drawWorld()
        setupPlayer()
    }

    private func drawWorld() {
        for i in 0..<18 {
            let star = SKShapeNode(circleOfRadius: CGFloat.random(in: 1...2))
            star.fillColor = .cyan.withAlphaComponent(CGFloat.random(in: 0.15...0.6))
            star.strokeColor = .clear
            star.position = CGPoint(x: CGFloat(i) * size.width / 17, y: CGFloat.random(in: 180...size.height))
            addChild(star)
        }
        let floor = SKShapeNode(rectOf: CGSize(width: size.width + 20, height: 4))
        floor.fillColor = .cyan
        floor.strokeColor = .clear
        floor.glowWidth = 12
        floor.position = CGPoint(x: size.width / 2, y: ground)
        floor.name = "floor"
        addChild(floor)

        for lane in 1...2 {
            let line = SKShapeNode(rectOf: CGSize(width: 1, height: size.height))
            line.fillColor = .purple.withAlphaComponent(0.18)
            line.strokeColor = .clear
            line.position = CGPoint(x: size.width * CGFloat(lane) / 3, y: size.height / 2)
            addChild(line)
        }
    }

    private func setupPlayer() {
        player.fillColor = SKColor(red: 0.0, green: 0.9, blue: 1.0, alpha: 1)
        player.strokeColor = .white
        player.lineWidth = 2
        player.glowWidth = 14
        player.position = CGPoint(x: size.width * 0.23, y: ground + 27)
        player.physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: 34, height: 44))
        player.physicsBody?.allowsRotation = false
        player.physicsBody?.categoryBitMask = 1
        player.physicsBody?.contactTestBitMask = 2
        player.physicsBody?.collisionBitMask = 0
        addChild(player)
    }

    func start() {
        removeChildren(in: children.filter { $0.name == "obstacle" })
        score = 0
        running = true
        jumping = false
        lastSpawn = 0
        lastScoreTime = 0
        player.position = CGPoint(x: size.width * 0.23, y: ground + 27)
        player.physicsBody?.velocity = .zero
        player.physicsBody?.isDynamic = true
        NotificationCenter.default.post(name: .neonScore, object: 0)
        NotificationCenter.default.post(name: .neonStarted, object: nil)
    }

    func jump() {
        guard running, !jumping else { return }
        jumping = true
        player.physicsBody?.velocity = .zero
        player.physicsBody?.applyImpulse(CGVector(dx: 0, dy: 440))
        let tilt = SKAction.sequence([.rotate(toAngle: 0.25, duration: 0.12), .rotate(toAngle: 0, duration: 0.18)])
        player.run(tilt)
    }

    override func update(_ currentTime: TimeInterval) {
        guard running else { return }
        if currentTime - lastSpawn > max(0.85, 1.55 - Double(score) * 0.012) {
            spawnObstacle()
            lastSpawn = currentTime
        }
        if currentTime - lastScoreTime > 0.55 {
            score += 1
            lastScoreTime = currentTime
            NotificationCenter.default.post(name: .neonScore, object: score)
        }
        if player.position.y <= ground + 28 {
            player.position.y = ground + 28
            player.physicsBody?.velocity.dy = 0
            jumping = false
        }
    }

    private func spawnObstacle() {
        let block = SKShapeNode(rectOf: CGSize(width: 34, height: CGFloat.random(in: 38...66)), cornerRadius: 6)
        block.fillColor = .magenta
        block.strokeColor = .white
        block.lineWidth = 1
        block.glowWidth = 12
        block.name = "obstacle"
        block.position = CGPoint(x: size.width + 40, y: ground + 25)
        block.physicsBody = SKPhysicsBody(rectangleOf: block.frame.size)
        block.physicsBody?.isDynamic = false
        block.physicsBody?.categoryBitMask = 2
        block.physicsBody?.contactTestBitMask = 1
        addChild(block)
        let speed = max(220, 360 - CGFloat(score) * 2)
        block.run(.sequence([.moveTo(x: -50, duration: TimeInterval(size.width + 100) / TimeInterval(speed)), .removeFromParent()]))
    }

    func didBegin(_ contact: SKPhysicsContact) {
        guard running else { return }
        running = false
        player.physicsBody?.isDynamic = false
        NotificationCenter.default.post(name: .neonGameOver, object: nil)
    }
}

private extension Notification.Name {
    static let neonScore = Notification.Name("neonrun.score")
    static let neonGameOver = Notification.Name("neonrun.gameover")
    static let neonStarted = Notification.Name("neonrun.started")
}
