import SwiftUI
import SceneKit

struct KartRaceSceneView: UIViewRepresentable {
    let controller: KartRaceController

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        view.scene = controller.scene
        view.delegate = controller
        view.loops = true
        view.isPlaying = true
        view.antialiasingMode = .multisampling4X
        view.backgroundColor = .clear
        view.preferredFramesPerSecond = 60
        return view
    }

    func updateUIView(_ uiView: SCNView, context: Context) {}
}
