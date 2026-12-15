import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    if let root = window?.rootViewController as? FlutterViewController {
      let channel = FlutterMethodChannel(name: "gymtactx/social", binaryMessenger: root.binaryMessenger)
      channel.setMethodCallHandler { [weak root] call, result in
        guard let presenter = root, presenter.presentedViewController == nil else {
          result(FlutterError(code: "share_unavailable", message: nil, details: nil))
          return
        }
        let item: Any
        if call.method == "text", let text = call.arguments as? String {
          item = text
        } else if call.method == "png", let bytes = call.arguments as? FlutterStandardTypedData,
                  let image = UIImage(data: bytes.data) {
          item = image
        } else {
          result(FlutterMethodNotImplemented)
          return
        }
        let sheet = UIActivityViewController(activityItems: [item], applicationActivities: nil)
        if let popover = sheet.popoverPresentationController {
          popover.sourceView = presenter.view
          popover.sourceRect = CGRect(x: presenter.view.bounds.midX, y: presenter.view.bounds.midY,
                                     width: 1, height: 1)
        }
        presenter.present(sheet, animated: true) { result(nil) }
      }
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
