import SwiftUI
#if canImport(UIKit)
import UIKit
#endif
#if canImport(AVFoundation)
import AVFoundation
#endif

/// The front-camera fretboard overlay. Projects laser-thin string/fret guides
/// and note bubbles onto the live feed. Falls back to a styled backdrop where
/// no camera is available (e.g. Simulator) so it always reads intentionally.
struct ARFretboardView: View {
    var chordName: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: 0x101018), Color(hex: 0x05050A)],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            #if canImport(AVFoundation) && canImport(UIKit) && !targetEnvironment(simulator)
            CameraPreview().ignoresSafeArea().opacity(0.9)
            #endif

            VStack {
                Spacer()
                FretboardOverlayPreview()
                    .frame(height: 150)
                    .padding(.horizontal, Theme.Space.lg)
                    .shadow(color: Theme.Palette.accent.opacity(0.4), radius: 30)
                Spacer()
            }

            VStack {
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 38, height: 38)
                            .glassSurface(Theme.GlassStyle.interactive, in: Circle())
                    }
                    Spacer()
                    PillBadge(text: "Tracking", systemImage: "dot.radiowaves.left.and.right", tint: Theme.Palette.positive)
                }
                Spacer()
                VStack(spacing: 6) {
                    Text(chordName)
                        .font(.system(size: 30, weight: .bold))
                        .foregroundStyle(.white)
                    Text("Align your neck with the guides")
                        .font(.system(size: 14))
                        .foregroundStyle(.white.opacity(0.7))
                }
                .padding(.bottom, Theme.Space.xl)
            }
            .padding(Theme.Space.lg)
        }
    }
}

#if canImport(AVFoundation) && canImport(UIKit) && !targetEnvironment(simulator)
private struct CameraPreview: UIViewRepresentable {
    func makeUIView(context: Context) -> PreviewView {
        let view = PreviewView()
        view.configure()
        return view
    }
    func updateUIView(_ uiView: PreviewView, context: Context) {}
}

final class PreviewView: UIView {
    override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
    private var previewLayer: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }
    private let session = AVCaptureSession()

    func configure() {
        previewLayer.videoGravity = .resizeAspectFill
        AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
            guard granted, let self else { return }
            DispatchQueue.global(qos: .userInitiated).async {
                self.session.beginConfiguration()
                if let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front),
                   let input = try? AVCaptureDeviceInput(device: device),
                   self.session.canAddInput(input) {
                    self.session.addInput(input)
                }
                self.session.commitConfiguration()
                DispatchQueue.main.async { self.previewLayer.session = self.session }
                self.session.startRunning()
            }
        }
    }

    deinit { session.stopRunning() }
}
#endif
