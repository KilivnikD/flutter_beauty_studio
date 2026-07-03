import ARKit
import Flutter
import GLTFSceneKit
import SceneKit
import UIKit

final class GlassesARViewController: UIViewController, ARSCNViewDelegate, ARSessionDelegate {
  private enum Placement {
    static let glassesWidthToEyeDistanceRatio: Float = 1.96
    static let minimumGlassesWidth: Float = 0.105
    static let horizontalOffsetToEyeDistanceRatio: Float = -0.03
    static let verticalOffsetToEyeDistanceRatio: Float = 0.00
    static let forwardOffsetToEyeDistanceRatio: Float = -0.18
  }

  private let sceneView = ARSCNView(frame: .zero)
  private let closeButton = UIButton(type: .system)
  private let statusLabel = UILabel()
  private var glassesTemplateNode: SCNNode?
  private var statusOverride: String?

  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = .black
    setupSceneView()
    setupOverlay()
    loadGlassesModel()
    updateStatus()
  }

  override func viewWillAppear(_ animated: Bool) {
    super.viewWillAppear(animated)
    startSessionIfPossible()
  }

  override func viewWillDisappear(_ animated: Bool) {
    super.viewWillDisappear(animated)
    sceneView.session.pause()
  }

  private func setupSceneView() {
    sceneView.translatesAutoresizingMaskIntoConstraints = false
    sceneView.delegate = self
    sceneView.session.delegate = self
    sceneView.automaticallyUpdatesLighting = true
    sceneView.autoenablesDefaultLighting = true
    sceneView.antialiasingMode = .multisampling4X
    sceneView.preferredFramesPerSecond = 60
    sceneView.scene = SCNScene()
    sceneView.backgroundColor = .black
    view.addSubview(sceneView)

    NSLayoutConstraint.activate([
      sceneView.topAnchor.constraint(equalTo: view.topAnchor),
      sceneView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      sceneView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      sceneView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
    ])
  }

  private func setupOverlay() {
    closeButton.translatesAutoresizingMaskIntoConstraints = false
    closeButton.setTitle("Закрыть", for: .normal)
    closeButton.setTitleColor(.white, for: .normal)
    closeButton.backgroundColor = UIColor.black.withAlphaComponent(0.45)
    closeButton.layer.cornerRadius = 14
    closeButton.contentEdgeInsets = UIEdgeInsets(top: 10, left: 14, bottom: 10, right: 14)
    closeButton.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)

    statusLabel.translatesAutoresizingMaskIntoConstraints = false
    statusLabel.isHidden = true

    view.addSubview(closeButton)

    NSLayoutConstraint.activate([
      closeButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
      closeButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
    ])
  }

  private func loadGlassesModel() {
    guard let modelURL = resolveGlassesModelURL() else {
      statusOverride = "Файл glasses.glb не найден в bundle."
      updateStatus()
      return
    }

    do {
      let source = GLTFSceneSource(url: modelURL, options: nil)
      let scene = try source.scene(options: nil)
      let root = SCNNode()
      for child in scene.rootNode.childNodes {
        root.addChildNode(child.clone())
      }

      guard !root.childNodes.isEmpty else {
        statusOverride = "Модель glasses.glb загружена, но не содержит геометрию."
        updateStatus()
        return
      }

      normalizeModel(root)
      configureMaterials(in: root)
      glassesTemplateNode = root.clone()
      statusOverride = nil
      updateStatus()
    } catch {
      statusOverride = "Не удалось загрузить glasses.glb: \(error.localizedDescription)"
      updateStatus()
    }
  }

  private func startSessionIfPossible() {
    guard ARFaceTrackingConfiguration.isSupported else {
      statusOverride = "AR face tracking не поддерживается на этом iPhone. Нужен TrueDepth camera."
      updateStatus()
      return
    }

    guard glassesTemplateNode != nil else {
      updateStatus()
      return
    }

    let configuration = ARFaceTrackingConfiguration()
    configuration.isLightEstimationEnabled = true
    sceneView.session.run(configuration, options: [.resetTracking, .removeExistingAnchors])
    statusOverride = nil
    updateStatus()
  }

  private func updateStatus() {
    statusLabel.text = nil
  }

  @objc private func closeTapped() {
    dismiss(animated: true)
  }

  func renderer(
    _ renderer: SCNSceneRenderer,
    nodeFor anchor: ARAnchor
  ) -> SCNNode? {
    guard let faceAnchor = anchor as? ARFaceAnchor else { return nil }

    let faceNode = SCNNode()
    guard let glassesNode = glassesTemplateNode?.clone() else {
      return faceNode
    }

    applyPlacement(to: glassesNode, faceAnchor: faceAnchor)
    faceNode.addChildNode(glassesNode)
    return faceNode
  }

  func renderer(
    _ renderer: SCNSceneRenderer,
    didUpdate node: SCNNode,
    for anchor: ARAnchor
  ) {
    guard let faceAnchor = anchor as? ARFaceAnchor else { return }
    guard let glassesNode = node.childNodes.first else { return }

    applyPlacement(to: glassesNode, faceAnchor: faceAnchor)
  }

  func session(_ session: ARSession, didFailWithError error: Error) {
    statusOverride = "Сбой AR-сессии: \(error.localizedDescription)"
    updateStatus()
  }

  func sessionWasInterrupted(_ session: ARSession) {
    statusOverride = "AR-сессия приостановлена. Вернитесь в приложение."
    updateStatus()
  }

  func sessionInterruptionEnded(_ session: ARSession) {
    statusOverride = nil
    startSessionIfPossible()
  }

  func session(_ session: ARSession, cameraDidChangeTrackingState camera: ARCamera) {
    guard statusOverride == nil else { return }
    updateStatus()
  }

  private func normalizeModel(_ root: SCNNode) {
    let (minimum, maximum) = root.boundingBox
    let width = maximum.x - minimum.x
    let height = maximum.y - minimum.y
    let depth = maximum.z - minimum.z

    let safeWidth = max(width, 0.0001)
    let centerX = (minimum.x + maximum.x) * 0.5
    let centerY = (minimum.y + maximum.y) * 0.5
    let centerZ = (minimum.z + maximum.z) * 0.5

    root.pivot = SCNMatrix4MakeTranslation(centerX, centerY, centerZ)
    let unitScale = 1 / safeWidth
    root.scale = SCNVector3(unitScale, unitScale, unitScale)

    // Keep the original model orientation; this asset is already authored
    // for the face anchor direction.
    root.eulerAngles = SCNVector3Zero

    if height <= 0 || depth <= 0 {
      statusOverride = "Модель очков имеет некорректные размеры и может отображаться нестабильно."
    }
  }

  private func configureMaterials(in root: SCNNode) {
    root.enumerateHierarchy { node, _ in
      guard let geometry = node.geometry else { return }
      geometry.materials.forEach { material in
        material.isDoubleSided = true
        material.lightingModel = .physicallyBased
      }
    }
  }

  private func resolveGlassesModelURL() -> URL? {
    let assetPath = "assets/models/glasses.glb"
    let assetKey = FlutterDartProject.lookupKey(forAsset: assetPath)
    let candidates = [
      assetKey,
      "flutter_assets/\(assetPath)",
      "Frameworks/App.framework/flutter_assets/\(assetPath)"
    ]

    for candidate in candidates {
      let candidateURL = Bundle.main.bundleURL.appendingPathComponent(candidate)
      if FileManager.default.fileExists(atPath: candidateURL.path) {
        return candidateURL
      }
    }

    return nil
  }

  private func applyPlacement(to glassesNode: SCNNode, faceAnchor: ARFaceAnchor) {
    let leftEye = faceAnchor.leftEyeTransform.columns.3
    let rightEye = faceAnchor.rightEyeTransform.columns.3

    let left = SIMD3<Float>(leftEye.x, leftEye.y, leftEye.z)
    let right = SIMD3<Float>(rightEye.x, rightEye.y, rightEye.z)
    let eyeCenter = (left + right) * 0.5
    let eyeDistance = simd_distance(left, right)
    let glassesWidth = max(
      Placement.minimumGlassesWidth,
      eyeDistance * Placement.glassesWidthToEyeDistanceRatio
    )
    let horizontalOffset = eyeDistance * Placement.horizontalOffsetToEyeDistanceRatio
    let verticalOffset = eyeDistance * Placement.verticalOffsetToEyeDistanceRatio
    let forwardOffset = eyeDistance * Placement.forwardOffsetToEyeDistanceRatio

    glassesNode.scale = SCNVector3(glassesWidth, glassesWidth, glassesWidth)
    glassesNode.position = SCNVector3(
      eyeCenter.x - horizontalOffset,
      eyeCenter.y + verticalOffset,
      eyeCenter.z + forwardOffset
    )
  }
}
