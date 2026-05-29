import SpriteKit
import UIKit

final class ChickenNode: SKNode {
    private let bodyColor: UIColor
    private let isPlayer: Bool
    let playerID: String?
    private var voxelBody: SKNode!

    init(
        emoji: String,
        isPlayer: Bool,
        accentColor: UIColor = .systemOrange,
        playerID: String? = nil
    ) {
        self.bodyColor = accentColor
        self.isPlayer = isPlayer
        self.playerID = playerID
        super.init()
        buildVoxelChicken(emoji: emoji)

        let radius: CGFloat = isPlayer ? 22 : 18
        let body = SKPhysicsBody(circleOfRadius: radius)
        body.affectedByGravity = false
        body.allowsRotation = false
        body.categoryBitMask = isPlayer ? 0x1 : 0x2
        body.contactTestBitMask = 0x4
        body.collisionBitMask = 0x2
        physicsBody = body

        if isPlayer {
            let glow = SKShapeNode(circleOfRadius: radius + 4)
            glow.fillColor = .clear
            glow.strokeColor = UIColor.white.withAlphaComponent(0.6)
            glow.lineWidth = 2
            glow.zPosition = -1
            addChild(glow)
        }
    }

    @available(*, unavailable)
    required init?(coder aDecoder: NSCoder) { nil }

    func updateRemote(state: RemotePlayerState) {
        position = state.position
        zRotation = state.rotation
        setScale(state.scale)
    }

    private func buildVoxelChicken(emoji: String) {
        voxelBody = SKNode()
        let scale: CGFloat = isPlayer ? 1.0 : 0.85

        // Corps blocky
        let body = SKShapeNode(rectOf: CGSize(width: 28 * scale, height: 24 * scale), cornerRadius: 4)
        body.fillColor = bodyColor
        body.strokeColor = .black
        body.lineWidth = 2
        voxelBody.addChild(body)

        // Tête
        let head = SKShapeNode(rectOf: CGSize(width: 18 * scale, height: 16 * scale), cornerRadius: 3)
        head.fillColor = bodyColor.lighter(by: 0.15)
        head.strokeColor = .black
        head.lineWidth = 1.5
        head.position = CGPoint(x: 0, y: 18 * scale)
        voxelBody.addChild(head)

        // Crête
        let comb = SKShapeNode(rectOf: CGSize(width: 8 * scale, height: 10 * scale), cornerRadius: 2)
        comb.fillColor = .systemRed
        comb.strokeColor = .black
        comb.lineWidth = 1
        comb.position = CGPoint(x: 0, y: 28 * scale)
        voxelBody.addChild(comb)

        // Bec
        let beak = SKShapeNode(rectOf: CGSize(width: 8 * scale, height: 5 * scale), cornerRadius: 1)
        beak.fillColor = .systemYellow
        beak.strokeColor = .black
        beak.lineWidth = 1
        beak.position = CGPoint(x: 0, y: 14 * scale)
        beak.zPosition = 1
        voxelBody.addChild(beak)

        // Emoji visage par-dessus
        let face = SKLabelNode(text: emoji)
        face.fontSize = 16 * scale
        face.verticalAlignmentMode = .center
        face.position = CGPoint(x: 0, y: 18 * scale)
        face.zPosition = 2
        voxelBody.addChild(face)

        // Ombre au sol
        let shadow = SKShapeNode(ellipseOf: CGSize(width: 30 * scale, height: 10 * scale))
        shadow.fillColor = UIColor.black.withAlphaComponent(0.2)
        shadow.strokeColor = .clear
        shadow.position = CGPoint(x: 0, y: -16 * scale)
        shadow.zPosition = -2
        voxelBody.addChild(shadow)

        addChild(voxelBody)
    }
}

final class ItemBoxNode: SKNode {
    let boxID: Int
    private let box: SKShapeNode

    init(boxID: Int = 0) {
        self.boxID = boxID
        box = SKShapeNode(rectOf: CGSize(width: 38, height: 38), cornerRadius: 4)
        box.fillColor = UIColor(hex: "#FFD54F")!
        box.strokeColor = .black
        box.lineWidth = 2.5
        super.init()

        let stripe = SKShapeNode(rectOf: CGSize(width: 38, height: 8))
        stripe.fillColor = UIColor(hex: "#FF8F00")!
        stripe.strokeColor = .clear
        addChild(box)
        addChild(stripe)

        let question = SKLabelNode(text: "?")
        question.fontSize = 24
        question.fontName = "Helvetica-Bold"
        question.fontColor = .black
        question.verticalAlignmentMode = .center
        addChild(question)

        let body = SKPhysicsBody(rectangleOf: CGSize(width: 38, height: 38))
        body.isDynamic = false
        body.categoryBitMask = 0x4
        body.contactTestBitMask = 0x1
        physicsBody = body

        let pulse = SKAction.sequence([
            .scale(to: 1.08, duration: 0.35),
            .scale(to: 1.0, duration: 0.35)
        ])
        run(.repeatForever(pulse))
    }

    @available(*, unavailable)
    required init?(coder aDecoder: NSCoder) { nil }

    func collect() {
        isHidden = true
        physicsBody = nil
        run(.sequence([
            .wait(forDuration: GameConstants.itemBoxRespawnSeconds),
            .run { [weak self] in
                self?.isHidden = false
                let body = SKPhysicsBody(rectangleOf: CGSize(width: 38, height: 38))
                body.isDynamic = false
                body.categoryBitMask = 0x4
                body.contactTestBitMask = 0x1
                self?.physicsBody = body
            }
        ]))
    }
}

private extension UIColor {
    func lighter(by amount: CGFloat) -> UIColor {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        getRed(&r, green: &g, blue: &b, alpha: &a)
        return UIColor(red: min(r + amount, 1), green: min(g + amount, 1), blue: min(b + amount, 1), alpha: a)
    }
}
