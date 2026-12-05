//
//  ParcelGlobalView.swift
//  MyApp
//
//  Created by Advita Rao on 12/4/26.
//



import SwiftUI
import SceneKit

struct ParcelGlobeView: View {
    @ObservedObject private var appearance = ParcelAppearance.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("PACKAGE WORLDVIEW")
                    .font(.system(
                        size: 12,
                        weight: .semibold,
                        design: .monospaced
                    ))
                    .tracking(1.5)
                    .foregroundStyle(.white)

                Spacer()

                Image(systemName: "globe")
                    .foregroundStyle(appearance.accent)
            }

            ZStack {
                Circle()
                    .stroke(
                        appearance.accent.opacity(0.3),
                        lineWidth: 2
                    )
                    .blur(radius: 8)

                Circle()
                    .stroke(
                        appearance.accent,
                        lineWidth: 1
                    )

                ParcelGlobeScene(
                    accent: appearance.accent
                )
                .padding(3)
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
            .font(.system(
                size: 10,
                weight: .medium,
                design: .monospaced
            ))
        }
        .padding(20)
        .background(
            ParcelTheme.card,
            in: RoundedRectangle(cornerRadius: 17)
        )
        .preferredColorScheme(.dark)
    }
}

private struct ParcelGlobeScene: NSViewRepresentable {
    let accent: Color

    func makeNSView(context: Context) -> SCNView {
        let view = SCNView()
        view.scene = SCNScene()
        view.backgroundColor = .clear
        view.allowsCameraControl = true
        view.autoenablesDefaultLighting = false
        view.rendersContinuously = true

        let sphere = SCNSphere(radius: 1)
        sphere.segmentCount = 96

        let material = SCNMaterial()
        material.diffuse.contents = NSColor.black
        material.lightingModel = .constant
        sphere.materials = [material]

        let globe = SCNNode(geometry: sphere)
        globe.name = "parcelGlobe"
        view.scene?.rootNode.addChildNode(globe)

        let camera = SCNCamera()
        camera.usesOrthographicProjection = true
        camera.orthographicScale = 2.5

        let cameraNode = SCNNode()
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(0, 0, 5)
        view.scene?.rootNode.addChildNode(cameraNode)
        view.pointOfView = cameraNode

        let rotation = SCNAction.rotateBy(
            x: 0,
            y: CGFloat.pi * 2,
            z: 0,
            duration: 90
        )

        globe.runAction(
            .repeatForever(rotation),
            forKey: "automaticRotation"
        )

        return view
    }

    func updateNSView(_ view: SCNView, context: Context) {
        guard let globe = view.scene?
            .rootNode.childNode(
                withName: "parcelGlobe",
                recursively: false
            ) else {
            return
        }

        // The coastline and glow geometry will use
        // the selected accent color in our next step.
        _ = globe
    }
}
