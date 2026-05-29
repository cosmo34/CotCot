import SpriteKit

final class ChickenNode: SKNode {
    private let label: SKLabelNode

    init(emoji: String, isPlayer: Bool) {
        label = SKLabelNode(text: emoji)
        label.fontSize = isPlayer ? 42 : 34
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .center
        super.init()
        addChild(label)

        let body = SKPhysicsBody(circleOfRadius: isPlayer ? 24 : 20)
        body.affectedByGravity = false
        body.allowsRotation = false
        body.categoryBitMask = isPlayer ? 0x1 : 0x2
        body.contactTestBitMask = 0x4
        body.collisionBitMask = 0
        physicsBody = body
    }

    @available(*, unavailable)
    required init?(coder aDecoder: NSCoder) { nil }
}

final class ItemBoxNode: SKNode {
    private let box: SKShapeNode

    override init() {
        box = SKShapeNode(rectOf: CGSize(width: 36, height: 36), cornerRadius: 6)
        box.fillColor = .systemYellow
        box.strokeColor = .black
        box.lineWidth = 2
        super.init()
        addChild(box)

        let question = SKLabelNode(text: "?")
        question.fontSize = 22
        question.fontName = "Helvetica-Bold"
        question.verticalAlignmentMode = .center
        question.horizontalAlignmentMode = .center
        addChild(question)

        let body = SKPhysicsBody(rectangleOf: CGSize(width: 36, height: 36))
        body.isDynamic = false
        body.categoryBitMask = 0x4
        body.contactTestBitMask = 0x1
        physicsBody = body

        let pulse = SKAction.sequence([
            .scale(to: 1.1, duration: 0.4),
            .scale(to: 1.0, duration: 0.4)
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
                let body = SKPhysicsBody(rectangleOf: CGSize(width: 36, height: 36))
                body.isDynamic = false
                body.categoryBitMask = 0x4
                body.contactTestBitMask = 0x1
                self?.physicsBody = body
            }
        ]))
    }
}
