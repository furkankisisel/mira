import AVFoundation
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var soundPlayer: AVAudioPlayer?

  // The UIScene lifecycle, required by the iOS 27 SDK: plugins and channels are
  // set up once the engine exists, not at application launch.
  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let messenger = engineBridge.applicationRegistrar.messenger()

    let sound = FlutterMethodChannel(
      name: "com.koralabs.mira/sound_preview", binaryMessenger: messenger)
    sound.setMethodCallHandler { [weak self] call, result in
      self?.soundPlayer?.stop()
      self?.soundPlayer = nil
      if call.method == "play" {
        self?.playSound(call.arguments as? String)
      }
      result(nil)
    }

    // Ticks made on the home screen widgets, collected by HomeWidgetService
    let widgets = FlutterMethodChannel(
      name: "com.koralabs.mira/home_widgets", binaryMessenger: messenger)
    widgets.setMethodCallHandler { call, result in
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
