import SwiftUI
import SceneKit

/// The saloon tab: header stats, event banner, and the drawn Tavern-Master-style room.
struct SaloonView: View {
    @ObservedObject var game: GameState
    @ObservedObject var builder: BuilderState

    var body: some View {
        VStack(spacing: 8) {
            // Header: money + day + reputation
            HStack {
                CoinBadge(amount: game.state.money)
                Spacer()
                Text("Day \(game.state.day)")
                    .font(.system(size: 13, weight: .semibold, design: .serif))
                    .foregroundStyle(Palette.cream.opacity(0.85))
                Text("Rep \(game.state.reputation)")
                    .font(.system(size: 15, weight: .bold, design: .serif))
                    .foregroundStyle(Palette.cream)
            }
            .padding(.horizontal)

            // Event banner
            if let ev = game.activeEvent {
                eventBanner(ev)
            }

            // Message line
            if !game.message.isEmpty {
                Text(game.message)
                    .font(.system(size: 13, design: .serif))
                    .foregroundStyle(Palette.cream.opacity(0.8))
                    .padding(.horizontal)
            }

            // The 3D buildable saloon plot (SceneKit, real .usdz models) - dominant part
            SaloonScene3D(game: game, builder: builder)
                .frame(height: 480)
            .padding(.horizontal, 12)

            // Build toolbar: pick a piece, rotate, tap the plot to place
            HStack(spacing: 8) {
                Picker("Piece", selection: $builder.selected) {
                    ForEach(buildCatalog) { item in
                        Text("\(item.label) $\(Int(item.price))").tag(item.kind)
                    }
                }
                .pickerStyle(.menu)
                .font(.system(size: 14, design: .serif))
                .foregroundStyle(Palette.cream)

                SaloonButton(title: "Rotate", action: { builder.rotate() })
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 4)

            // Customers at the bar: tap to serve them (compact row)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 14) {
                    ForEach(game.customers) { c in
                        CustomerAtBar(customer: c, game: game)
                    }
                    if game.customers.isEmpty {
                        Text("The saloon is quiet...")
                            .font(.system(size: 15, design: .serif))
                            .foregroundStyle(Palette.cream.opacity(0.6))
                            .frame(width: 200)
                            .multilineTextAlignment(.center)
                            .padding(.top, 20)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
            }
            .frame(height: 180)
            .padding(.horizontal, 4)
        }
        .padding(.vertical, 8)
    }

    /// One customer standing at the bar: character, order bubble, patience bar, tap to serve.
    struct CustomerAtBar: View {
        let customer: Customer
        let game: GameState

        var body: some View {
            VStack(spacing: 4) {
                OrderBubble(item: customer.order)
                // Use the 3D customer model for consistency with the main scene
                Customer3DModel(type: customer.type, served: customer.served)
                    .frame(width: 80, height: 100)
                PatienceBar(patience: customer.patience, maxPatience: customer.maxPatience)
                    .frame(width: 60)
                if !customer.served {
                    SaloonButton(title: "Serve", action: { game.serveCustomer(id: customer.id) })
                        .font(.system(size: 12, weight: .semibold, design: .serif))
                        .frame(width: 90)
                }
            }
            .frame(width: 96)
        }
    }

    private func eventBanner(_ ev: ActiveEvent) -> some View {
        HStack {
            Text(ev.type.rawValue)
                .font(.system(size: 17, weight: .bold, design: .serif))
                .foregroundStyle(Palette.cream)
            Spacer()
            SaloonButton(title: "Handle", action: { game.handleEvent() })
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Palette.red.opacity(0.85))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Palette.ink.opacity(0.5), lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .padding(.horizontal)
    }
}

/// A 3D model view for a customer character (cowboy/prospector/outlaw)
struct Customer3DModel: View {
    var type: CustomerType
    var served: Bool
    
    var body: some View {
        SceneKitCustomerView(type: type, served: served)
            .frame(height: 100)
    }
}

struct SceneKitCustomerView: UIViewRepresentable {
    var type: CustomerType
    var served: Bool
    
    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        view.backgroundColor = .clear
        view.allowsCameraControl = false
        view.autoenablesDefaultLighting = false
        
        let scene = SCNScene()
        view.scene = scene
        
