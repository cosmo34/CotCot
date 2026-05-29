import SpriteKit

/// Construit une piste et son décor style voxel/Minecraft.
enum TrackBuilder {
    static func build(
        in scene: SKScene,
        layout: TrackLayout,
        palette: VoxelPalette,
        sceneSize: CGSize
    ) -> [CGPoint] {
        let tile = CGFloat(layout.tileSize)
        let center = CGPoint(x: sceneSize.width / 2, y: sceneSize.height / 2)

        buildGrassField(in: scene, palette: palette, sceneSize: sceneSize)

        let trackPoints = layout.path.map { point in
            CGPoint(x: center.x + CGFloat(point.x) * tile, y: center.y + CGFloat(point.y) * tile)
        }

        for (index, point) in trackPoints.enumerated() {
            let block = VoxelBlockNode(
                size: CGSize(width: tile - 2, height: tile - 2),
                topColor: index % 2 == 0 ? palette.trackPrimary : palette.trackSecondary,
                sideColor: palette.border
            )
            block.position = point
            block.zPosition = 1
            scene.addChild(block)
        }

        for (index, point) in trackPoints.enumerated() where index % 3 == 0 {
            let decor = makeDecoration(for: palette, tileSize: tile)
            decor.position = CGPoint(x: point.x + tile * 0.7, y: point.y + tile * 0.5)
            decor.zPosition = 0
            scene.addChild(decor)
        }

        addStartBanner(at: trackPoints.first, in: scene, palette: palette, tile: tile)

        for hazard in layout.hazardPositions {
            let oil = SKShapeNode(circleOfRadius: tile * 0.22)
            oil.fillColor = UIColor.black.withAlphaComponent(0.35)
            oil.strokeColor = UIColor.darkGray
            oil.lineWidth = 2
            oil.position = CGPoint(
                x: center.x + CGFloat(hazard.x) * tile,
                y: center.y + CGFloat(hazard.y) * tile
            )
            oil.zPosition = 2
            scene.addChild(oil)
        }

        return trackPoints
    }

    private static func buildGrassField(in scene: SKScene, palette: VoxelPalette, sceneSize: CGSize) {
        let cols = Int(sceneSize.width / 32) + 2
        let rows = Int(sceneSize.height / 32) + 2
        for row in 0..<rows {
            for col in 0..<cols {
                let shade = (row + col) % 2 == 0 ? palette.grass : palette.grass.withAlphaComponent(0.85)
                let tile = SKShapeNode(rectOf: CGSize(width: 32, height: 32))
                tile.fillColor = shade
                tile.strokeColor = .clear
                tile.position = CGPoint(x: CGFloat(col) * 32, y: CGFloat(row) * 32)
                tile.zPosition = -1
                scene.addChild(tile)
            }
        }
    }

    private static func makeDecoration(for palette: VoxelPalette, tileSize: CGFloat) -> SKNode {
        let container = SKNode()
        let trunk = SKShapeNode(rectOf: CGSize(width: tileSize * 0.2, height: tileSize * 0.5))
        trunk.fillColor = palette.border
        trunk.strokeColor = .black
        trunk.lineWidth = 1
        trunk.position = CGPoint(x: 0, y: -tileSize * 0.1)
        container.addChild(trunk)

        let crown = SKShapeNode(rectOf: CGSize(width: tileSize * 0.45, height: tileSize * 0.45), cornerRadius: 4)
        crown.fillColor = palette.decoration
        crown.strokeColor = .black
        crown.lineWidth = 1.5
        crown.position = CGPoint(x: 0, y: tileSize * 0.2)
        container.addChild(crown)
        return container
    }

    private static func addStartBanner(at point: CGPoint?, in scene: SKScene, palette: VoxelPalette, tile: CGFloat) {
        guard let point else { return }
        let banner = SKShapeNode(rectOf: CGSize(width: tile * 1.2, height: tile * 0.35), cornerRadius: 4)
        banner.fillColor = palette.decoration
        banner.strokeColor = .black
        banner.lineWidth = 2
        banner.position = CGPoint(x: point.x, y: point.y + tile * 0.8)
        banner.zPosition = 3
        scene.addChild(banner)

        let label = SKLabelNode(text: "DÉPART")
        label.fontSize = 14
        label.fontName = "Helvetica-Bold"
        label.fontColor = .black
        label.verticalAlignmentMode = .center
        label.position = banner.position
        label.zPosition = 4
        scene.addChild(label)
    }
}

/// Bloc voxel 3D stylisé (face + ombre).
final class VoxelBlockNode: SKNode {
    init(size: CGSize, topColor: UIColor, sideColor: UIColor) {
        super.init()
        let top = SKShapeNode(rectOf: size, cornerRadius: 3)
        top.fillColor = topColor
        top.strokeColor = .black
        top.lineWidth = 2
        addChild(top)

        let shadow = SKShapeNode(rectOf: CGSize(width: size.width, height: size.height * 0.25))
        shadow.fillColor = sideColor
        shadow.strokeColor = .clear
        shadow.position = CGPoint(x: 0, y: -size.height * 0.45)
        addChild(shadow)
    }

    @available(*, unavailable)
    required init?(coder aDecoder: NSCoder) { nil }
}
