import Flutter
import Foundation
import UIKit
import Vision

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(
      forPlugin: "RecipeTextRecognitionPlugin"
    ) {
      RecipeTextRecognitionPlugin.register(with: registrar)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(
      forPlugin: "AppSettingsPlugin"
    ) {
      AppSettingsPlugin.register(with: registrar)
    }
  }
}

private final class AppSettingsPlugin: NSObject, FlutterPlugin {
  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "crave/app_settings",
      binaryMessenger: registrar.messenger()
    )
    registrar.addMethodCallDelegate(AppSettingsPlugin(), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "openAppSettings",
          let settingsURL = URL(string: UIApplication.openSettingsURLString) else {
      result(FlutterMethodNotImplemented)
      return
    }
    DispatchQueue.main.async {
      UIApplication.shared.open(settingsURL, options: [:]) { opened in
        result(opened)
      }
    }
  }
}

private final class RecipeTextRecognitionPlugin: NSObject, FlutterPlugin {
  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "crave/recipe_text",
      binaryMessenger: registrar.messenger()
    )
    registrar.addMethodCallDelegate(RecipeTextRecognitionPlugin(), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "recognize",
          let arguments = call.arguments as? [String: Any],
          let path = arguments["path"] as? String else {
      result(FlutterMethodNotImplemented)
      return
    }

    DispatchQueue.global(qos: .userInitiated).async {
      do {
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        try VNImageRequestHandler(url: URL(fileURLWithPath: path)).perform([request])

        let text = (request.results ?? [])
          .compactMap { $0.topCandidates(1).first?.string }
          .joined(separator: "\n")
        DispatchQueue.main.async { result(text) }
      } catch {
        NSLog("Crave text recognition failed for \(path): \(error)")
        DispatchQueue.main.async {
          result(FlutterError(
            code: "RECIPE_TEXT_RECOGNITION_FAILED",
            message: "Could not read text from this image: \(error.localizedDescription)",
            details: nil
          ))
        }
      }
    }
  }
}
