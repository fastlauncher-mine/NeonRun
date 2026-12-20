import SwiftUI
import SpriteKit
import Combine

struct ContentView: View {
    @State private var score = 0
    @State private var best = UserDefaults.standard.integer(forKey: "neonrun.best")
    @State private var isRunning = false
    @State private var isGameOver = false
    @State private var canRevive = true
    @State private var game = NeonScene(size: CGSize(width: 390, height: 700))

    var body: some View {
        GeometryReader { proxy in
            let wide = proxy.size.width >= 700
            ZStack {
                SpriteView(scene: game)
                    .ignoresSafeArea()
                    .onAppear {
                        game.size = proxy.size
                    }
                    .onChange(of: proxy.size) { newSize in
                        game.size = newSize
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
                    .onReceive(game.startedPublisher) {
                        isRunning = true
                        isGameOver = false
                    }

                VStack(spacing: 0) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("UPWARD")
                                .font(.system(size: wide ? 32 : 25, weight: .black, design: .rounded))
                                .tracking(2)
                                .foregroundStyle(Color(red: 0.96, green: 0.91, blue: 0.78))
                            Text("A LITTLE PIXEL ADVENTURE")
                                .font(.system(size: wide ? 11 : 9, weight: .bold))
                                .tracking(1.4)
                                .foregroundStyle(.white.opacity(0.65))
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("BEST").font(.system(size: 10, weight: .bold)).tracking(2).foregroundStyle(.white.opacity(0.65))
                            Text("\(best)").font(.system(size: 24, weight: .black, design: .rounded)).foregroundStyle(.white)
                        }
                    }
                    .padding(.horizontal, wide ? 32 : 22)
                    .padding(.top, 12)

                    HStack {
                        Label("\(score)m", systemImage: "mountain.2.fill")
                            .font(.system(size: wide ? 20 : 16, weight: .bold, design: .rounded))
                            .foregroundStyle(Color(red: 0.78, green: 0.86, blue: 0.65))
                        Spacer()
                        Text(isRunning ? "KEEP CLIMBING" : (isGameOver ? "TRY AGAIN" : "READY"))
                            .font(.system(size: 11, weight: .heavy))
                            .tracking(1.5)
                            .foregroundStyle(.white.opacity(0.7))
                    }
                    .padding(.horizontal, wide ? 34 : 24)
                    .padding(.top, 12)

                    Spacer(minLength: 12)

                    if !isRunning {
                        VStack(spacing: 12) {
                            Text(isGameOver ? "GOOD TRY!" : "READY TO CLIMB?")
                                .font(.system(size: wide ? 26 : 20, weight: .black, design: .rounded))
                                .foregroundStyle(Color(red: 0.96, green: 0.91, blue: 0.78))
                            Text(isGameOver ? "You reached \(score)m" : "Jump from platform to platform")
                                .font(.system(size: wide ? 15 : 12, weight: .medium))
                                .foregroundStyle(.white.opacity(0.78))
                            if isGameOver && canRevive {
                                Button {
                                    canRevive = false
                                    game.revive()
                                } label: {
                                    Text("REVIVE • REWARDED AD")
                                        .font(.system(size: 13, weight: .black)).tracking(0.7)
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 22).padding(.vertical, 12)
                                        .background(Color(red: 0.35, green: 0.49, blue: 0.40), in: Capsule())
                                }
                                .buttonStyle(.plain)
                                Text("AD PLACEHOLDER • VIDEO REWARD")
                                    .font(.system(size: 9, weight: .bold)).tracking(1)
                                    .foregroundStyle(.white.opacity(0.48))
                            }
                            Button {
                                score = 0
                                canRevive = true
                                game.start()
                            } label: {
                                Text(isGameOver ? "PLAY AGAIN" : "START GAME")
                                    .font(.system(size: 14, weight: .black)).tracking(1)
                                    .foregroundStyle(Color(red: 0.12, green: 0.17, blue: 0.20))
                                    .padding(.horizontal, 26).padding(.vertical, 13)
                                    .background(Color(red: 0.78, green: 0.86, blue: 0.65), in: Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(24)
                        .frame(maxWidth: wide ? 460 : 360)
                        .background(Color(red: 0.10, green: 0.14, blue: 0.18).opacity(0.96), in: RoundedRectangle(cornerRadius: 20))
                        .overlay(RoundedRectangle(cornerRadius: 20).stroke(.white.opacity(0.12), lineWidth: 1))
                    }

                    Spacer(minLength: 12)

                    HStack(spacing: wide ? 20 : 14) {
                        controlButton(symbol: "arrow.left", label: "LEFT") { game.steer(-1) }
                        controlButton(symbol: "arrow.right", label: "RIGHT") { game.steer(1) }
                        Button { game.jump() } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "arrow.up").font(.system(size: 19, weight: .black))
                                Text("JUMP").font(.system(size: 14, weight: .black)).tracking(1)
                            }
                            .foregroundStyle(Color(red: 0.13, green: 0.16, blue: 0.18))
                            .frame(maxWidth: .infinity)
                            .frame(height: wide ? 70 : 58)
                            .background(Color(red: 0.91, green: 0.68, blue: 0.39), in: RoundedRectangle(cornerRadius: 16))
                        }
                        .buttonStyle(.plain)
                    }
                    .frame(maxWidth: wide ? 620 : 560)
                    .padding(.horizontal, wide ? 28 : 16)
                    .padding(.bottom, 8)

                    Text("LEFT / RIGHT TO MOVE   •   JUMP TO HOP")
                        .font(.system(size: 9, weight: .bold)).tracking(1.1)
                        .foregroundStyle(.white.opacity(0.58))
                        .padding(.bottom, 12)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .ignoresSafeArea()
        .statusBarHidden()
        .preferredColorScheme(.dark)
    }

