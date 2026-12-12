import SwiftUI
import ARKit
import SceneKit
import UIKit

struct ARStageRepresentable: UIViewRepresentable {
    let product: Product
    @Binding var isPlaced: Bool
    let resetToken: Int

    func makeUIView(context: Context) -> ARSCNView {
        let view = ARSCNView(frame: .zero)
        view.autoenablesDefaultLighting = true
        view.automaticallyUpdatesLighting = true
        view.backgroundColor = .black
        view.scene = SCNScene()

        context.coordinator.attach(to: view, product: product, isPlaced: $isPlaced)
        return view
    }

    func updateUIView(_ uiView: ARSCNView, context: Context) {
        context.coordinator.applyReset(token: resetToken)
    }

    static func dismantleUIView(_ uiView: ARSCNView, coordinator: Coordinator) {
        uiView.session.pause()
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    final class Coordinator: NSObject {
        private weak var sceneView: ARSCNView?
        private var product: Product?
        private var isPlacedBinding: Binding<Bool>?
        private var stage: ProductStageNode?
        private var lastResetToken = 0
        private var pinchBaseScale: Float = 1

        func attach(to view: ARSCNView, product: Product, isPlaced: Binding<Bool>) {
            sceneView = view
            self.product = product
            isPlacedBinding = isPlaced

            let configuration = ARWorldTrackingConfiguration()
            configuration.planeDetection = [.horizontal]
            configuration.environmentTexturing = .automatic
            view.session.run(configuration, options: [.resetTracking, .removeExistingAnchors])

            let coaching = ARCoachingOverlayView()
            coaching.session = view.session
            coaching.goal = .horizontalPlane
            coaching.activatesAutomatically = true
            coaching.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(coaching)

            NSLayoutConstraint.activate([
                coaching.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                coaching.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                coaching.topAnchor.constraint(equalTo: view.topAnchor),
                coaching.bottomAnchor.constraint(equalTo: view.bottomAnchor)
            ])

            let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
            view.addGestureRecognizer(tap)

            let pinch = UIPinchGestureRecognizer(target: self, action: #selector(handlePinch(_:)))
            view.addGestureRecognizer(pinch)

            let rotate = UIPanGestureRecognizer(target: self, action: #selector(handleRotate(_:)))
            rotate.minimumNumberOfTouches = 1
            rotate.maximumNumberOfTouches = 1
            view.addGestureRecognizer(rotate)
        }

        func applyReset(token: Int) {
            guard token != lastResetToken else { return }
            lastResetToken = token

            stage?.removeFromParentNode()
            stage = nil
            isPlacedBinding?.wrappedValue = false
        }

        // MARK: - Jestler

        @objc private func handleTap(_ gesture: UITapGestureRecognizer) {
            guard let view = sceneView, let product else { return }

            let location = gesture.location(in: view)
            guard let query = view.raycastQuery(
                from: location,
                allowing: .estimatedPlane,
                alignment: .horizontal
            ) else { return }

            guard let result = view.session.raycast(query).first else { return }

            let position = SCNVector3(
                result.worldTransform.columns.3.x,
                result.worldTransform.columns.3.y,
                result.worldTransform.columns.3.z
            )

            if let stage {
                SCNTransaction.begin()
                SCNTransaction.animationDuration = 0.35
                stage.position = position
                SCNTransaction.commit()
            } else {
                let node = ProductStageNode(product: product)
                node.position = position
                view.scene.rootNode.addChildNode(node)
                stage = node
                loadPhoto(for: node, product: product)
            }

            isPlacedBinding?.wrappedValue = true
        }

        @objc private func handlePinch(_ gesture: UIPinchGestureRecognizer) {
            guard let stage else { return }

            switch gesture.state {
            case .began:
                pinchBaseScale = stage.scale.x
            case .changed:
                let scale = min(max(pinchBaseScale * Float(gesture.scale), 0.55), 1.8)
                stage.scale = SCNVector3(scale, scale, scale)
            default:
                break
            }
        }

        @objc private func handleRotate(_ gesture: UIPanGestureRecognizer) {
            guard let stage, gesture.state == .changed else { return }

            let dx = gesture.translation(in: sceneView).x
            gesture.setTranslation(.zero, in: sceneView)
            stage.eulerAngles.y += Float(dx) * 0.012
        }

        // MARK: - Görsel

        private func loadPhoto(for node: ProductStageNode, product: Product) {
            guard let url = product.imageURL else { return }

            Task { @MainActor [weak node] in
                guard let image = try? await ImageLoader.shared.image(for: url) else { return }
                node?.updatePhoto(image)
            }
        }
    }
}

// MARK: - 3D vitrin

final class ProductStageNode: SCNNode {
    private let photoPlane: SCNPlane
    private let frameBox: SCNBox
    private let photoNode: SCNNode
    private let frameNode: SCNNode
    private let cardGroup = SCNNode()

    init(product: Product) {
        let plane = SCNPlane(width: 0.34, height: 0.42)
        let box = SCNBox(width: 0.375, height: 0.455, length: 0.008, chamferRadius: 0.012)

        photoPlane = plane
        frameBox = box
        photoNode = SCNNode(geometry: plane)
        frameNode = SCNNode(geometry: box)

        super.init()
        build()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func updatePhoto(_ image: UIImage) {
        let ratio = image.size.height / max(image.size.width, 1)
        let height = min(max(0.34 * ratio, 0.24), 0.52)

        photoPlane.width = 0.34
        photoPlane.height = height
        frameBox.width = 0.375
        frameBox.height = height + 0.035

        photoPlane.firstMaterial?.diffuse.contents = image

        let cardCenterY = Float(0.085 + (height + 0.035) / 2)

        SCNTransaction.begin()
        SCNTransaction.animationDuration = 0.3
        cardGroup.position.y = cardCenterY
        SCNTransaction.commit()
    }

    // MARK: - Kurulum

    private func build() {
        addChildNode(makeShadowNode())
        addChildNode(makePlinthNode())
        addChildNode(makeRingNode())
        addChildNode(makeCardGroup())
    }

    private func makeShadowNode() -> SCNNode {
        let plane = SCNPlane(width: 0.75, height: 0.75)
        plane.firstMaterial?.diffuse.contents = Self.radialShadow()
        plane.firstMaterial?.lightingModel = .constant
        plane.firstMaterial?.isDoubleSided = true
        plane.firstMaterial?.writesToDepthBuffer = false

        let node = SCNNode(geometry: plane)
        node.eulerAngles.x = -.pi / 2
        node.position.y = 0.001
        return node
    }

    private func makePlinthNode() -> SCNNode {
        let plinth = SCNCylinder(radius: 0.24, height: 0.05)

        let material = SCNMaterial()
        material.diffuse.contents = UIColor(red: 0.12, green: 0.08, blue: 0.17, alpha: 1)
        material.metalness.contents = NSNumber(value: 0.8)
        material.roughness.contents = NSNumber(value: 0.32)
        material.lightingModel = .physicallyBased
        plinth.materials = [material]

        let node = SCNNode(geometry: plinth)
        node.position.y = 0.025
        return node
    }

    private func makeRingNode() -> SCNNode {
        let ring = SCNTorus(ringRadius: 0.247, pipeRadius: 0.0025)

        let material = SCNMaterial()
        material.diffuse.contents = UIColor(red: 0.56, green: 0.43, blue: 0.9, alpha: 1)
        material.emission.contents = UIColor(red: 0.5, green: 0.36, blue: 0.92, alpha: 0.85)
        material.lightingModel = .constant
        ring.materials = [material]

        let node = SCNNode(geometry: ring)
        node.position.y = 0.052
        node.runAction(.repeatForever(.rotateBy(x: 0, y: .pi * 2, z: 0, duration: 22)))
        return node
    }

    private func makeCardGroup() -> SCNNode {
        let frameMaterial = SCNMaterial()
        frameMaterial.diffuse.contents = UIColor(red: 0.74, green: 0.64, blue: 0.49, alpha: 1)
        frameMaterial.metalness.contents = NSNumber(value: 0.9)
        frameMaterial.roughness.contents = NSNumber(value: 0.28)
        frameMaterial.lightingModel = .physicallyBased
        frameBox.materials = [frameMaterial]

        let photoMaterial = SCNMaterial()
        photoMaterial.diffuse.contents = UIColor(red: 0.08, green: 0.05, blue: 0.12, alpha: 1)
        photoMaterial.lightingModel = .constant
        photoMaterial.isDoubleSided = true
        photoPlane.materials = [photoMaterial]

        frameNode.position = SCNVector3(0, 0, -0.002)
        photoNode.position = SCNVector3(0, 0, 0.004)

        cardGroup.addChildNode(frameNode)
        cardGroup.addChildNode(photoNode)
        cardGroup.position = SCNVector3(0, 0.05 + 0.035 + 0.2275, 0)

        cardGroup.runAction(
            .repeatForever(
                .sequence([
                    .moveBy(x: 0, y: 0.008, z: 0, duration: 2.4),
                    .moveBy(x: 0, y: -0.008, z: 0, duration: 2.4)
                ])
            )
        )

        return cardGroup
    }

    private static func radialShadow() -> UIImage {
        let size = CGSize(width: 256, height: 256)
        let renderer = UIGraphicsImageRenderer(size: size)

        return renderer.image { context in
            let colors = [
                UIColor.black.withAlphaComponent(0.5).cgColor,
                UIColor.clear.cgColor
            ]

            guard let gradient = CGGradient(
                colorsSpace: CGColorSpaceCreateDeviceRGB(),
                colors: colors as CFArray,
                locations: [0, 1]
            ) else { return }

            context.cgContext.drawRadialGradient(
                gradient,
                startCenter: CGPoint(x: 128, y: 128),
                startRadius: 8,
                endCenter: CGPoint(x: 128, y: 128),
                endRadius: 122,
                options: []
            )
        }
    }
}
