//
//  ParcelGlobalView.swift
//  MyApp
//
//  Created by Advita Rao on 12/4/26.
//


import SwiftUI
import SceneKit
import AppKit

struct ParcelGlobeView: View {
    @ObservedObject private var appearance = ParcelAppearance.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("PACKAGE WORLDVIEW")
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .tracking(1.5)
                    .foregroundStyle(.white)

                Spacer()

                Image(systemName: "globe")
                    .foregroundStyle(appearance.accent)
            }

            ZStack {
                Circle()
                    .stroke(appearance.accent.opacity(0.35), lineWidth: 2)
                    .blur(radius: 8)

                Circle()
                    .stroke(appearance.accent, lineWidth: 1)

                GlobeSceneView(accent: appearance.accent)
                    .padding(2)
                    .clipShape(Circle())
            }
            .frame(width: 210, height: 210)
            .frame(maxWidth: .infinity)

            HStack {
                Text("DRAG TO EXPLORE")
                    .foregroundStyle(.gray)

                Spacer()

                Circle()
                    .fill(appearance.accent)
                    .frame(width: 5, height: 5)

                Text("INTERACTIVE")
                    .foregroundStyle(appearance.accent)
            }
            .font(.system(size: 10, weight: .medium, design: .monospaced))
        }
        .padding(20)
        .background(
            ParcelTheme.card,
            in: RoundedRectangle(cornerRadius: 17)
        )
        .preferredColorScheme(.dark)
    }
}

private struct GlobeSceneView: NSViewRepresentable {
    let accent: Color

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeNSView(context: Context) -> SCNView {
        let view = SCNView()
        view.scene = SCNScene()
        view.backgroundColor = .clear
        view.allowsCameraControl = false
        view.autoenablesDefaultLighting = false
        view.rendersContinuously = true
        view.antialiasingMode = .multisampling4X

        let globe = SCNNode()
        globe.name = "parcelGlobe"

        // The dark sphere hides coastlines on the far side.
        let sphere = SCNSphere(radius: 0.997)
        sphere.segmentCount = 128

        let sphereMaterial = SCNMaterial()
        sphereMaterial.diffuse.contents = NSColor.black
        sphereMaterial.lightingModel = .constant
        sphere.materials = [sphereMaterial]

        globe.addChildNode(SCNNode(geometry: sphere))

        let coastlineNode = SCNNode()
        coastlineNode.name = "coastlines"

        if let geometry = makeCoastlineGeometry(
            color: NSColor(accent)
        ) {
            coastlineNode.geometry = geometry
        }

        globe.addChildNode(coastlineNode)
        view.scene?.rootNode.addChildNode(globe)

        let camera = SCNCamera()
        camera.usesOrthographicProjection = true
        camera.orthographicScale = 1.05
        camera.zNear = 0.1
        camera.zFar = 100

        let cameraNode = SCNNode()
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(0, 0, 5)

        view.scene?.rootNode.addChildNode(cameraNode)
        view.pointOfView = cameraNode

        globe.eulerAngles.y = -.pi / 4

        let rotation = SCNAction.rotateBy(
            x: 0,
            y: CGFloat.pi * 2,
            z: 0,
            duration: 90
        )

        globe.runAction(
            .repeatForever(rotation),
            forKey: "autoRotate"
        )

        let pan = NSPanGestureRecognizer(
            target: context.coordinator,
            action: #selector(Coordinator.handlePan(_:))
        )

        view.addGestureRecognizer(pan)
        context.coordinator.globe = globe

        return view
    }

    func updateNSView(_ view: SCNView, context: Context) {
        guard let globe = view.scene?.rootNode.childNode(
            withName: "parcelGlobe",
            recursively: false
        ) else {
            return
        }

        let coastlines = globe.childNode(
            withName: "coastlines",
            recursively: false
        )

        coastlines?.geometry?.firstMaterial?.emission.contents =
            NSColor(accent)

        coastlines?.geometry?.firstMaterial?.diffuse.contents =
            NSColor(accent)
    }

    private func makeCoastlineGeometry(
        color: NSColor
    ) -> SCNGeometry? {
        guard let url = Bundle.main.url(
            forResource: "coastlines",
            withExtension: "geojson"
        ),
        let data = try? Data(contentsOf: url),
        let json = try? JSONSerialization.jsonObject(with: data)
            as? [String: Any],
        let features = json["features"] as? [[String: Any]]
        else {
            print("Parcel: Could not load coastlines.geojson")
            return nil
        }

        var vertices: [SCNVector3] = []
        var indices: [Int32] = []

        func addLine(_ coordinates: [[Double]]) {
            var previousIndex: Int32?

            for coordinate in coordinates {
                guard coordinate.count >= 2 else { continue }

                let longitude = coordinate[0] * .pi / 180
                let latitude = coordinate[1] * .pi / 180

                let radius = 1.003

                let x = radius * cos(latitude) * sin(longitude)
                let y = radius * sin(latitude)
                let z = radius * cos(latitude) * cos(longitude)

                let currentIndex = Int32(vertices.count)

                vertices.append(
                    SCNVector3(
                        Float(x),
                        Float(y),
                        Float(z)
                    )
                )

                if let previousIndex {
                    indices.append(previousIndex)
                    indices.append(currentIndex)
                }

                previousIndex = currentIndex
            }
        }

        for feature in features {
            guard let geometry = feature["geometry"]
                as? [String: Any],
                  let type = geometry["type"] as? String
            else {
                continue
            }

            if type == "LineString",
               let coordinates = geometry["coordinates"]
                as? [[Double]] {
                addLine(coordinates)
            }

            if type == "MultiLineString",
               let lines = geometry["coordinates"]
                as? [[[Double]]] {
                for line in lines {
                    addLine(line)
                }
            }
        }

        guard !vertices.isEmpty, !indices.isEmpty else {
            return nil
        }

        let source = SCNGeometrySource(vertices: vertices)

        let element = SCNGeometryElement(
            indices: indices,
            primitiveType: .line
        )

        let geometry = SCNGeometry(
            sources: [source],
            elements: [element]
        )

        let material = SCNMaterial()
        material.lightingModel = .constant
        material.diffuse.contents = color
        material.emission.contents = color
        material.isDoubleSided = true

        geometry.materials = [material]

        return geometry
    }

    final class Coordinator: NSObject {
        weak var globe: SCNNode?

        private var lastTranslation = CGPoint.zero

        @objc func handlePan(_ gesture: NSPanGestureRecognizer) {
            guard let globe else { return }

            switch gesture.state {
            case .began:
                globe.removeAction(forKey: "autoRotate")
                lastTranslation = .zero

            case .changed:
                let translation = gesture.translation(
                    in: gesture.view
                )

                let dx = translation.x - lastTranslation.x
                let dy = translation.y - lastTranslation.y

                globe.eulerAngles.y += CGFloat(dx * 0.008)
                globe.eulerAngles.x += CGFloat(dy * 0.008)
                
                lastTranslation = translation

            case .ended, .cancelled:
                let rotation = SCNAction.rotateBy(
                    x: 0,
                    y: CGFloat.pi * 2,
                    z: 0,
                    duration: 90
                )

                globe.runAction(
                    .repeatForever(rotation),
                    forKey: "autoRotate"
                )

            default:
                break
            }
        }
    }
}