    private func controlButton(symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Image(systemName: symbol).font(.system(size: 18, weight: .bold))
                Text(label).font(.system(size: 8, weight: .heavy)).tracking(1)
            }
            .foregroundStyle(Color(red: 0.91, green: 0.91, blue: 0.85))
            .frame(maxWidth: .infinity).frame(height: 58)
            .background(Color(red: 0.20, green: 0.27, blue: 0.31), in: RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(.white.opacity(0.10), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

final class NeonScene: SKScene, SKPhysicsContactDelegate {
    let scorePublisher = NotificationCenter.default.publisher(for: .neonScore).map { $0.object as? Int ?? 0 }.eraseToAnyPublisher()
    let gameOverPublisher = NotificationCenter.default.publisher(for: .neonGameOver).map { _ in () }.eraseToAnyPublisher()
    let startedPublisher = NotificationCenter.default.publisher(for: .neonStarted).map { _ in () }.eraseToAnyPublisher()

    private let player = SKSpriteNode(texture: SpriteAssets.player, size: CGSize(width: 48, height: 48))
    private let cameraNode = SKCameraNode()
    private var running = false
    private var grounded = false
    private var jumpQueued = false
    private var moveDirection: CGFloat = 0
    private var highestY: CGFloat = 100
    private var nextPlatformY: CGFloat = 100
    private var lastScore = -1
    private let playerCategory: UInt32 = 1
    private let platformCategory: UInt32 = 2

    override func didMove(to view: SKView) {
        scaleMode = .resizeFill
        backgroundColor = SKColor(red: 0.35, green: 0.48, blue: 0.55, alpha: 1)
        physicsWorld.gravity = CGVector(dx: 0, dy: -13)
        physicsWorld.contactDelegate = self
        camera = cameraNode
        addChild(cameraNode)
        drawBackground()
        makePlayer()
        resetPlatforms()
    }

    private func drawBackground() {
        for i in 0..<12 {
            let cloud = SKShapeNode(ellipseOf: CGSize(width: CGFloat.random(in: 55...105), height: 17))
            cloud.fillColor = SKColor.white.withAlphaComponent(0.16)
            cloud.strokeColor = .clear
            cloud.position = CGPoint(x: CGFloat(i % 4) * size.width / 3 + CGFloat.random(in: -18...18),
                                     y: CGFloat(i / 4) * 420 + CGFloat.random(in: 60...180))
            cloud.zPosition = -4
            addChild(cloud)
        }
    }

    private func makePlayer() {
        player.position = CGPoint(x: size.width / 2, y: 145)
        player.zPosition = 10
        player.physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: 31, height: 42))
        player.physicsBody?.allowsRotation = false
        player.physicsBody?.usesPreciseCollisionDetection = true
        player.physicsBody?.linearDamping = 0
        player.physicsBody?.friction = 0
        player.physicsBody?.restitution = 0
        player.physicsBody?.categoryBitMask = playerCategory
        player.physicsBody?.collisionBitMask = platformCategory
        player.physicsBody?.contactTestBitMask = platformCategory
        addChild(player)
    }

    private func resetPlatforms() {
        enumerateChildNodes(withName: "platform") { node, _ in node.removeFromParent() }
        makePlatform(x: size.width / 2, y: 100, width: 124)
        nextPlatformY = 100
        for _ in 1...9 {
            nextPlatformY += 92
            let x = CGFloat.random(in: 48...max(49, size.width - 48))
            makePlatform(x: x, y: nextPlatformY, width: CGFloat.random(in: 78...116))
        }
    }

    private func makePlatform(x: CGFloat, y: CGFloat, width: CGFloat) {
        let roll = Int.random(in: 0..<100)
        let kind = roll < 18 ? "moving" : (roll < 34 ? "breakable" : (roll < 46 ? "booster" : "normal"))
        let platform = SKSpriteNode(texture: SpriteAssets.platform, size: CGSize(width: width, height: 22))
        platform.name = "platform.\(kind)"
        platform.position = CGPoint(x: x, y: y)
        platform.zPosition = 2
        platform.physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: width, height: 12))
        platform.physicsBody?.isDynamic = false
        platform.physicsBody?.friction = 0
        platform.physicsBody?.categoryBitMask = platformCategory
        platform.physicsBody?.collisionBitMask = playerCategory
        platform.physicsBody?.contactTestBitMask = playerCategory
        switch kind {
        case "moving":
            platform.color = SKColor(red: 0.48, green: 0.69, blue: 0.78, alpha: 1)
            platform.colorBlendFactor = 0.72
            let distance = min(75, max(28, size.width * 0.20))
            let move = SKAction.sequence([
                .moveBy(x: distance, y: 0, duration: 1.25),
                .moveBy(x: -distance * 2, y: 0, duration: 2.5),
                .moveBy(x: distance, y: 0, duration: 1.25)
            ])
            platform.run(.repeatForever(move))
        case "breakable":
            platform.color = SKColor(red: 0.77, green: 0.48, blue: 0.34, alpha: 1)
            platform.colorBlendFactor = 0.68
        case "booster":
            platform.color = SKColor(red: 0.91, green: 0.68, blue: 0.39, alpha: 1)
            platform.colorBlendFactor = 0.75
            let arrow = SKLabelNode(text: "↑")
            arrow.fontName = "AvenirNext-Heavy"
            arrow.fontSize = 17
            arrow.fontColor = .white
            arrow.verticalAlignmentMode = .center
            arrow.position = CGPoint(x: 0, y: 13)
            platform.addChild(arrow)
        default:
            break
        }
        addChild(platform)
    }

    func start() {
        removeAction(forKey: "steerReset")
        running = true
        grounded = false
        jumpQueued = false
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
        guard running, player.physicsBody != nil else { return }
        if grounded {
            performJump(extraBoost: 120)
        } else {
            // Keep the tap until the next platform contact.
            jumpQueued = true
        }
    }

    private func performJump(extraBoost: CGFloat = 0) {
        guard running, let body = player.physicsBody else { return }
        body.velocity.dy = 0
        body.applyImpulse(CGVector(dx: 0, dy: 385 + extraBoost))
        grounded = false
        jumpQueued = false
    }

    func revive() {
        guard !running else { return }
        running = true
        grounded = false
        jumpQueued = false
        player.physicsBody?.isDynamic = true
        player.position = CGPoint(x: size.width / 2, y: cameraNode.position.y + 55)
        player.physicsBody?.velocity = CGVector(dx: 0, dy: 180)
        makePlatform(x: size.width / 2, y: cameraNode.position.y + 20, width: 140)
        NotificationCenter.default.post(name: .neonStarted, object: nil)
    }

    func steer(_ direction: CGFloat) {
        guard running else { return }
        moveDirection = direction
        removeAction(forKey: "steerReset")
        run(.sequence([.wait(forDuration: 0.24), .run { [weak self] in self?.moveDirection = 0 }]), withKey: "steerReset")
    }

    override func update(_ currentTime: TimeInterval) {
        guard running else { return }
        player.physicsBody?.velocity.dx = moveDirection * 260
        if player.position.x < -18 { player.position.x = size.width + 18 }
        if player.position.x > size.width + 18 { player.position.x = -18 }

        if player.position.y > highestY {
            highestY = player.position.y
            let value = max(0, Int((highestY - 145) / 10))
            if value != lastScore {
                lastScore = value
                NotificationCenter.default.post(name: .neonScore, object: value)
            }
        }

        let targetY = max(size.height * 0.50, player.position.y + size.height * 0.18)
        if targetY > cameraNode.position.y {
            cameraNode.position.y += (targetY - cameraNode.position.y) * 0.12
        }

        while nextPlatformY < cameraNode.position.y + size.height {
            nextPlatformY += CGFloat.random(in: 82...108)
            let x = CGFloat.random(in: 48...max(49, size.width - 48))
            makePlatform(x: x, y: nextPlatformY, width: CGFloat.random(in: 76...112))
        }

        enumerateChildNodes(withName: "platform") { node, _ in
            if node.position.y < self.cameraNode.position.y - self.size.height { node.removeFromParent() }
        }

        if player.position.y < cameraNode.position.y - size.height * 0.62 { endGame() }
    }

    func didBegin(_ contact: SKPhysicsContact) {
        guard running else { return }
        let a = contact.bodyA.categoryBitMask
        let b = contact.bodyB.categoryBitMask
        guard (a == playerCategory && b == platformCategory) || (b == playerCategory && a == platformCategory) else { return }
        guard (player.physicsBody?.velocity.dy ?? 0) <= 0 else { return }
        let platformBody = a == platformCategory ? contact.bodyA : contact.bodyB
        guard let platform = platformBody.node else { return }
        grounded = true
        if jumpQueued {
            let extra: CGFloat = platform.name == "platform.booster" ? 260 : 150
            performJump(extraBoost: extra)
        }
        if platform.name == "platform.breakable" {
            platform.run(.sequence([
                .wait(forDuration: 0.12),
                .fadeOut(withDuration: 0.12),
                .removeFromParent()
            ]))
            platform.physicsBody = nil
        }
    }

    private func endGame() {
        guard running else { return }
        running = false
        moveDirection = 0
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
