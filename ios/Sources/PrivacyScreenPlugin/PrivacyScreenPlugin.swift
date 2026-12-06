import Foundation
import Capacitor

/**
 * Please read the Capacitor iOS Plugin Development Guide
 * here: https://capacitorjs.com/docs/plugins/ios
 */
@objc(PrivacyScreenPlugin)
public class PrivacyScreenPlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "PrivacyScreenPlugin"
    public let jsName = "PrivacyScreen"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "enable", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "disable", returnType: CAPPluginReturnPromise)
    ]
    private var implementation: PrivacyScreen?

    override public func load() {
        let config = getPrivacyScreenConfig()
        self.implementation = PrivacyScreen(plugin: self, config: config)

        // The web view has no window yet when the plugin is loaded.
        NotificationCenter.default.addObserver(self, selector: #selector(self.handleViewDidAppearNotification),
                                               name: .capacitorViewDidAppear, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.handleDidBecomeActiveNotification),
                                               name: UIApplication.didBecomeActiveNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.handleWillResignActiveNotification),
                                               name: UIApplication.willResignActiveNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.handleCapturedDidChangeNotification),
                                               name: UIScreen.capturedDidChangeNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.handleUserDidTakeScreenshotNotification),
                                               name: UIApplication.userDidTakeScreenshotNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.handleDidChangeStatusBarOrientationNotification),
                                               name: UIApplication.didChangeStatusBarOrientationNotification, object: nil)
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    @objc func enable(_ call: CAPPluginCall) {
        implementation?.enable(completion: {
            call.resolve()
        })
    }

    @objc func disable(_ call: CAPPluginCall) {
        implementation?.disable(completion: {
            call.resolve()
        })
    }

    @objc private func handleViewDidAppearNotification() {
        implementation?.configurePreventionScreenshot()
    }

    @objc private func handleWillResignActiveNotification() {
        implementation?.handleWillResignActiveNotification()
    }

    @objc private func handleDidBecomeActiveNotification() {
        implementation?.handleDidBecomeActiveNotification()
    }

    @objc private func handleCapturedDidChangeNotification() {
        if UIScreen.main.isCaptured {
            self.notifyListeners("screenRecordingStarted", data: nil)
        } else {
            self.notifyListeners("screenRecordingStopped", data: nil)
        }
    }

    @objc private func handleUserDidTakeScreenshotNotification() {
        self.notifyListeners("screenshotTaken", data: nil)
    }

    @objc private func handleDidChangeStatusBarOrientationNotification() {
        implementation?.handleDidChangeStatusBarOrientationNotification()
    }

    private func getPrivacyScreenConfig() -> PrivacyScreenConfig {
        var config = PrivacyScreenConfig()
        config.enable = getConfig().getBoolean("enable", config.enable)
        config.imageName = getConfig().getString("imageName", config.imageName)
        config.contentMode = getConfig().getString("contentMode", config.contentMode)
        config.preventScreenshots = getConfig().getBoolean("preventScreenshots", true)
        return config
    }
}
