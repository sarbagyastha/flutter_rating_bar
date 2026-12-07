import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)

    // Window title from PRODUCT_NAME (Configs/AppInfo.xcconfig).
    if let name = Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String {
      self.title = name
    }

    super.awakeFromNib()
  }
}
