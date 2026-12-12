import SwiftUI
import SceneKit

struct SaloonView: View {
    @ObservedObject var game: GameState
    @ObservedObject var builder: BuilderState
    @State private var milestoneBanner: String = ""
    @State private var lastMilestone: Int = 0
    
    var body: some View {
        VStack(spacing: 12) {
            // Header with money and reputation
            HStack {
                CoinBadge(amount: game.state.money)
                Spacer()
                Text("Rep: \(Int(game.state.reputation))")
                    .font(.system(size: 13, design: .serif))
                    .foregroundColor(Palette.woodLight)
            }
            .padding(.horizontal)
            
            // Milestone celebration banner (fires when money milestones are hit)
            if !milestoneBanner.isEmpty {
                milestoneCelebration
            }
            
            // Event banner
            if let event = game.activeEvent {
                eventBanner(event)
            }
            
            // 3D saloon scene (the main visual)
            SaloonScene3D(game: game, builder: builder)
                .frame(height: 280)
                .padding(.horizontal)
            
            // Customer list with order bubbles
            ScrollView {
                VStack(spacing: 8) {
                    ForEach(game.customers) { customer in
                        CustomerAtBar(customer: customer, game: game)
                    }
                }
                .padding(.horizontal)
            }
            
            Spacer()
        }
        .padding(.vertical)
        .onChange(of: game.message) { newMessage in
            // Milestone messages fire the celebration banner
            if newMessage.contains("making a name for itself") {
                milestoneBanner = newMessage
            }
        }
    }
    
    func eventBanner(_ event: ActiveEvent) -> some View {
        HStack {
            Image(systemName: iconName(event.type))
                .foregroundColor(Palette.woodLight)
            Text(event.type.rawValue)
                .font(.system(size: 16, weight: .bold, design: .serif))
                .foregroundColor(Palette.woodLight)
            Spacer()
            Button("Handle") {
                game.handleEvent()
            }
            .font(.system(size: 13, weight: .semibold, design: .serif))
            .foregroundColor(Palette.woodLight)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Palette.woodDark)
            .cornerRadius(6)
            Text("\(Int(event.timeLeft))s")
                .font(.system(size: 12, design: .serif))
                .foregroundColor(Palette.woodLight.opacity(0.7))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [Palette.woodDark, Palette.woodDark.opacity(0.8)]),
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .strokeBorder(Palette.woodLight.opacity(0.3), lineWidth: 1)
        )
        .padding(.horizontal)
    }
    
    func iconName(_ event: GameEvent) -> String {
        switch event {
        case .barFight: return "exclamationmark.triangle.fill"
        case .cardGame: return "suit.spade.fill"
        case .sheriff: return "star.fill"
        case .rush: return "bolt.fill"
        }
    }
    
    /// Milestone celebration: a gold banner that slides in when a money
    /// milestone is reached, then fades away after 3 seconds.
    /// Watches game.message: when it announces a milestone, show the banner.
    var milestoneCelebration: some View {
        HStack(spacing: 10) {
            Image(systemName: "star.fill")
                .foregroundColor(Color(red: 0.92, green: 0.75, blue: 0.25))
            Text(milestoneBanner)
                .font(.system(size: 15, weight: .bold, design: .serif))
                .foregroundColor(Color(red: 0.98, green: 0.96, blue: 0.85))
            Spacer()
            Image(systemName: "sparkles")
                .foregroundColor(Color(red: 0.92, green: 0.75, blue: 0.25))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [Color(red: 0.55, green: 0.35, blue: 0.1), Color(red: 0.42, green: 0.27, blue: 0.15)]),
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .strokeBorder(Color(red: 0.92, green: 0.75, blue: 0.25), lineWidth: 1.5)
        )
        .padding(.horizontal)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                withAnimation(.easeOut(duration: 0.5)) {
                    milestoneBanner = ""
                }
            }
        }
    }
}

struct CustomerAtBar: View {
    let customer: Customer
    @ObservedObject var game: GameState
    
    var body: some View {
        HStack(spacing: 12) {
            // Customer icon (bigger, more charming)
            Customer3DModel(type: customer.type, served: customer.served)
                .frame(width: 80, height: 80)
                .background(Palette.woodDark.opacity(0.4))
                .cornerRadius(8)
            
            VStack(alignment: .leading, spacing: 6) {
                Text(customer.type.rawValue)
                    .font(.system(size: 15, weight: .semibold, design: .serif))
                    .foregroundColor(Palette.woodLight)
                
                // Patience display with better contrast
                HStack(spacing: 6) {
                    Text("Patience:")
                        .font(.system(size: 12, weight: .medium, design: .serif))
                        .foregroundColor(Palette.woodLight.opacity(0.8))
                    Text("\(Int(customer.patience))")
                        .font(.system(size: 14, weight: .bold, design: .serif))
                        .foregroundColor(Color(red: 0.92, green: 0.75, blue: 0.25))
                }
                
                // Order bubble
                OrderBubble(item: customer.order)
                
                // Patience bar
                PatienceBar(patience: customer.patience, maxPatience: customer.maxPatience)
            }
            
            Spacer()
            
            // Serve button
            if !customer.served {
                SaloonButton(title: "Serve", action: { game.serveCustomer(id: customer.id) })
            } else {
                Text("✓ Served")
                    .font(.system(size: 13, design: .serif))
                    .foregroundColor(.green)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [Palette.woodLight.opacity(0.3), Palette.woodLight.opacity(0.15)]),
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(Palette.woodDark.opacity(0.6), lineWidth: 1.5)
        )
        .shadow(color: Palette.woodDark.opacity(0.3), radius: 3, x: 0, y: 1)
    }
}

struct Customer3DModel: View {
    let type: CustomerType
    let served: Bool
    
    var body: some View {
        CustomerArt(type: type, served: served)
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [Color(red: 0.35, green: 0.25, blue: 0.15), Color(red: 0.25, green: 0.18, blue: 0.10)]),
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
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
        // Cache original colors on first update, then apply tint if served
        if context.coordinator.originalColors.isEmpty {
            for child in uiView.scene?.rootNode.childNodes ?? [] {
                if child.geometry != nil, let mat = child.geometry?.firstMaterial {
                    context.coordinator.originalColors[ObjectIdentifier(child)] = mat.diffuse.contents
                }
            }
        }
        
        if served {
            // Apply warm/gold tint to show satisfaction
            for child in uiView.scene?.rootNode.childNodes ?? [] {
                if child.geometry != nil {
                    child.geometry?.firstMaterial?.diffuse.contents = UIColor(red: 0.95, green: 0.85, blue: 0.55, alpha: 1)
                }
            }
        } else {
            // Restore original colors when not served
            for child in uiView.scene?.rootNode.childNodes ?? [] {
                if child.geometry != nil, let original = context.coordinator.originalColors[ObjectIdentifier(child)] {
                    child.geometry?.firstMaterial?.diffuse.contents = original
                }
            }
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    class Coordinator {
        var originalColors: [ObjectIdentifier: Any] = [:]
    }
}