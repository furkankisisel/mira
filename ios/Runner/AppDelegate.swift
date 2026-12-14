import AVFoundation
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  private var soundPlayer: AVAudioPlayer?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    if let registrar = registrar(forPlugin: "MiraSoundPreview") {
      let channel = FlutterMethodChannel(
        name: "com.koralabs.mira/sound_preview", binaryMessenger: registrar.messenger())
      channel.setMethodCallHandler { [weak self] call, result in
        self?.soundPlayer?.stop()
        self?.soundPlayer = nil
        if call.method == "play" {
          self?.playSound(call.arguments as? String)
        }
        result(nil)
      }
    }
    if let registrar = registrar(forPlugin: "MiraHomeWidgets") {
      // Ticks made on the home screen widgets, collected by HomeWidgetService
      let channel = FlutterMethodChannel(
        name: "com.koralabs.mira/home_widgets", binaryMessenger: registrar.messenger())
      channel.setMethodCallHandler { call, result in
        switch call.method {
        case "getPendingTicks":
          result(PendingTicks.all())
        case "confirmTicks":
          PendingTicks.confirm(call.arguments as? [String: Int] ?? [:])
          result(nil)
        case "getSharedFolder":
          result(AppGroup.folder?.path)
        default:
          result(FlutterMethodNotImplemented)
        }
      }
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  /// Plays a notification sound once; nil is the phone's own.
  private func playSound(_ file: String?) {
    guard let file = file else {
      // iOS does not share the chosen sound; 1007 is its usual message tone.
      AudioServicesPlaySystemSound(1007)
      return
    }
    guard let url = Bundle.main.url(forResource: file, withExtension: "wav") else { return }
    soundPlayer = try? AVAudioPlayer(contentsOf: url)
    soundPlayer?.play()
  }
}
