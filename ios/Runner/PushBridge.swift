import Flutter
import UIKit
import UserNotifications

/// Minimal APNs bridge — no Firebase SDK on iOS.
///
/// Dart asks for permission and the token; iOS delivers the token back through
/// `onToken`. Notification taps are forwarded as the in-app `route` that the
/// Edge Function puts in the payload.
final class PushBridge: NSObject, UNUserNotificationCenterDelegate {
  static let shared = PushBridge()

  private var channel: FlutterMethodChannel?
  private var pendingRoute: String?
  private var dartReady = false
  private let tokenKey = "tande.apns.token"

  func attach(registry: FlutterPluginRegistry) {
    guard let registrar = registry.registrar(forPlugin: "TandePush") else {
      return
    }
    let channel = FlutterMethodChannel(
      name: "tande/push",
      binaryMessenger: registrar.messenger()
    )
    self.channel = channel
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result: result)
    }
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "ready":
      dartReady = true
      result(takePendingRoute())
    case "requestPermission":
      UNUserNotificationCenter.current().requestAuthorization(
        options: [.alert, .badge, .sound]
      ) { granted, _ in
        if granted {
          DispatchQueue.main.async {
            UIApplication.shared.registerForRemoteNotifications()
          }
        }
        DispatchQueue.main.async { result(granted) }
      }
    case "getToken":
      let token = UserDefaults.standard.string(forKey: tokenKey)
      if token == nil {
        DispatchQueue.main.async {
          UIApplication.shared.registerForRemoteNotifications()
        }
      }
      result(token)
    case "deleteToken":
      UIApplication.shared.unregisterForRemoteNotifications()
      UserDefaults.standard.removeObject(forKey: tokenKey)
      result(nil)
    case "getInitialRoute":
      result(takePendingRoute())
    case "clearInitialRoute":
      pendingRoute = nil
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func takePendingRoute() -> String? {
    let route = pendingRoute
    pendingRoute = nil
    return route
  }

  func didRegister(_ deviceToken: Data) {
    let token = deviceToken.map { String(format: "%02x", $0) }.joined()
    UserDefaults.standard.set(token, forKey: tokenKey)
    channel?.invokeMethod("onToken", arguments: token)
  }

  func didFailToRegister(_ error: Error) {
    // Push is best-effort: Realtime and the badge still work.
    NSLog("Tande: APNs registration failed: \(error.localizedDescription)")
  }

  func deliver(route: String?) {
    guard let route = route, !route.isEmpty else { return }
    if dartReady, let channel = channel {
      channel.invokeMethod("onTap", arguments: route)
    } else {
      pendingRoute = route
    }
  }

  // Foreground: iOS shows the banner; Realtime also updates the badge/toast.
  func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler:
      @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    if #available(iOS 14.0, *) {
      completionHandler([.banner, .sound])
    } else {
      completionHandler([.alert, .sound])
    }
  }

  func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void
  ) {
    let info = response.notification.request.content.userInfo
    deliver(route: info["route"] as? String)
    completionHandler()
  }
}