        // Bright warm ambient light to match the saloon's lantern lighting
        let ambient = SCNLight()
        ambient.type = .ambient
        ambient.intensity = 120
        ambient.color = UIColor(red: 0.98, green: 0.92, blue: 0.82, alpha: 1)
        let ambientNode = SCNNode()
        ambientNode.light = ambient
        scene.rootNode.addChildNode(ambientNode)
        
        // Strong key light from above-front
        let key = SCNLight()
        key.type = .directional
        key.intensity = 180
        key.color = UIColor(red: 1.0, green: 0.95, blue: 0.85, alpha: 1)
        let keyNode = SCNNode()
        keyNode.light = key
        keyNode.eulerAngles = SCNVector3(-Float.pi / 4, Float.pi / 6, 0)
        scene.rootNode.addChildNode(keyNode)
        
        // Fill light from the side
        let fill = SCNLight()
        fill.type = .directional
        fill.intensity = 80
        fill.color = UIColor(red: 0.9, green: 0.85, blue: 0.75, alpha: 1)
        let fillNode = SCNNode()
        fillNode.light = fill
        fillNode.eulerAngles = SCNVector3(-Float.pi / 6, -Float.pi / 3, 0)
        scene.rootNode.addChildNode(fillNode)
        
        // Load the 3D model for this customer type
        let name: String
        switch type {
        case .cowboy: name = "cowboy-standing"
        case .prospector: name = "prospector-standing"
        case .outlaw: name = "outlaw-standing"
        }
        
        guard let url = Bundle.main.url(forResource: name, withExtension: "usdz"),
              let modelScene = try? SCNScene(url: url) else {
            return view
        }
        
        // Add the model to the scene
        for child in modelScene.rootNode.childNodes {
            scene.rootNode.addChildNode(child)
        }
        
        // Position camera to view the character from slightly above
        let cameraNode = SCNNode()
        cameraNode.camera = SCNCamera()
        cameraNode.position = SCNVector3(0, 1.5, 3.0)
        cameraNode.look(at: SCNVector3(0, 1.0, 0))
        scene.rootNode.addChildNode(cameraNode)
        
        // Scale to fit the view nicely and center the model
        let bbox = scene.rootNode.boundingBox
        let height = bbox.max.y - bbox.min.y
        if height > 0 {
            let scale = 2.0 / height
            scene.rootNode.scale = SCNVector3(scale, scale, scale)
        }
        // Center the model horizontally and place feet on the ground
        let centerX = (bbox.min.x + bbox.max.x) / 2
        scene.rootNode.position = SCNVector3(-centerX, -bbox.min.y, 0)
        
        return view
    }
    
    func updateUIView(_ uiView: SCNView, context: Context) {
        // When served, tint the customer model warm/gold to show satisfaction
        // When not served, restore the original material
        if served {
            for child in uiView.scene?.rootNode.childNodes ?? [] {
                if child.geometry != nil {
                    child.geometry?.firstMaterial?.diffuse.contents = UIColor(red: 0.95, green: 0.85, blue: 0.55, alpha: 1)
                }
            }
        } else {
            // Restore original material by reloading the model with proper scaling
            let name: String
            switch type {
            case .cowboy: name = "cowboy-standing"
            case .prospector: name = "prospector-standing"
            case .outlaw: name = "outlaw-standing"
            }
            guard let url = Bundle.main.url(forResource: name, withExtension: "usdz"),
                  let modelScene = try? SCNScene(url: url) else { return }
            // Remove old children and add fresh model
            uiView.scene?.rootNode.childNodes.forEach { $0.removeFromParentNode() }
            for child in modelScene.rootNode.childNodes {
                uiView.scene?.rootNode.addChildNode(child)
            }
            // Re-apply the scaling and positioning logic
            let bbox = uiView.scene?.rootNode.boundingBox
            if let bbox = bbox {
                let height = bbox.max.y - bbox.min.y
                if height > 0 {
                    let scale = 1.8 / height
                    uiView.scene?.rootNode.scale = SCNVector3(scale, scale, scale)
                }
                let centerX = (bbox.min.x + bbox.max.x) / 2
                uiView.scene?.rootNode.position = SCNVector3(-centerX, -bbox.min.y, 0)
            }
        }
    }
}
