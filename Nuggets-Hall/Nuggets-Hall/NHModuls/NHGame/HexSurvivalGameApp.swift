//
//  HexSurvivalGameApp.swift
//  Nuggets-Hall
//
//

import SwiftUI
import SpriteKit

// MARK: - Game UI (SwiftUI overlay + SpriteView)

struct GameRootView: View {
    @StateObject private var vm = GameViewModel()
    @State private var isPaused = false
    @State private var simSpeed: Double = 1.0
    @State private var showingWinBanner = false
    @StateObject private var shopVM = CPShopViewModel()
    var body: some View {
        ZStack {
            Image(.gameBgNH)
                    .resizable()
                    .ignoresSafeArea()
            
            // SpriteKit scene
            TransparentSpriteView(scene: vm.scene)
                .ignoresSafeArea()
                .onReceive(vm.scene.$didWin) { win in
                    if win { showingWinBanner = true }
                }
                .onAppear {
                    vm.configureScene(speed: simSpeed, paused: isPaused)
                }
            
            // SwiftUI overlay controls
            VStack {
                // Top bar
                HStack(spacing: 12) {
                    // Pause / Play
                    Button(action: {
                        isPaused.toggle()
                        vm.setPaused(isPaused)
                    }) {
                        Label(isPaused ? "Play" : "Pause",
                              systemImage: isPaused ? "play.fill" : "pause.fill")
                            .font(.headline)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
                    }
                    
                    // Speed
                    Menu {
                        Button("0.5×") { simSpeed = 0.5; vm.setSpeed(simSpeed) }
                        Button("1×")   { simSpeed = 1.0; vm.setSpeed(simSpeed) }
                        Button("1.5×") { simSpeed = 1.5; vm.setSpeed(simSpeed) }
                        Button("2×")   { simSpeed = 2.0; vm.setSpeed(simSpeed) }
                    } label: {
                        Label("\(simSpeed, specifier: "%.1f")×", systemImage: "tortoise.fill")
                            .font(.headline)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
                    }
                    
                    Spacer()
                    
                    // Selected base quick actions
                    if let sel = vm.scene.selectedBase {
                        HStack(spacing: 8) {
                            Text("\(sel.owner.emoji) Base • \(Int(sel.garrison))")
                                .font(.subheadline).bold()
                                .padding(.horizontal, 10).padding(.vertical, 6)
                                .background(.ultraThinMaterial, in: Capsule())
                            
                            Button {
                                vm.sendAllFromSelected()
                            } label: {
                                Label("Send All", systemImage: "paperplane.fill")
                                    .font(.subheadline)
                                    .padding(.horizontal, 10).padding(.vertical, 6)
                                    .background(.ultraThinMaterial, in: Capsule())
                            }
                            
                            Button {
                                vm.upgradeSelectedBase()
                            } label: {
                                Label("Upgrade", systemImage: "arrow.up.circle.fill")
                                    .font(.subheadline)
                                    .padding(.horizontal, 10).padding(.vertical, 6)
                                    .background(.ultraThinMaterial, in: Capsule())
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                
                Spacer()
                
                // Bottom bar: status + actions
                HStack {
                    StatusPill(title: "You", value: vm.playerSummary, color: .green)
                    StatusPill(title: "Enemy", value: vm.enemySummary, color: .red)
                    Spacer()
                    Button {
                        vm.resetLevel()
                        showingWinBanner = false
                        isPaused = false
                    } label: {
                        Label("Restart", systemImage: "arrow.counterclockwise")
                            .font(.headline)
                            .padding(.horizontal, 12).padding(.vertical, 8)
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
                    }
                }
                .padding([.horizontal, .bottom], 16)
            }
            
            // Win banner
            if showingWinBanner {
                VStack(spacing: 12) {
                    Text("🎉 Победа!")
                        .font(.largeTitle).bold()
                    Text("Все вражеские базы захвачены.")
                        .font(.headline)
                    HStack(spacing: 10) {
                        Button("Продолжить") {
                            showingWinBanner = false
                        }
                        .padding(.horizontal, 14).padding(.vertical, 8)
                        .background(.ultraThinMaterial, in: Capsule())
                        
                        Button("Рестарт") {
                            vm.resetLevel()
                            showingWinBanner = false
                            isPaused = false
                        }
                        .padding(.horizontal, 14).padding(.vertical, 8)
                        .background(.ultraThinMaterial, in: Capsule())
                    }
                }
                .padding(20)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
                .shadow(radius: 12)
            }
        }
    }
}

private struct GradientBackground: View {
    var body: some View {
        LinearGradient(
            colors: [
                Color(#colorLiteral(red: 0.10, green: 0.12, blue: 0.22, alpha: 1)), // тёмный синий сверху
                Color(#colorLiteral(red: 0.17, green: 0.08, blue: 0.29, alpha: 1)), // фиолетовый
                Color(#colorLiteral(red: 0.05, green: 0.09, blue: 0.17, alpha: 1))  // тёмный низ
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .overlay( // лёгкий бликовый слой
            RadialGradient(
                gradient: Gradient(colors: [
                    Color.white.opacity(0.10),
                    Color.clear
                ]),
                center: .center,
                startRadius: 0,
                endRadius: 800
            )
        )
    }
}

struct StatusPill: View {
    let title: String
    let value: String
    let color: Color
    var body: some View {
        HStack(spacing: 8) {
            Circle().fill(color).frame(width: 10, height: 10)
            Text("\(title): \(value)")
                .font(.subheadline).bold()
        }
        .padding(.horizontal, 12).padding(.vertical, 8)
        .background(.ultraThinMaterial, in: Capsule())
    }
}

// MARK: - ViewModel thin wrapper

final class GameViewModel: ObservableObject {
    let scene: HexScene = {
        let s = HexScene(size: UIScreen.main.bounds.size)
        s.scaleMode = .resizeFill
        return s
    }()
    var playerSummary: String { scene.summary(for: .player) }
    var enemySummary: String  { scene.summary(for: .enemy)  }
    
    func configureScene(speed: Double, paused: Bool) {
        scene.setSimulationSpeed(speed)
        scene.isPaused = paused
    }
    func setPaused(_ flag: Bool) { scene.isPaused = flag }
    func setSpeed(_ speed: Double) { scene.setSimulationSpeed(speed) }
    func sendAllFromSelected() { scene.sendAllFromSelectedBase() }
    func upgradeSelectedBase() { scene.upgradeSelectedBase() }
    func resetLevel() { scene.resetLevel() }
}

// MARK: - Game Core (SpriteKit)

// Owners/factions
enum Owner: Int {
    case neutral = 0, player = 1, enemy = 2
    var color: SKColor {
        switch self {
        case .neutral: return .gray
        case .player:  return .systemBlue
        case .enemy:   return .systemRed   
        }
    }
    var emoji: String { self == .player ? "🔵" : (self == .enemy ? "🔴" : "⚪️") }
    var imageName: String {
        switch self {
        case .neutral: return "base_neutral"
        case .player:  return "base_blue"
        case .enemy:   return "base_red"
        }
    }
    
    var tankImageName: String {
        switch self {
        case .neutral: return "tank_neutral"
        case .player:  return "tank_blue"
        case .enemy:   return "tank_red"
        }
    }
}

// Axial hex coordinates (pointy-topped)
struct Axial: Hashable {
    var q: Int
    var r: Int
    static let directions: [Axial] = [
        Axial(q: +1, r: 0), Axial(q: +1, r: -1), Axial(q: 0, r: -1),
        Axial(q: -1, r: 0), Axial(q: -1, r: +1), Axial(q: 0, r: +1)
    ]
    func neighbor(_ dir: Int) -> Axial {
        let d = Axial.directions[(dir % 6 + 6) % 6]
        return Axial(q: q + d.q, r: r + d.r)
    }
    func distance(to b: Axial) -> Int {
        // cube distance
        let x1 = q, z1 = r, y1 = -x1 - z1
        let x2 = b.q, z2 = b.r, y2 = -x2 - z2
        return max(abs(x1-x2), abs(y1-y2), abs(z1-z2))
    }
}

// Hex <-> pixel (pointy top)
struct HexLayout {
    let hexSize: CGFloat
    let origin: CGPoint

    // pointy-top axial -> pixel
    func hexToPixel(_ h: Axial) -> CGPoint {
        let q = CGFloat(h.q)
        let r = CGFloat(h.r)

        // Предвычисленные CGFloat-константы
        let rt3: CGFloat = CGFloat(3).squareRoot()          // √3
        let rt3_over_2: CGFloat = rt3 * 0.5                 // √3 / 2
        let three_over_2: CGFloat = 1.5                     // 3/2

        let xPart = rt3 * q + rt3_over_2 * r
        let yPart = three_over_2 * r

        let x = hexSize * xPart + origin.x
        let y = hexSize * yPart + origin.y
        return CGPoint(x: x, y: y)
    }

    // pixel -> axial (с аккуратными CGFloat-константами)
    func pixelToHex(_ p: CGPoint) -> Axial {
        let rt3: CGFloat = CGFloat(3).squareRoot()
        let one_over_3: CGFloat = 1.0 / 3.0
        let two_over_3: CGFloat = 2.0 / 3.0
        let rt3_over_3: CGFloat = rt3 * one_over_3

        // нормализуем в "единицы гекса"
        let nx = (p.x - origin.x) / hexSize
        let ny = (p.y - origin.y) / hexSize

        let qf = rt3_over_3 * nx - one_over_3 * ny
        let rf = two_over_3 * ny
        return cubeRound(q: qf, r: rf)
    }

    private func cubeRound(q: CGFloat, r: CGFloat) -> Axial {
        let x = q, z = r, y = -x - z
        var rx = round(x), ry = round(y), rz = round(z)
        let dx = abs(rx - x), dy = abs(ry - y), dz = abs(rz - z)
        if dx > dy && dx > dz { rx = -ry - rz }
        else if dy > dz       { ry = -rx - rz }
        else                  { rz = -rx - ry }
        return Axial(q: Int(rx), r: Int(rz))
    }
}

// Base node
final class BaseNode: SKNode {
    var coord: Axial
    var owner: Owner { didSet { refreshStyle() } }
    var garrison: CGFloat { didSet { garrison = max(0, garrison); updateLabel() } }
    var level: Int = 1 { didSet { refreshStyle() } }

    let ring  = SKShapeNode(circleOfRadius: 32)
    private let label = SKLabelNode(fontNamed: "Menlo")
    private let icon  = SKSpriteNode(color: .clear, size: CGSize(width: 56, height: 56)) // ⬅️ картинка

    init(coord: Axial, owner: Owner, garrison: CGFloat) {
        self.coord = coord; self.owner = owner; self.garrison = garrison
        super.init()
        isUserInteractionEnabled = false

        ring.lineWidth = 3
        ring.strokeColor = owner.color.withAlphaComponent(0.7)
        ring.fillColor = .clear
        ring.zPosition = 1

        label.fontSize = 12
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .center
        label.fontColor = .white
        label.zPosition = 3

        icon.zPosition = 2
        addChild(icon)
        addChild(ring)
        addChild(label)
        refreshStyle()
        updateLabel()
    }
    required init?(coder: NSCoder) { fatalError() }

    func productionPerSecond() -> CGFloat { 5.0 * (1.0 + 0.15 * CGFloat(level - 1)) }
    func upgradeCost() -> CGFloat { CGFloat(level * 50) }

    func refreshStyle() {
        ring.strokeColor = owner.color.withAlphaComponent(0.7)
        icon.texture = SKTexture(imageNamed: owner.imageName)
        icon.colorBlendFactor = 0 // на случай однотонного плейсхолдера
    }
    private func updateLabel() { label.text = "\(Int(garrison))" }
}

// Simple unit "dot"
final class UnitNode: SKShapeNode {
    var owner: Owner
    var velocity: CGVector = .zero
    var targetPoint: CGPoint
    init(owner: Owner, at: CGPoint, target: CGPoint) {
        self.owner = owner
        self.targetPoint = target
        super.init()
        let radius: CGFloat = 4
        self.path = CGPath(ellipseIn: CGRect(x: -radius, y: -radius, width: radius*2, height: radius*2), transform: nil)
        self.fillColor = owner.color
        self.strokeColor = .clear
        self.position = at
        self.zPosition = 2
    }
    required init?(coder: NSCoder) { fatalError() }
}

// Squad line indicator (drag arrow)
final class ArrowNode: SKShapeNode {
    func update(from: CGPoint, to: CGPoint) {
        let path = CGMutablePath()
        path.move(to: from)
        path.addLine(to: to)
        self.path = path
        self.lineWidth = 2
        self.strokeColor = .white.withAlphaComponent(0.8)
        self.zPosition = 5
    }
}

// Main Scene
final class HexScene: SKScene {
    // Public binding for win banner
    @Published var didWin: Bool = false
    
    // Layout
    private var layout: HexLayout!
    private let gridRadius = 6 // hex radius (map size)
    private var hexLayer = SKNode()
    private var hexCells: [Axial: SKShapeNode] = [:]
    private var needsInitialLayout = true

    // Entities
    private(set) var bases: [BaseNode] = []
    var selectedBase: BaseNode?
    
    // Dragging
    private var dragArrow: ArrowNode?
    
    // Simulation
    private var lastUpdate: TimeInterval = 0
    private var accumulator: TimeInterval = 0
    private let fixedDt: TimeInterval = 1.0/60.0
    private var productionTimer: TimeInterval = 0
    
    // Win check
    private var victoryShown = false
    
    // MARK: Scene lifecycle
    override func didMove(to view: SKView) {
        rebuildLayoutAndRedraw()
        scheduleRelayoutIfReady()
    }
    
    override func didChangeSize(_ oldSize: CGSize) {
        super.didChangeSize(oldSize)
        scheduleRelayoutIfReady()
    }
    
    func resetLevel() {
        removeAllChildren()
        bases.removeAll()
        didWin = false
        victoryShown = false
        dragArrow = nil
        selectedBase = nil
        hexLayer = SKNode()
        addChild(hexLayer)
        backgroundColor = SKColor(white: 0.08, alpha: 1.0)
        layout = HexLayout(hexSize: 34, origin: CGPoint(x: size.width/2, y: size.height/2))
        buildGrid()
        spawnInitialBases()
        drawBases()
        recolorTerritories()
        scheduleRelayoutIfReady()
    }
    
    // MARK: Grid
    private func buildGrid() {
        hexCells.removeAll()
        let g = SKNode(); g.zPosition = 0
        for q in -gridRadius...gridRadius {
            for r in max(-gridRadius, -q-gridRadius)...min(gridRadius, -q+gridRadius) {
                let axial = Axial(q: q, r: r)
                let p = layout.hexToPixel(axial)
                let hexPath = hexPolygonPath(center: .zero, radius: layout.hexSize - 1)
                let node = SKShapeNode(path: hexPath)
                node.position = p
                node.lineWidth = 0.8
                node.strokeColor = SKColor.white.withAlphaComponent(0.5)
                node.fillColor = SKColor.white.withAlphaComponent(0.3)
                g.addChild(node)
                hexCells[axial] = node
            }
        }
        hexLayer.addChild(g)
    }
    
    private func fittedHexSize(for radius: Int, in size: CGSize, padding: CGFloat) -> CGFloat {
        // Для pointy-top:
        // Ширина в гекс-единицах: √3 * (D - 1) + 2, где D = 2R + 1
        // Высота в гекс-единицах: 1.5 * (D - 1) + 2
        let D = CGFloat(2 * radius + 1)
        let unitsW = CGFloat(3).squareRoot() * (D - 1) + 2.0
        let unitsH = 1.5 * (D - 1) + 2.0

        let maxW = max(size.width - 2 * padding, 100)   // защита от нуля
        let maxH = max(size.height - 2 * padding, 100)

        let hexW = maxW / unitsW
        let hexH = maxH / unitsH
        return min(hexW, hexH)
    }
    
    private func rebuildLayoutAndRedraw() {
        removeAllChildren()
        bases.removeAll()
        didWin = false
        victoryShown = false
        dragArrow = nil
        selectedBase = nil

        hexLayer = SKNode()
        addChild(hexLayer)
        backgroundColor = .clear
        
        // 👇 новый расчёт hexSize, чтобы всё влезло
        let padding: CGFloat = 16
        let hexSize = fittedHexSize(for: gridRadius, in: size, padding: padding)
        layout = HexLayout(hexSize: hexSize, origin: CGPoint(x: size.width/2, y: size.height/2))

        buildGrid()
        spawnInitialBases()
        drawBases()
        recolorTerritories()
    }
    
    private func hexPolygonPath(center: CGPoint, radius: CGFloat) -> CGPath {
        let path = CGMutablePath()
        for i in 0..<6 {
            let angle = CGFloat.pi/180 * (60 * CGFloat(i) - 30) // pointy top
            let x = center.x + radius * cos(angle)
            let y = center.y + radius * sin(angle)
            if i == 0 { path.move(to: CGPoint(x: x, y: y)) }
            else { path.addLine(to: CGPoint(x: x, y: y)) }
        }
        path.closeSubpath()
        return path
    }
    
    // MARK: Bases
    private func spawnInitialBases() {
        // Player corner, enemy corner, a couple of neutrals
        let playerC = Axial(q: -gridRadius+2, r: +gridRadius-3)
        let enemyC  = Axial(q: +gridRadius-2, r: -gridRadius+3)
        let neutral1 = Axial(q: 0, r: 0)
        let neutral2 = Axial(q: 2, r: 2)
        let neutral3 = Axial(q: -3, r: 1)
        
        bases.append(BaseNode(coord: playerC, owner: .player, garrison: 50))
        bases.append(BaseNode(coord: enemyC,  owner: .enemy,  garrison: 50))
        bases.append(BaseNode(coord: neutral1, owner: .neutral, garrison: 20))
        bases.append(BaseNode(coord: neutral2, owner: .neutral, garrison: 25))
        bases.append(BaseNode(coord: neutral3, owner: .neutral, garrison: 30))
    }
    
    private func drawBases() {
        for base in bases {
            let pos = layout.hexToPixel(base.coord)
            base.position = pos
            base.zPosition = 3
            addChild(base)
        }
        
        recolorTerritories()
    }
    
    // MARK: Touch handling (select + drag to send)
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let t = touches.first else { return }
        let p = t.location(in: self)
        if let base = baseAt(point: p) {
            // select
            selectedBase = base
            pulse(base: base)
            dragArrow = ArrowNode()
            addChild(dragArrow!)
            dragArrow?.update(from: base.position, to: p)
        } else {
            selectedBase = nil
        }
    }
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let t = touches.first, let sel = selectedBase else { return }
        let p = t.location(in: self)
        dragArrow?.update(from: sel.position, to: p)
    }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let t = touches.first, let sel = selectedBase else {
            dragArrow?.removeFromParent(); dragArrow = nil
            return
        }
        let p = t.location(in: self)
        dragArrow?.removeFromParent(); dragArrow = nil
        
        // target either a base or a hex cell point
        if let targetBase = baseAt(point: p), targetBase !== sel {
            sendAll(from: sel, toBase: targetBase)
        } else {
            // free point on map
            sendAll(from: sel, toPoint: p)
        }
    }
    
    private func pulse(base: BaseNode) {
        base.setScale(1.0)
        let up = SKAction.scale(to: 1.1, duration: 0.08)
        let down = SKAction.scale(to: 1.0, duration: 0.08)
        base.run(.sequence([up, down]))
    }
    
    private func baseAt(point: CGPoint) -> BaseNode? {
        // simple hit by distance
        let radius: CGFloat = 30
        return bases.first(where: { $0.position.distance(to: point) <= radius })
    }
    
    // MARK: Sending units
    func sendAll(from: BaseNode, toBase: BaseNode) {
        guard from.owner != .neutral, from.garrison >= 1 else { return }
        let amount = Int(from.garrison)
        from.garrison = 0
        spawnTank(owner: from.owner, count: amount, from: from.position, to: toBase.position, captureTarget: toBase)
    }

    func sendAll(from: BaseNode, toPoint: CGPoint) {
        guard from.owner != .neutral, from.garrison >= 1 else { return }
        let amount = Int(from.garrison)
        from.garrison = 0
        spawnTank(owner: from.owner, count: amount, from: from.position, to: toPoint, captureTarget: nil)
    }
    
    func sendAllFromSelectedBase() {
        guard let sel = selectedBase, sel.owner != .neutral, sel.garrison > 1 else { return }
        // by default to nearest enemy base
        if let enemy = bases
            .filter({ $0.owner == .enemy })
            .min(by: { $0.position.distance(to: sel.position) < $1.position.distance(to: sel.position) }) {
            sendAll(from: sel, toBase: enemy)
        }
    }
    func upgradeSelectedBase() {
        guard let sel = selectedBase else { return }
        let cost = sel.upgradeCost()
        // spend garrison as "resource"
        if sel.garrison >= cost {
            sel.garrison -= cost
            sel.level = min(sel.level + 1, 5)
            // visual ring blink
            let old = sel.ring.lineWidth
            sel.ring.run(.sequence([
                .customAction(withDuration: 0.12, actionBlock: { n, _ in (n as? SKShapeNode)?.lineWidth = 6 }),
                .wait(forDuration: 0.12),
                .customAction(withDuration: 0.12, actionBlock: { n, _ in (n as? SKShapeNode)?.lineWidth = old })
            ]))
        }
    }
    
    private func spawnSquad(owner: Owner, count: Int, from: CGPoint, to: CGPoint, captureTarget: BaseNode?) {
        let speed: CGFloat = 70 // pts/s
        for i in 0..<count {
            let jitter = CGVector(dx: CGFloat.random(in: -6...6), dy: CGFloat.random(in: -6...6))
            let start = CGPoint(x: from.x + jitter.dx, y: from.y + jitter.dy)
            let unit = UnitNode(owner: owner, at: start, target: to)
            addChild(unit)
            // compute velocity
            let dir = CGVector(dx: to.x - start.x, dy: to.y - start.y).normalized()
            unit.velocity = CGVector(dx: dir.dx * speed, dy: dir.dy * speed)
            // tag target base (if any) via name
            if let base = captureTarget {
                unit.name = "TOBASE:\(bases.firstIndex { $0 === base } ?? -1)"
            } else {
                unit.name = "FREE"
            }
        }
    }
    
    // MARK: Update loop
    override func update(_ currentTime: TimeInterval) {
        if lastUpdate == 0 { lastUpdate = currentTime }
        var dt = currentTime - lastUpdate
        lastUpdate = currentTime
        dt = min(dt, 1.0/15.0) // clamp
        
        accumulator += dt
        while accumulator >= fixedDt {
            stepSimulation(fixedDt)
            accumulator -= fixedDt
        }
    }
    
    private func stepSimulation(_ dt: TimeInterval) {
        // ДВИГАЕМ ТАНКИ
        let tanks = children.compactMap { $0 as? TankNode }

        for t in tanks {
            t.position.x += t.velocity.dx * CGFloat(dt)
            t.position.y += t.velocity.dy * CGFloat(dt)

            // прибытие к цели
            if t.position.distance(to: t.targetPoint) < 12 {
                if let idx = t.targetBaseIndex, bases.indices.contains(idx) {
                    resolveTankArrival(tank: t, to: bases[idx])
                }
                t.removeFromParent()
                continue
            }
        }

        // СТОЛКНОВЕНИЯ ТАНКОВ (пакетный бой)
        // Простая O(n^2) проверка — нормально для небольших количеств
        let collideDist: CGFloat = 28
        var toRemove = Set<TankNode>()

        for i in 0..<tanks.count {
            let a = tanks[i]
            if toRemove.contains(a) || a.parent == nil { continue }
            for j in (i+1)..<tanks.count {
                let b = tanks[j]
                if toRemove.contains(b) || b.parent == nil { continue }
                if a.owner == b.owner { continue }
                if a.position.distance(to: b.position) <= collideDist {
                    // пакетный размен
                    if a.count > b.count {
                        a.count -= b.count
                        toRemove.insert(b)
                    } else if b.count > a.count {
                        b.count -= a.count
                        toRemove.insert(a)
                    } else {
                        // равны — оба исчезают
                        toRemove.insert(a); toRemove.insert(b)
                    }
                }
            }
        }
        toRemove.forEach { $0.removeFromParent() }

        // ПРОИЗВОДСТВО
        productionTimer += dt
        if productionTimer >= 0.2 {
            productionTimer = 0
            for b in bases { b.garrison += b.productionPerSecond() / 5.0 }
            enemyAI()
        }

        // ПОБЕДА
        if !victoryShown && !bases.contains(where: { $0.owner == .enemy }) {
            victoryShown = true
            didWin = true
        }
    }
    
    private func enemyAI() {
        guard let source = bases.filter({ $0.owner == .enemy && $0.garrison > 10 }).max(by: { $0.garrison < $1.garrison }) else { return }
        // choose nearest player/neutral base
        let targets = bases.filter { $0.owner != .enemy }
        guard let target = targets.min(by: { $0.position.distance(to: source.position) < $1.position.distance(to: source.position) }) else { return }
        if Int.random(in: 0..<4) == 0 { // about once per second
            sendAll(from: source, toBase: target)
        }
    }
    
    private func resolveTankArrival(tank: TankNode, to base: BaseNode) {
        if base.owner == tank.owner {
            base.garrison += CGFloat(tank.count)
            return
        }
        // штурм
        let attack = tank.count
        let remainingDef = Int(max(0, Int(base.garrison) - attack))
        if remainingDef == 0 {
            // захват: остаток атаки становится гарнизоном
            let overflow = max(0, attack - Int(base.garrison))
            base.owner = tank.owner
            base.garrison = CGFloat(max(1, overflow)) // минимум 1
            base.refreshStyle()
            recolorTerritories()
        } else {
            base.garrison = CGFloat(remainingDef)
        }
    }
    
    private func spawnTank(owner: Owner, count: Int, from: CGPoint, to: CGPoint, captureTarget: BaseNode?) {
        let idx = captureTarget.flatMap { target in
            bases.firstIndex(where: { $0 === target })
        }
        let jitter = CGVector(dx: CGFloat.random(in: -6...6), dy: CGFloat.random(in: -6...6))
        let start = CGPoint(x: from.x + jitter.dx, y: from.y + jitter.dy)
        let tank = TankNode(owner: owner, count: count, at: start, target: to, targetBaseIndex: idx)
        addChild(tank)
    }
    
    private func parseTargetBaseIndex(from name: String?) -> Int? {
        guard let name, name.starts(with: "TOBASE:") else { return nil }
        let idxStr = name.replacingOccurrences(of: "TOBASE:", with: "")
        return Int(idxStr)
    }
    
    private func applyArrival(unit: UnitNode, to base: BaseNode) {
        if base.owner == unit.owner {
            base.garrison += 1
        } else {
            base.garrison -= 1
            // capture check
            if base.garrison <= 0 {
                base.owner = unit.owner
                base.garrison = abs(base.garrison) + 1 // remaining attackers become new garrison
                // small flash
                let flash = SKAction.sequence([
                    .customAction(withDuration: 0.05, actionBlock: { n, _ in (n as? SKShapeNode)?.fillColor = .white }),
                    .wait(forDuration: 0.05),
                    .run { base.refreshStyle() }
                ])
                base.children.compactMap { $0 as? SKShapeNode }.forEach { $0.run(flash) }
            }
        }
        
        recolorTerritories()
    }
    
    // MARK: Utilities
    func setSimulationSpeed(_ speed: Double) {
        speedMultiplier = speed
    }
    private var speedMultiplier: Double = 1.0 {
        didSet { self.speed = speedMultiplier }
    }
    
    func summary(for owner: Owner) -> String {
        let owned = bases.filter { $0.owner == owner }
        let totalGar = owned.reduce(0) { $0 + Int($1.garrison) }
        return "Bases \(owned.count) • Units \(totalGar)"
    }
    
    private func recolorTerritories() {
        // Сброс
        for node in hexCells.values {
            node.fillColor = SKColor.white.withAlphaComponent(0.1)
        }
        // Для синих/красных баз прокрасим кольца радиуса 1 и 2
        for b in bases where b.owner != .neutral {
            let baseColor = b.owner.color
            let c = b.coord
            // радиус 1
            neighbors(of: c, radius: 1).forEach { axial in
                if let node = hexCells[axial] {
                    node.fillColor = baseColor.withAlphaComponent(1)
                }
            }
            // радиус 2 — более слабый
            neighbors(of: c, radius: 2).forEach { axial in
                if let node = hexCells[axial] {
                    // Не перезатираем, если уже окрашено ближним кольцом
                    if node.fillColor == SKColor.white.withAlphaComponent(0.1) {
                        node.fillColor = baseColor.withAlphaComponent(0.9)
                    }
                }
            }
        }
    }

    private func neighbors(of c: Axial, radius: Int) -> [Axial] {
        guard radius > 0 else { return [] }
        var res: [Axial] = []
        for dq in -radius...radius {
            for dr in max(-radius, -dq - radius)...min(radius, -dq + radius) {
                let a = Axial(q: c.q + dq, r: c.r + dr)
                if a != c && a.distance(to: c) == radius { res.append(a) }
            }
        }
        return res
    }
    
    private func scheduleRelayoutIfReady() {
        // ждём пока size станет положительным
        guard size.width > 1, size.height > 1 else {
            needsInitialLayout = true
            return
        }
        guard needsInitialLayout else {
            // уже было — просто пересоберём при реальном ресайзе
            rebuildLayoutAndRedraw()
            return
        }
        needsInitialLayout = false
        rebuildLayoutAndRedraw()
    }
}

final class TankNode: SKNode {
    var owner: Owner
    var count: Int { didSet { count = max(0, count); label.text = "\(count)" } }
    var velocity: CGVector = .zero
    var targetPoint: CGPoint
    var targetBaseIndex: Int?  // если идём на базу

    private let sprite: SKSpriteNode
    private let label: SKLabelNode

    init(owner: Owner, count: Int, at: CGPoint, target: CGPoint, targetBaseIndex: Int?) {
        self.owner = owner
        self.count = max(0, count)
        self.targetPoint = target
        self.targetBaseIndex = targetBaseIndex

        // текстура танка
        self.sprite = SKSpriteNode(texture: SKTexture(imageNamed: owner.tankImageName))
        self.sprite.size = CGSize(width: 60, height: 38) // подгони под свой арт
        self.sprite.zPosition = 10

        // бейдж с числом
        self.label = SKLabelNode(fontNamed: "Menlo-Bold")
        self.label.fontSize = 14
        self.label.fontColor = .white
        self.label.verticalAlignmentMode = .center
        self.label.horizontalAlignmentMode = .center
        self.label.zPosition = 11

        super.init()
        self.position = at
        addChild(sprite)

        // тёмная подложка для читаемости цифры
        let badge = SKShapeNode(rectOf: CGSize(width: 28, height: 18), cornerRadius: 4)
        badge.fillColor = SKColor.black.withAlphaComponent(0.5)
        badge.strokeColor = .clear
        badge.zPosition = 10.5
        badge.position = CGPoint(x: 0, y: sprite.size.height * 0.35)
        addChild(badge)

        label.text = "\(self.count)"
        label.position = badge.position
        addChild(label)

        // поворот по направлению
        let dir = CGVector(dx: target.x - at.x, dy: target.y - at.y)
        let angle = atan2(dir.dy, dir.dx)
        sprite.zRotation = angle

        // скорость
        let speed: CGFloat = 80 // pts/s
        let n = dir.normalized()
        self.velocity = CGVector(dx: n.dx * speed, dy: n.dy * speed)
    }

    required init?(coder: NSCoder) { fatalError() }
}

// MARK: - Helpers

private extension CGPoint {
    func distance(to p: CGPoint) -> CGFloat {
        hypot(x - p.x, y - p.y)
    }
}

private extension CGVector {
    func normalized() -> CGVector {
        let l = hypot(dx, dy)
        return l > 0 ? CGVector(dx: dx/l, dy: dy/l) : .zero
    }
}


#Preview {
    GameRootView()
}
