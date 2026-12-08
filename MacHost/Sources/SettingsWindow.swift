import Cocoa
import SwiftUI

// MARK: - System Settings building blocks
//
// Fork: every page is built from the same few pieces as macOS System Settings:
// a titled section (rounded box) holding rows separated by hairlines. Each row
// has its title on the left, an optional grey description under it, and its
// control on the right.

/// A titled group of rows on a rounded background. Separate the rows inside
/// with `RowDivider()`. An optional footer sits under the box in small grey
/// text, and an optional trailing view (e.g. a refresh button) beside the title.
struct SettingsSection<Content: View, Trailing: View, Footer: View>: View {
    var title: String?
    let content: Content
    let trailing: Trailing
    let footer: Footer

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            if let title {
                HStack(spacing: 6) {
                    Text(title)
                        .font(.system(size: 13, weight: .semibold))
                    Spacer(minLength: 0)
                    trailing
                }
                .padding(.horizontal, 10)
            }

            VStack(alignment: .leading, spacing: 0) {
                content
            }
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color.primary.opacity(0.05))
            }
            .overlay {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.09), lineWidth: 0.5)
            }

            if Footer.self != EmptyView.self {
                footer
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 10)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

extension SettingsSection where Trailing == EmptyView, Footer == EmptyView {
    init(_ title: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
        self.trailing = EmptyView()
        self.footer = EmptyView()
    }
}

extension SettingsSection where Trailing == EmptyView {
    init(_ title: String? = nil, @ViewBuilder content: () -> Content, @ViewBuilder footer: () -> Footer) {
        self.title = title
        self.content = content()
        self.trailing = EmptyView()
        self.footer = footer()
    }
}

extension SettingsSection where Footer == EmptyView {
    init(_ title: String?, @ViewBuilder content: () -> Content, @ViewBuilder trailing: () -> Trailing) {
        self.title = title
        self.content = content()
        self.trailing = trailing()
        self.footer = EmptyView()
    }
}

/// One line of a section: optional icon tile, title and description on the
/// left, the control (`accessory`) on the right.
struct SettingsRow<Accessory: View>: View {
    let title: String
    var subtitle: String?
    var icon: String?
    var tint: Color = .gray
    let accessory: Accessory

    init(_ title: String, subtitle: String? = nil, icon: String? = nil, tint: Color = .gray,
         @ViewBuilder accessory: () -> Accessory) {
        self.title = title
        self.subtitle = subtitle
        self.icon = icon
        self.tint = tint
        self.accessory = accessory()
    }

    var body: some View {
        HStack(spacing: 10) {
            if let icon {
                IconTile(symbol: icon, tint: tint)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 13))
                if let subtitle {
                    Text(subtitle)
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 16)
            accessory
        }
        .padding(.vertical, 9)
        .frame(minHeight: 40)
    }
}

extension SettingsRow where Accessory == EmptyView {
    init(_ title: String, subtitle: String? = nil, icon: String? = nil, tint: Color = .gray) {
        self.init(title, subtitle: subtitle, icon: icon, tint: tint) { EmptyView() }
    }
}

/// The hairline between two rows of a section.
struct RowDivider: View {
    var body: some View {
        Rectangle()
            .fill(Color.primary.opacity(0.09))
            .frame(height: 0.5)
    }
}

/// A small rounded tile with a white SF Symbol, like the sidebar icons.
struct IconTile: View {
    let symbol: String
    let tint: Color
    var size: CGFloat = 22

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: size * 0.5, weight: .semibold))
            .foregroundColor(.white)
            .frame(width: size, height: size)
            .background(
                RoundedRectangle(cornerRadius: size * 0.24, style: .continuous)
                    .fill(tint.gradient)
            )
    }
}

/// The on/off switch every row uses: small, like System Settings.
struct RowSwitch: View {
    @Binding var isOn: Bool

    var body: some View {
        Toggle("", isOn: $isOn)
            .toggleStyle(.switch)
            .controlSize(.small)
            .labelsHidden()
    }
}

/// A read-only value on the right of a row ("60 Hz", "1000 Mbps").
struct RowValue: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(.system(size: 13).monospacedDigit())
            .foregroundColor(.secondary)
    }
}

/// A row that asks the user to do something: coloured icon, title, an
/// explanation, and a button that takes them there.
struct NoticeRow: View {
    let symbol: String
    let tint: Color
    var title: String?
    let message: String
    var button: String?
    var prominent = false
    var action: () -> Void = {}

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            IconTile(symbol: symbol, tint: tint)
            VStack(alignment: .leading, spacing: 3) {
                if let title {
                    Text(title)
                        .font(.system(size: 13, weight: .medium))
                }
                Text(message)
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                if let button {
                    Group {
                        if prominent {
                            Button(button, action: action).buttonStyle(.borderedProminent)
                        } else {
                            Button(button, action: action).buttonStyle(.bordered)
                        }
                    }
                    .controlSize(.small)
                    .padding(.top, 5)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 11)
    }
}

// MARK: - Visual Effect Blur

struct VisualEffectBlur: NSViewRepresentable {
    var material: NSVisualEffectView.Material
    var blendingMode: NSVisualEffectView.BlendingMode
    var state: NSVisualEffectView.State = .active

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = state
        return view
    }

    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = material
        nsView.blendingMode = blendingMode
        nsView.state = state
    }
}

// MARK: - Settings View

/// The pages of the settings window, in sidebar order.
enum SettingsPane: String, CaseIterable, Identifiable {
    // Fork: the Audio (Pro-only placeholder) page is gone; About is our own.
    case overview, display, connection, general, about

    var id: String { rawValue }

    var title: String {
        switch self {
        case .overview: return "Overview"
        case .display: return "Display"
        case .connection: return "Connection"
        case .general: return "General"
        case .about: return "About"
        }
    }

    var icon: String {
        switch self {
        case .overview: return "house.fill"
        case .display: return "display"
        case .connection: return "network"
        case .general: return "gearshape.fill"
        case .about: return "info"
        }
    }

    /// Background of the rounded icon tile in the sidebar, like System Settings.
    var tint: Color {
        switch self {
        case .overview: return Color(red: 0.20, green: 0.48, blue: 0.96)
        case .display: return Color(red: 0.36, green: 0.36, blue: 0.86)
        case .connection: return Color(red: 0.16, green: 0.62, blue: 0.56)
        case .general: return Color(red: 0.50, green: 0.50, blue: 0.54)
        case .about: return Color(red: 0.24, green: 0.33, blue: 0.48)
        }
    }
}

struct SettingsView: View {
    @ObservedObject var settings: DisplaySettings
    @ObservedObject var updater = AppUpdater.shared
    @State private var pane: SettingsPane = .overview
    @State private var showResetConfirmation = false
    @State private var headerHovered = false
    // Plain strings for the custom resolution fields: TextField(value:format:)
    // only commits on Return/focus-loss, so clicking Apply read stale values,
    // and .number formatting injected locale grouping separators ("1,200").
    @State private var customWidthText = ""
    @State private var customHeightText = ""
    @State private var daemonEnabled = false

    private var customWidthValue: Int? { Int(customWidthText.trimmingCharacters(in: .whitespaces)) }
    private var customHeightValue: Int? { Int(customHeightText.trimmingCharacters(in: .whitespaces)) }
    private var customResolutionValid: Bool {
        guard let w = customWidthValue, let h = customHeightValue else { return false }
        return DisplaySettings.isValidCustomResolution(width: w, height: h)
    }

    static let sidebarWidth: CGFloat = 236
    /// The width of the old single-column window, so every box lays out
    /// exactly as it always has.
    static let contentWidth: CGFloat = 480
    static let windowHeight: CGFloat = 768
    /// The size the window opens at; also its narrowest. The content column
    /// may grow to `maxContentWidth` when the window is dragged wider.
    static var windowSize: NSSize { NSSize(width: sidebarWidth + 1 + contentWidth, height: windowHeight) }
    static let maxContentWidth: CGFloat = 700
    static let minWindowHeight: CGFloat = 520
    static var minWindowSize: NSSize { NSSize(width: windowSize.width, height: minWindowHeight) }
    static var maxWindowSize: NSSize { NSSize(width: sidebarWidth + 1 + maxContentWidth, height: 1100) }

    var body: some View {
        ZStack {
            VisualEffectBlur(material: .sidebar, blendingMode: .behindWindow)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Top band: who we are on the left, the page's name on the
                // right. (The connection is chosen on the Display page.)
                HStack(spacing: 0) {
                    sidebarHeader
                        .frame(width: Self.sidebarWidth)

                    Rectangle()
                        .fill(Color.primary.opacity(0.06))
                        .frame(width: 1)

                    HStack(spacing: 10) {
                        Text(pane.title)
                            .font(.system(size: 20, weight: .bold))
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 20)
                    .frame(minWidth: Self.contentWidth, maxWidth: .infinity)
                }
                .fixedSize(horizontal: false, vertical: true)
                .background(.ultraThinMaterial)

                Rectangle()
                    .fill(Color.primary.opacity(0.06))
                    .frame(height: 1)

                HStack(spacing: 0) {
                    sidebar
                        .frame(width: Self.sidebarWidth)

                    Rectangle()
                        .fill(Color.primary.opacity(0.06))
                        .frame(width: 1)

                    ScrollView {
                        VStack(alignment: .leading, spacing: 22) {
                            paneContent
                        }
                        .padding(.horizontal, 24)
                        .padding(.vertical, 20)
                    }
                    .frame(minWidth: Self.contentWidth, maxWidth: .infinity)
                    .background(Color(nsColor: .windowBackgroundColor))
                    // A fresh scroll position for every page.
                    .id(pane)
                }
            }

            // Resize grip: the window can be dragged bigger, say so.
            ResizeGrip()
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                .padding(5)
                .allowsHitTesting(false)
        }
        .frame(minWidth: Self.windowSize.width, maxWidth: Self.maxWindowSize.width,
               minHeight: Self.minWindowHeight, maxHeight: Self.maxWindowSize.height)
    }

    private func select(_ item: SettingsPane) {
        // No animation: a page is several frosted boxes, and animating the
        // swap re-lays them out on every frame.
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) { pane = item }
    }

    // MARK: - Top band and sidebar

    private var sidebarHeader: some View {
        HStack(spacing: 12) {
            Image(nsImage: NSApp.applicationIconImage)
                .resizable()
                .interpolation(.high)
                .frame(width: 44, height: 44)
            VStack(alignment: .leading, spacing: 2) {
                Text("NicosSideScreen")
                    .font(.system(size: 15, weight: .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                Text("Version \(AppInfo.version) · based on Side Screen")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .padding(.top, 14)
        .padding(.bottom, 14)
    }

    private var sidebar: some View {
        VStack(spacing: 0) {
            VStack(spacing: 3) {
                ForEach(SettingsPane.allCases) { item in
                    if item == .general {
                        Rectangle()
                            .fill(Color.primary.opacity(0.06))
                            .frame(height: 1)
                            .padding(.vertical, 6)
                            .padding(.horizontal, 6)
                    }
                    SidebarItem(pane: item, isSelected: pane == item) { select(item) }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 12)

            Spacer(minLength: 0)

            // Footer: Start/Stop and the running capsule.
            VStack(spacing: 0) {
                Rectangle()
                    .fill(Color.primary.opacity(0.06))
                    .frame(height: 1)

                VStack(spacing: 10) {
                    if settings.isRunning {
                        HStack(spacing: 6) {
                            Circle()
                                .fill(Color.green)
                                .frame(width: 8, height: 8)
                                .overlay {
                                    Circle()
                                        .stroke(Color.green.opacity(0.3), lineWidth: 2)
                                        .scaleEffect(1.5)
                                }
                            // verbatim: a port is not a quantity, so no
                            // locale thousands separator ("54.321").
                            Text(verbatim: "Running on port \(settings.port)")
                                .font(.system(size: 12))
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background {
                            Capsule().fill(.ultraThinMaterial)
                                .overlay {
                                    Capsule().strokeBorder(Color.green.opacity(0.2), lineWidth: 1)
                                }
                        }
                        .transition(.scale.combined(with: .opacity))
                    }

                    Button(action: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            settings.toggleServer()
                        }
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: settings.isRunning ? "stop.fill" : "play.fill")
                                .font(.system(size: 12))
                            Text(settings.isRunning ? "Stop" : "Start")
                                .font(.system(size: 13, weight: .medium))
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(settings.isRunning ? .red : .accentColor)
                    .controlSize(.large)
                    .disabled(!settings.hasScreenRecordingPermission)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
            }
        }
        .background(.ultraThinMaterial)
    }

    // MARK: - Pages

    @ViewBuilder
    private var paneContent: some View {
        switch pane {
        case .overview: overviewPane
        case .display: displayPane
        case .connection: connectionPane
        case .general: generalPane
        case .about: aboutPane
        }
    }

    private var isTahoeOrLater: Bool {
        ProcessInfo.processInfo.operatingSystemVersion.majorVersion >= 26
    }

    @ViewBuilder
    private var overviewPane: some View {
        SettingsSection("Status") {
            StatusRow(title: "Virtual Display",
                      status: settings.displayCreated ? "Active" : "Inactive",
                      color: settings.displayCreated ? .green : .secondary,
                      hint: "The macOS virtual display we render into. Created when you click Start; the tablet streams its pixels.")
            RowDivider()
            StatusRow(title: "Client Connected",
                      status: settings.clientConnected ? "Yes" : "No",
                      color: settings.clientConnected ? .green : .secondary,
                      hint: "Whether the Android client app currently has an active stream session.")
            RowDivider()
            StatusRow(
                title: isTahoeOrLater ? "Screen & System Audio" : "Screen Recording",
                status: settings.hasScreenRecordingPermission ? "Granted" : "Required",
                color: settings.hasScreenRecordingPermission ? .green : .red,
                hint: "macOS privacy permission required to capture the virtual display. Grant in System Settings → Privacy & Security → Screen Recording."
            )
            RowDivider()
            StatusRow(title: "Accessibility",
                      status: settings.hasAccessibilityPermission ? "Granted" : "Optional",
                      color: settings.hasAccessibilityPermission ? .green : .orange,
                      hint: "Optional permission. Lets touch/tap input from the tablet control the Mac, and lets Stop bring the windows on the tablet back to the Mac. Streaming works without it.")
            if settings.isRunning {
                RowDivider()
                StatusRow(title: "Capture Method",
                          status: settings.captureMethod,
                          color: settings.captureMethod.contains("fallback") ? .orange : .green,
                          hint: "Which macOS API is currently capturing the virtual display. SCStream is the modern path; CGDisplayStream fallback activates if SCStream fails (e.g. on certain virtual display configs).")
            }
        }

        // Mode-aware contextual rows
        SettingsSection(settings.connectionMode == .usb ? "USB Connection" : "Wi‑Fi Connection") {
            if settings.connectionMode == .usb {
                StatusRow(title: "ADB installed",
                          status: settings.adbInstalled ? "Installed" : "Missing",
                          color: settings.adbInstalled ? .green : .red,
                          hint: "USB mode tunnels the TCP stream through the cable using `adb reverse`. Requires the `adb` command on the Mac. Searched paths: Homebrew, /usr/local/bin, ~/Library/Android/sdk/platform-tools, and PATH (`which adb`).")
                if !settings.adbInstalled {
                    Text("brew install android-platform-tools")
                        .font(.system(size: 11, design: .monospaced))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 5)
                        .background(
                            RoundedRectangle(cornerRadius: 5, style: .continuous)
                                .fill(Color.black.opacity(0.25))
                        )
                        .textSelection(.enabled)
                        .padding(.bottom, 10)
                }
                RowDivider()
                StatusRow(title: "ADB reverse",
                          status: settings.adbReverseConfigured ? "OK" : "Pending",
                          color: settings.adbReverseConfigured ? .green : .orange,
                          hint: "Whether `adb reverse tcp:\(settings.port) tcp:\(settings.port)` is currently configured. The Mac app sets this up automatically when you click Start. Goes green within ~2 seconds after the tablet is plugged in and authorized.")
                RowDivider()
                StatusRow(title: "USB device",
                          status: settings.usbDeviceConnected ? "Detected" : "Not detected",
                          color: settings.usbDeviceConnected ? .green : .red,
                          hint: "An Android device authorized for ADB and visible to your Mac. Plug in via USB-C and tap Allow on the device's USB debugging prompt.")
            } else {
                StatusRow(title: "WiFi",
                          status: settings.wifiConnected ? "Connected" : "Disconnected",
                          color: settings.wifiConnected ? .green : .red,
                          hint: "Whether the Mac currently has a working internet route. Wireless mode requires the Mac to be on a WiFi (or Ethernet) network — the same network the tablet is on.")
                RowDivider()
                StatusRow(title: "Listening on",
                          status: settings.listeningAddress.map { "\($0):\(settings.port)" } ?? "—",
                          color: settings.listeningAddress != nil ? .green : .secondary,
                          hint: "The LAN address the tablet must reach. The QR code embeds this exact host:port — if it changes (e.g. you switch WiFi), re-scan the new QR on the tablet.")
            }
        }

        // Things the user should fix or may want to turn on.
        let needsRecording = !settings.hasScreenRecordingPermission
        let needsSpaces = !settings.displaysHaveSeparateSpaces
        let suggestsTouch = !settings.hasAccessibilityPermission
        if needsRecording || needsSpaces || suggestsTouch {
            SettingsSection("Setup") {
                if needsRecording {
                    NoticeRow(symbol: "record.circle", tint: .red,
                              title: isTahoeOrLater ? "Screen & System Audio Recording Required" : "Screen Recording Required",
                              message: isTahoeOrLater
                                ? "Required to capture the virtual display. Go to System Settings > Privacy & Security > Screen & System Audio Recording."
                                : "Required to capture the virtual display.",
                              button: "Open System Settings", prominent: true) {
                        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture")!)
                    }
                }
                if needsSpaces {
                    if needsRecording { RowDivider() }
                    NoticeRow(symbol: "rectangle.split.2x1", tint: .orange,
                              title: "Tablet goes black in fullscreen apps",
                              message: "\"Displays have separate Spaces\" is turned off, so macOS blanks every other display — including the tablet — whenever an app enters fullscreen. Turn it on in System Settings → Desktop & Dock → Mission Control, then log out and back in.",
                              button: "Open System Settings") {
                        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.Desktop-Settings.extension")!)
                    }
                }
                if suggestsTouch {
                    if needsRecording || needsSpaces { RowDivider() }
                    NoticeRow(symbol: "hand.tap.fill", tint: .blue,
                              title: "Enable Touch Control",
                              message: "Control your Mac from your tablet, and bring the tablet's windows back to the Mac when you stop streaming.",
                              button: "Open Settings") {
                        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!)
                    }
                }
            }
        }

        // Performance (when connected)
        if settings.clientConnected {
            SettingsSection("Performance") {
                SettingsRow("Frame Rate", icon: "speedometer", tint: .green) {
                    RowValue(String(format: "%.1f fps", settings.currentFPS))
                }
                RowDivider()
                SettingsRow("Bitrate", icon: "arrow.up.arrow.down", tint: .blue) {
                    RowValue(String(format: "%.1f Mbps", settings.currentBitrate))
                }
            }
        }
    }

    @ViewBuilder
    private var displayPane: some View {
        // The display and the connection it takes.
        SettingsSection("Tablet Display") {
            SettingsRow("Tablet display",
                        subtitle: settings.clientConnected
                            ? "Streaming to a tablet"
                            : (settings.isRunning ? "Waiting for a tablet" : "Not running"),
                        icon: "ipad.landscape",
                        tint: settings.clientConnected ? .green : .gray) {
                Picker("", selection: Binding(
                    get: { settings.connectionMode },
                    set: { if $0 != settings.connectionMode { settings.connectionMode = $0 } }
                )) {
                    Text("USB").tag(ConnectionMode.usb)
                    Text("Wi‑Fi").tag(ConnectionMode.wireless)
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .fixedSize()
                .help("How the tablet connects: by cable, or over Wi‑Fi")
            }
        } footer: {
            Text("The display takes one connection, USB or Wi‑Fi; changing it disconnects the tablet.")
        }

        // Resolution
        SettingsSection("Resolution") {
            SettingsRow("Show all resolutions") {
                RowSwitch(isOn: $settings.showAllResolutions)
            }
            RowDivider()
            resolutionList
                .padding(.vertical, 10)
            if settings.showAllResolutions {
                RowDivider()
                SettingsRow("Custom size") {
                    HStack(spacing: 6) {
                        TextField("W", text: $customWidthText)
                            .textFieldStyle(.roundedBorder)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 64)
                        Text("×")
                            .foregroundColor(.secondary)
                        TextField("H", text: $customHeightText)
                            .textFieldStyle(.roundedBorder)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 64)
                        Button("Apply") {
                            guard customResolutionValid,
                                  let w = customWidthValue,
                                  let h = customHeightValue else { return }
                            settings.customWidth = w
                            settings.customHeight = h
                            settings.applyCustomResolution()
                        }
                        .controlSize(.small)
                        .disabled(!customResolutionValid)
                    }
                }
                .onAppear {
                    customWidthText = String(settings.customWidth)
                    customHeightText = String(settings.customHeight)
                }
            }
            RowDivider()
            SettingsRow("HiDPI (Retina)",
                        subtitle: "Renders at 2× resolution for sharper text. Increases bandwidth.") {
                RowSwitch(isOn: $settings.hiDPI)
                    .disabled(settings.isRunning)
            }
        } footer: {
            if settings.showAllResolutions && !customResolutionValid {
                Text("Supported range: 640–7680 × 480–4320")
                    .foregroundColor(.orange)
            }
        }

        // Orientation and arrangement
        SettingsSection("Orientation") {
            SettingsRow("Rotation",
                        subtitle: settings.rotation == 90 || settings.rotation == 270
                            ? "Display will be in portrait mode"
                            : "Landscape") {
                HStack(spacing: 12) {
                    RotationPreview(rotation: settings.rotation,
                                    flipHorizontal: settings.flipHorizontal,
                                    flipVertical: settings.flipVertical)
                    WideSegmentedControl(
                        labels: Self.rotations.map { "\($0)°" },
                        selectedIndex: Binding(
                            get: { Self.rotations.firstIndex(of: settings.rotation) ?? -1 },
                            set: { settings.rotation = Self.rotations[$0] }
                        )
                    )
                    .frame(width: 196)
                }
            }
            RowDivider()
            SettingsRow("Flip Horizontally", subtitle: "Mirror left and right") {
                RowSwitch(isOn: $settings.flipHorizontal)
            }
            RowDivider()
            SettingsRow("Flip Vertically", subtitle: "Mirror top and bottom") {
                RowSwitch(isOn: $settings.flipVertical)
            }
            RowDivider()
            SettingsRow("Display Arrangement",
                        subtitle: "Where the tablet sits next to your other displays.") {
                Button("Arrange Displays…") {
                    NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.displays?displayArrangement")!)
                }
                .controlSize(.small)
            }
        }

        // Refresh Rate
        SettingsSection("Refresh Rate") {
            SettingsRow("Frame Rate", subtitle: "\(settings.refreshRate) Hz") {
                WideSegmentedControl(
                    labels: Self.refreshRates.map { "\($0)" },
                    selectedIndex: Binding(
                        get: { Self.refreshRates.firstIndex(of: settings.refreshRate) ?? -1 },
                        set: { settings.refreshRate = Self.refreshRates[$0] }
                    )
                )
                .frame(width: Self.controlWidth)
            }
            RowDivider()
            // Custom rate (issue #41): budget tablets can be artifact-free
            // below a preset but not at it — let users find their panel's
            // sweet spot.
            SettingsRow("Custom") {
                HStack(spacing: 8) {
                    Text("15").font(.system(size: 10)).foregroundColor(.secondary)
                    Slider(
                        value: Binding(
                            get: { Double(settings.refreshRate) },
                            set: {
                                let rate = Int($0.rounded())
                                // Same-value stores still fire didSet +
                                // UserDefaults writes — skip them.
                                if rate != settings.refreshRate {
                                    settings.refreshRate = rate
                                }
                            }
                        ),
                        in: 15...120,
                        step: 1
                    )
                    .controlSize(.small)
                    Text("120").font(.system(size: 10)).foregroundColor(.secondary)
                }
                .frame(width: Self.controlWidth)
            }
        } footer: {
            if settings.refreshRate >= 90 {
                Text("High refresh rate for smooth experience")
            } else if ![30, 60].contains(settings.refreshRate) {
                Text("Custom rate — handy when a tablet shows artifacts above a certain FPS")
            }
        }

        // Streaming Settings
        SettingsSection("Streaming") {
            SettingsRow("Bitrate",
                        subtitle: settings.gamingBoost ? "Locked at 1000 Mbps in Gaming Boost" : nil) {
                RowValue("\(settings.effectiveBitrate) Mbps")
            }
            RowDivider()
            SettingsRow("Presets") {
                WideSegmentedControl(
                    labels: Self.bitrates.map { "\($0)" },
                    selectedIndex: Binding(
                        get: { Self.bitrates.firstIndex(of: settings.bitrate) ?? -1 },
                        set: { settings.bitrate = Self.bitrates[$0] }
                    )
                )
                .frame(width: Self.controlWidth)
                .disabled(settings.gamingBoost)
            }
            RowDivider()
            SettingsRow("Custom") {
                HStack(spacing: 8) {
                    Text("20").font(.system(size: 10)).foregroundColor(.secondary)
                    Slider(value: Binding(
                        get: { Double(settings.bitrate) },
                        set: { settings.bitrate = Int($0) }
                    ), in: 20...5000, step: 10)
                    .controlSize(.small)
                    Text("5000").font(.system(size: 10)).foregroundColor(.secondary)
                }
                .frame(width: Self.controlWidth)
                .disabled(settings.gamingBoost)
            }
            RowDivider()
            SettingsRow("Quality Preset",
                        subtitle: settings.gamingBoost
                            ? "Quality locked to Ultra Low in Gaming Boost mode"
                            : (settings.quality == "ultralow" ? "Fastest encoding, lowest latency" : nil)) {
                WideSegmentedControl(
                    labels: Self.qualities.map(\.label),
                    selectedIndex: Binding(
                        get: { Self.qualities.firstIndex { $0.tag == settings.quality } ?? -1 },
                        set: { settings.quality = Self.qualities[$0].tag }
                    )
                )
                .frame(width: Self.controlWidth)
                .disabled(settings.gamingBoost)
            }
        }

        // Gaming Boost
        SettingsSection("Gaming Boost") {
            SettingsRow("Enable Gaming Mode",
                        subtitle: "Optimized for competitive gaming",
                        icon: settings.gamingBoost ? "bolt.fill" : "bolt",
                        tint: settings.gamingBoost ? .orange : .gray) {
                RowSwitch(isOn: $settings.gamingBoost)
            }
            if settings.gamingBoost {
                RowDivider()
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(["High bitrate (1000 Mbps)", "120 Hz refresh rate", "Ultra-low latency encoding"], id: \.self) { item in
                        Label {
                            Text(item).foregroundColor(.secondary)
                        } icon: {
                            Image(systemName: "checkmark.circle.fill").foregroundColor(.green)
                        }
                        .font(.system(size: 12))
                    }
                }
                .padding(.vertical, 11)
            }
        }
    }

    /// The resolutions, in a scrolling list inside the Resolution section.
    private var resolutionList: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 1) {
                if settings.showAllResolutions {
                    // Custom (Apply) values aren't in any preset group —
                    // surface them so the selection is visible in the list.
                    if !DisplaySettings.allResolutions.contains(settings.resolution) {
                        ResolutionGroupHeader(name: "Custom", detail: "User defined")
                        ResolutionRow(resolution: settings.resolution, isSelected: true) {}
                    }
                    ForEach(DisplaySettings.resolutionGroups) { group in
                        ResolutionGroupHeader(name: group.name, detail: group.ratio)
                        ForEach(group.resolutions, id: \.self) { res in
                            ResolutionRow(resolution: res, isSelected: settings.resolution == res) {
                                settings.resolution = res
                            }
                        }
                    }
                } else {
                    ForEach(DisplaySettings.commonResolutions, id: \.self) { res in
                        ResolutionRow(resolution: res, isSelected: settings.resolution == res) {
                            settings.resolution = res
                        }
                    }
                    // Current selection from the full list or a custom
                    // Apply — keep it visible in the compact list too.
                    if !DisplaySettings.commonResolutions.contains(settings.resolution) {
                        ResolutionRow(resolution: settings.resolution, isSelected: true) {}
                    }
                }
            }
            .padding(4)
        }
        // The short list is sized to its rows (no empty space); the full one scrolls.
        .frame(height: settings.showAllResolutions
               ? 200
               : CGFloat(DisplaySettings.commonResolutions.count
                         + (DisplaySettings.commonResolutions.contains(settings.resolution) ? 0 : 1)) * 27 + 8)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Color.black.opacity(0.2))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.08), lineWidth: 0.5)
        )
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    // Choices offered by the segmented controls.
    static let rotations = [0, 90, 180, 270]
    static let refreshRates = [30, 60, 90, 120]
    static let bitrates = [100, 300, 500, 1000, 2000]
    static let qualities: [(tag: String, label: String)] = [
        ("ultralow", "Ultra Low"), ("low", "Low"), ("medium", "Medium"), ("high", "High"),
    ]
    /// Width of the wide controls on the right of a row.
    static let controlWidth: CGFloat = 250

    @ViewBuilder
    private var connectionPane: some View {
        // Network Settings (port — applies to both modes; listener binds on it)
        SettingsSection("Network") {
            SettingsRow("Server Port") {
                // .grouping(.never): no "54,321" / "54.321" thousands separator.
                TextField("Port", value: $settings.port, format: .number.grouping(.never))
                    .textFieldStyle(.roundedBorder)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 80)
                    .disabled(settings.isRunning)
            }
        } footer: {
            if settings.isRunning {
                Text("Stop server to change port")
                    .foregroundColor(.orange)
            } else if settings.connectionMode == .wireless {
                Text("Changing the port invalidates existing pairings — re-scan the QR on each tablet.")
            } else if settings.port != 54321 {
                Text("Custom port set — Android client must use the same port.")
            }
        }

        // Wireless-mode-only: QR + Paired Devices.
        if settings.connectionMode == .wireless {
            WirelessSection(settings: settings,
                            pairedDeviceStore: (NSApp.delegate as? AppDelegate)?.pairedDeviceStore ?? PairedDeviceStore())
        }
    }

    @ViewBuilder
    private var generalPane: some View {
        // Startup / headless behaviour
        SettingsSection("Startup") {
            if #available(macOS 13.0, *) {
                SettingsRow("Launch at Login",
                            subtitle: "Run NicosSideScreen in the menu bar automatically after you log in.") {
                    RowSwitch(isOn: Binding(
                        get: { daemonEnabled },
                        set: { newValue in
                            do {
                                if newValue {
                                    try DaemonManager.shared.enable()
                                } else {
                                    try DaemonManager.shared.disable()
                                }
                            } catch {
                                print("Daemon toggle failed: \(error)")
                            }
                            daemonEnabled = DaemonManager.shared.isEnabled
                        }
                    ))
                }
                RowDivider()
            }
            SettingsRow("Auto-start streaming on launch",
                        subtitle: "Start the server automatically when the app opens, so the tablet can connect without touching the Mac.") {
                RowSwitch(isOn: $settings.autoStartStreamingOnLaunch)
            }
            RowDivider()
            SettingsRow("Startup mode",
                        subtitle: "Which connection mode to start in when auto-starting.") {
                Picker("", selection: $settings.startupMode) {
                    Text("USB").tag(ConnectionMode.usb)
                    Text("Wireless").tag(ConnectionMode.wireless)
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .fixedSize()
                .disabled(!settings.autoStartStreamingOnLaunch)
            }
        }
        .onAppear {
            if #available(macOS 13.0, *) {
                daemonEnabled = DaemonManager.shared.isEnabled
            }
        }

        // Touch Control
        SettingsSection("Touch Control") {
            SettingsRow("Enable Touch Input", subtitle: "Control Mac from tablet touch") {
                RowSwitch(isOn: $settings.touchEnabled)
            }
        } footer: {
            if !settings.touchEnabled {
                Text("Touch input is disabled — tablet is display-only")
                    .foregroundColor(.orange)
            }
        }

        SettingsSection("App") {
            SettingsRow("Restart NicosSideScreen", subtitle: "Closes the app and opens it again.") {
                Button("Restart") { restartApp() }
                    .controlSize(.small)
            }
            RowDivider()
            SettingsRow("Quit NicosSideScreen", subtitle: "Stops streaming and closes the app (⌘Q).") {
                Button("Quit") { NSApp.terminate(nil) }
                    .controlSize(.small)
            }
            RowDivider()
            SettingsRow("Reset settings", subtitle: "Puts every setting back to its default value.") {
                Button("Reset…", role: .destructive) { showResetConfirmation = true }
                    .controlSize(.small)
            }
        }
        .alert("Reset Settings", isPresented: $showResetConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                settings.resetToDefaults()
                if let window = NSApp.windows.first(where: { $0.title == "NicosSideScreen" }) {
                    window.center()
                }
            }
        } message: {
            Text("This will reset all settings to default values.")
        }
    }

    // MARK: - About

    /// Fork: what this app is, how to set it up, who made it.
    @ViewBuilder
    private var aboutPane: some View {
        // Who we are
        SettingsSection {
            HStack(spacing: 14) {
                Image(nsImage: NSApp.applicationIconImage)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: 64, height: 64)
                VStack(alignment: .leading, spacing: 3) {
                    Text("NicosSideScreen")
                        .font(.system(size: 17, weight: .semibold))
                    Text("Version \(AppInfo.version) · based on Side Screen")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                    Text("Turns an Android tablet into a second display for your Mac. A modified version of the Side Screen Mac app that lives quietly in the menu bar, out of your Dock, with a cleaner, more professional look.")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 3)
                }
            }
            .padding(.vertical, 14)
        }

        // How to use
        SettingsSection("How to Use") {
            StepRow(number: 1,
                    title: "Install Side Screen on your tablet",
                    detail: "Use the official Android app from Google Play. Only the Mac side is modified, so the tablet app works with NicosSideScreen as it is.") {
                Button("Google Play") { NSWorkspace.shared.open(AboutLinks.androidApp) }
                    .controlSize(.small)
            }
            RowDivider()
            StepRow(number: 2,
                    title: "Allow Screen Recording on the Mac",
                    detail: "The first time you start, macOS asks for Screen Recording (and Local Network, for Wi‑Fi). Allow it, then choose \u{201C}Quit & Reopen\u{201D} when macOS offers it.")
            RowDivider()
            StepRow(number: 3,
                    title: "Connect by USB or over Wi‑Fi",
                    detail: "USB: turn on USB debugging on the tablet, install adb on the Mac (brew install android-platform-tools) and plug the tablet in. In the menu bar icon, choose Connection Mode › USB and click Start Streaming, then tap Connect on the tablet.\n\nWi‑Fi: put both on the same network (5 GHz works best). Choose Connection Mode › Wireless and click Start Streaming. On the tablet, open the Wireless tab, tap Scan QR Code and scan the QR on the Connection page. It reconnects on its own after that.")
            RowDivider()
            StepRow(number: 4,
                    title: "Use the tablet as a display",
                    detail: "It shows up as another screen. Drag windows onto it; to set where it sits, use Arrange Displays… on the Display page.")
        } footer: {
            Text("Quit the official Side Screen Mac app before using this one; both use the same port. NicosSideScreen lives in the menu bar, and its Dock icon only shows while this window is open.")
        }

        // Nico's links
        SettingsSection("Made by Nicoserenade") {
            LinkRow(title: "Website", detail: "nicoserenade.com",
                    icon: "globe", tint: Color(red: 0.24, green: 0.33, blue: 0.48), url: AboutLinks.website)
            RowDivider()
            LinkRow(title: "YouTube", detail: "@nicoserenade",
                    icon: "play.rectangle.fill", tint: .red, url: AboutLinks.youtube)
            RowDivider()
            LinkRow(title: "Substack", detail: "nicoserenade.substack.com",
                    icon: "text.bubble.fill", tint: .orange, url: AboutLinks.substack)
            RowDivider()
            LinkRow(title: "GitHub", detail: "@NicoSerenade",
                    icon: "chevron.left.forwardslash.chevron.right", tint: Color(white: 0.3), url: AboutLinks.github)
        }

        // Credits
        SettingsSection("Credits") {
            LinkRow(title: "Side Screen",
                    detail: "The original app by @tranvuongquocdat. Nicoserenade built NicosSideScreen on its code, and the Android app is theirs.",
                    icon: "heart.fill", tint: .pink, url: AppInfo.github)
            RowDivider()
            LinkRow(title: "sidescreen.dev", detail: "The official Side Screen website",
                    icon: "globe", tint: .blue, url: AppInfo.website)
        } footer: {
            Text("Released under the MIT License. Copyright © 2025 Side Screen; NicosSideScreen modifications © 2026 Nicoserenade.")
        }
    }

    // MARK: - Shared pieces
    /// Restart the app by launching a new instance and terminating current one
    private func restartApp() {
        // Get the app bundle path
        guard let appPath = Bundle.main.bundlePath as String? else {
            print("❌ Could not get app path")
            return
        }

        // Use Process to launch a new instance after a short delay
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/bin/sh")
        task.arguments = ["-c", "sleep 0.5 && open \"\(appPath)\""]

        do {
            try task.run()
            // Terminate current app
            NSApp.terminate(nil)
        } catch {
            print("❌ Failed to restart: \(error)")
        }
    }
}

// MARK: - Supporting Views

/// The native segmented control with equal segments filling whatever width it
/// is given. Segments from `enabledCount` on are shown disabled. A
/// `selectedIndex` of -1 shows no segment selected (e.g. a custom value that
/// matches none of the presets).
struct WideSegmentedControl: NSViewRepresentable {
    let labels: [String]
    @Binding var selectedIndex: Int
    var enabledCount: Int?

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeNSView(context: Context) -> NSSegmentedControl {
        let control = NSSegmentedControl(labels: labels, trackingMode: .selectOne,
                                         target: context.coordinator, action: #selector(Coordinator.changed(_:)))
        control.segmentDistribution = .fillEqually
        control.setContentHuggingPriority(.defaultLow, for: .horizontal)
        control.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        control.selectedSegment = selectedIndex
        for segment in labels.indices {
            control.setEnabled(segment < (enabledCount ?? labels.count), forSegment: segment)
        }
        control.isEnabled = context.environment.isEnabled
        return control
    }

    func updateNSView(_ control: NSSegmentedControl, context: Context) {
        context.coordinator.parent = self
        if control.selectedSegment != selectedIndex {
            control.selectedSegment = selectedIndex
        }
        // SwiftUI's .disabled() doesn't reach AppKit controls on its own.
        control.isEnabled = context.environment.isEnabled
    }

    final class Coordinator: NSObject {
        var parent: WideSegmentedControl

        init(_ parent: WideSegmentedControl) {
            self.parent = parent
        }

        @objc func changed(_ sender: NSSegmentedControl) {
            guard sender.selectedSegment >= 0 else { return }
            parent.selectedIndex = sender.selectedSegment
        }
    }
}

/// The classic three diagonal lines in the window's bottom-right corner.
struct ResizeGrip: View {
    var body: some View {
        Canvas { context, size in
            let w = size.width
            for offset in stride(from: 3, through: w - 1, by: 4) {
                var path = Path()
                path.move(to: CGPoint(x: w, y: w - offset))
                path.addLine(to: CGPoint(x: w - offset, y: w))
                context.stroke(path, with: .color(.secondary.opacity(0.35)), lineWidth: 1)
            }
        }
        .frame(width: 12, height: 12)
        .help("Drag to resize")
    }
}

/// One row of the settings sidebar, System Settings style: a small coloured
/// tile with a white symbol, and an accent-coloured selection.
struct SidebarItem: View {
    let pane: SettingsPane
    let isSelected: Bool
    let action: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: pane.icon)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 22, height: 22)
                    .background(
                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                            .fill(pane.tint.gradient)
                    )
                Text(pane.title)
                    .font(.system(size: 13))
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 6)
            .padding(.vertical, 5)
            .foregroundColor(isSelected ? .white : .primary)
            .background(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(isSelected ? Color.accentColor : Color.primary.opacity(hovering ? 0.06 : 0))
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
    }
}

/// A status line: name (with an ⓘ that explains it) on the left, a coloured
/// dot and the state on the right. Problems (red / orange) are written in
/// their colour; everything else stays a calm grey, like System Settings.
struct StatusRow: View {
    let title: String
    let status: String
    let color: Color
    var hint: String?
    @State private var showHint = false
    @State private var hovering = false

    private var isProblem: Bool { color == .red || color == .orange }

    var body: some View {
        HStack(spacing: 4) {
            Text(title)
                .font(.system(size: 13))
            if let hint = hint {
                Button(action: { showHint.toggle() }) {
                    Image(systemName: "info.circle")
                        .font(.system(size: 11))
                        .foregroundColor(hovering ? .accentColor : .secondary.opacity(0.8))
                        .frame(width: 18, height: 18)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .onHover { hovering = $0 }
                .help(hint)
                .popover(isPresented: $showHint, arrowEdge: .top) {
                    Text(hint)
                        .font(.system(size: 12))
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(width: 280, alignment: .leading)
                        .padding(12)
                }
            }
            Spacer(minLength: 16)
            HStack(spacing: 7) {
                Circle()
                    .fill(color)
                    .frame(width: 7, height: 7)
                Text(status)
                    .font(.system(size: 13))
                    .foregroundColor(isProblem ? color : .secondary)
                    .lineLimit(1)
            }
        }
        .padding(.vertical, 9)
        .frame(minHeight: 40)
    }
}

/// Fork: the links on the About page.
enum AboutLinks {
    static let website = URL(string: "https://nicoserenade.com")!
    static let youtube = URL(string: "https://www.youtube.com/@nicoserenade")!
    static let substack = URL(string: "https://nicoserenade.substack.com")!
    static let github = URL(string: "https://github.com/NicoSerenade")!
    static let androidApp = URL(string: "https://play.google.com/store/apps/details?id=com.sidescreen.app")!
}

/// One numbered step of the How to Use guide.
struct StepRow<Accessory: View>: View {
    let number: Int
    let title: String
    let detail: String
    let accessory: Accessory

    init(number: Int, title: String, detail: String, @ViewBuilder accessory: () -> Accessory) {
        self.number = number
        self.title = title
        self.detail = detail
        self.accessory = accessory()
    }

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Text("\(number)")
                .font(.system(size: 11, weight: .bold).monospacedDigit())
                .foregroundColor(.white)
                .frame(width: 22, height: 22)
                .background(Circle().fill(Color.accentColor.gradient))
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 13, weight: .medium))
                Text(detail)
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .textSelection(.enabled)
            }
            Spacer(minLength: 12)
            accessory
        }
        .padding(.vertical, 11)
    }
}

extension StepRow where Accessory == EmptyView {
    init(number: Int, title: String, detail: String) {
        self.init(number: number, title: title, detail: detail) { EmptyView() }
    }
}

/// A row that opens a web page: icon tile, name, address, and an arrow.
/// The whole row is the button.
struct LinkRow: View {
    let title: String
    let detail: String
    let icon: String
    let tint: Color
    let url: URL
    @State private var hovering = false

    var body: some View {
        Button(action: { NSWorkspace.shared.open(url) }) {
            SettingsRow(title, subtitle: detail, icon: icon, tint: tint) {
                Image(systemName: "arrow.up.right")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(hovering ? .accentColor : .secondary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .help(url.absoluteString)
    }
}

/// A small heading inside the resolution list ("16:10  Widescreen").
struct ResolutionGroupHeader: View {
    let name: String
    let detail: String

    var body: some View {
        HStack(spacing: 6) {
            Text(name)
                .font(.system(size: 11, weight: .semibold))
            Text(detail)
                .font(.system(size: 11))
                .foregroundColor(.secondary)
        }
        .padding(.horizontal, 8)
        .padding(.top, 8)
        .padding(.bottom, 3)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct ResolutionRow: View {
    let resolution: String
    let isSelected: Bool
    let action: () -> Void
    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            HStack {
                Text(resolution.replacingOccurrences(of: "x", with: " × "))
                    .font(.system(size: 13).monospacedDigit())
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 11, weight: .semibold))
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .foregroundColor(isSelected ? .white : .primary)
            .background(
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .fill(isSelected ? Color.accentColor : (isHovered ? Color.primary.opacity(0.06) : Color.clear))
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
    }
}

/// A tiny screen outline that turns and flips with the settings, so the
/// rotation row shows what it will do.
struct RotationPreview: View {
    let rotation: Int
    let flipHorizontal: Bool
    let flipVertical: Bool

    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .strokeBorder(Color.accentColor, lineWidth: 1.5)
            // A corner marker, so flips are visible too.
            RoundedRectangle(cornerRadius: 1)
                .fill(Color.accentColor)
                .frame(width: 6, height: 3)
                .padding(3)
        }
        .frame(width: 26, height: 17)
        .scaleEffect(x: flipHorizontal ? -1 : 1, y: flipVertical ? -1 : 1)
        .rotationEffect(.degrees(Double(rotation)))
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: rotation)
        .frame(width: 28, height: 28)
    }
}

// MARK: - Display Settings

class DisplaySettings: ObservableObject {
    private let defaults = UserDefaults.standard
    private let keyPrefix = "SideScreen_"

    @Published var resolution: String {
        didSet { save("resolution", resolution) }
    }
    @Published var refreshRate: Int {
        didSet { save("refreshRate", refreshRate) }
    }
    @Published var hiDPI: Bool {
        didSet { save("hiDPI", hiDPI) }
    }
    @Published var bitrate: Int {
        didSet { save("bitrate", bitrate) }
    }
    @Published var quality: String {
        didSet { save("quality", quality) }
    }
    @Published var gamingBoost: Bool {
        didSet { save("gamingBoost", gamingBoost) }
    }
    @Published var port: UInt16 {
        didSet { save("port", Int(port)) }
    }
    @Published var rotation: Int {
        didSet { save("rotation", rotation) }
    }
    @Published var flipHorizontal: Bool {
        didSet { save("flipHorizontal", flipHorizontal) }
    }
    @Published var flipVertical: Bool {
        didSet { save("flipVertical", flipVertical) }
    }
    @Published var showAllResolutions: Bool {
        didSet { save("showAllResolutions", showAllResolutions) }
    }
    @Published var customWidth: Int {
        didSet { save("customWidth", customWidth) }
    }
    @Published var customHeight: Int {
        didSet { save("customHeight", customHeight) }
    }
    @Published var touchEnabled: Bool {
        didSet { save("touchEnabled", touchEnabled) }
    }
    @Published var connectionMode: ConnectionMode {
        didSet { save("connectionMode", connectionMode.rawValue) }
    }
    @Published var autoStartStreamingOnLaunch: Bool {
        didSet { save("autoStartStreamingOnLaunch", autoStartStreamingOnLaunch) }
    }
    @Published var startupMode: ConnectionMode {
        didSet { save("startupMode", startupMode.rawValue) }
    }

    // Runtime state (not persisted)
    @Published var displayCreated = false
    @Published var clientConnected = false
    /// Device name of the wireless client currently streaming (nil when none).
    /// WirelessSection reads this to show a "Connected" badge on the matching row.
    @Published var currentWirelessDevice: String?
    /// One-time wireless pairing code (issue #35). Non-nil only while the
    /// server is running in wireless mode; never persisted.
    @Published var pairingCode: String?
    @Published var hasScreenRecordingPermission = false
    @Published var hasAccessibilityPermission = false
    /// Mirrors `NSScreen.screensHaveSeparateSpaces`. When the user has turned
    /// off "Displays have separate Spaces", macOS blanks every other display
    /// (including our virtual one) whenever any app goes fullscreen — the
    /// tablet shows black while the stream keeps flowing (issue #50). The
    /// setting only takes effect after logout, so this is a per-session fact.
    @Published var displaysHaveSeparateSpaces = true
    @Published var adbInstalled = false
    @Published var adbReverseConfigured = false
    @Published var usbDeviceConnected = false
    @Published var wifiConnected = false
    @Published var listeningAddress: String?
    @Published var isRunning = false
    @Published var currentFPS: Double = 0
    @Published var currentBitrate: Double = 0
    @Published var captureMethod: String = "Initializing..."

    var onToggleServer: (() -> Void)?

    init() {
        self.resolution = defaults.string(forKey: keyPrefix + "resolution") ?? "1920x1200"
        self.refreshRate = defaults.object(forKey: keyPrefix + "refreshRate") as? Int ?? 60  // Default: 60 — balanced for most tablets. 120 may saturate high-res panel pipelines.
        self.hiDPI = defaults.bool(forKey: keyPrefix + "hiDPI")
        self.bitrate = defaults.object(forKey: keyPrefix + "bitrate") as? Int ?? 1000  // Default: 1000 Mbps
        self.quality = defaults.string(forKey: keyPrefix + "quality") ?? "ultralow"  // Default: fastest encoding
        self.gamingBoost = defaults.bool(forKey: keyPrefix + "gamingBoost")
        // Default port 54321 (was 8888 in <=0.7.1; 8888 collides with jupyter/splunk/HP printers).
        // Existing users keep their saved value.
        self.port = UInt16(defaults.object(forKey: keyPrefix + "port") as? Int ?? 54321)
        self.rotation = defaults.object(forKey: keyPrefix + "rotation") as? Int ?? 0
        self.flipHorizontal = defaults.bool(forKey: keyPrefix + "flipHorizontal")
        self.flipVertical = defaults.bool(forKey: keyPrefix + "flipVertical")
        self.showAllResolutions = defaults.bool(forKey: keyPrefix + "showAllResolutions")
        self.customWidth = defaults.object(forKey: keyPrefix + "customWidth") as? Int ?? 1920
        self.customHeight = defaults.object(forKey: keyPrefix + "customHeight") as? Int ?? 1200
        self.touchEnabled = defaults.object(forKey: keyPrefix + "touchEnabled") as? Bool ?? true
        let modeRaw = defaults.string(forKey: keyPrefix + "connectionMode") ?? ConnectionMode.usb.rawValue
        self.connectionMode = ConnectionMode(rawValue: modeRaw) ?? .usb
        self.autoStartStreamingOnLaunch = defaults.object(forKey: keyPrefix + "autoStartStreamingOnLaunch") as? Bool ?? false
        let startupRaw = defaults.string(forKey: keyPrefix + "startupMode") ?? modeRaw
        self.startupMode = ConnectionMode(rawValue: startupRaw) ?? .usb

        print("Loaded settings: \(resolution) @ \(refreshRate)Hz, bitrate=\(bitrate), quality=\(quality)")
    }

    private func save(_ key: String, _ value: Any) {
        defaults.set(value, forKey: keyPrefix + key)
    }

    /// The tablet-specific slice of the settings, plus the display position
    /// VirtualDisplayManager last saved (same `SideScreen_` keys).
    var profileSettings: ProfileSettings {
        let hasPosition = defaults.bool(forKey: keyPrefix + "hasPosition")
        return ProfileSettings(
            resolution: resolution,
            refreshRate: refreshRate,
            hiDPI: hiDPI,
            rotation: rotation,
            flipHorizontal: flipHorizontal,
            flipVertical: flipVertical,
            bitrate: bitrate,
            quality: quality,
            gamingBoost: gamingBoost,
            touchEnabled: touchEnabled,
            positionX: hasPosition ? defaults.integer(forKey: keyPrefix + "positionX") : nil,
            positionY: hasPosition ? defaults.integer(forKey: keyPrefix + "positionY") : nil
        )
    }

    /// Make `profile` the current settings. Only changed values are assigned,
    /// so observers fire just for what actually differs.
    func apply(_ profile: ProfileSettings) {
        if resolution != profile.resolution { resolution = profile.resolution }
        if refreshRate != profile.refreshRate { refreshRate = profile.refreshRate }
        if hiDPI != profile.hiDPI { hiDPI = profile.hiDPI }
        if rotation != profile.rotation { rotation = profile.rotation }
        if flipHorizontal != profile.flipHorizontal { flipHorizontal = profile.flipHorizontal }
        if flipVertical != profile.flipVertical { flipVertical = profile.flipVertical }
        if bitrate != profile.bitrate { bitrate = profile.bitrate }
        if quality != profile.quality { quality = profile.quality }
        if gamingBoost != profile.gamingBoost { gamingBoost = profile.gamingBoost }
        if touchEnabled != profile.touchEnabled { touchEnabled = profile.touchEnabled }
        if let x = profile.positionX, let y = profile.positionY {
            save("positionX", x)
            save("positionY", y)
            save("hasPosition", true)
        } else {
            defaults.removeObject(forKey: keyPrefix + "hasPosition")
        }
    }

    struct ResolutionGroup: Identifiable {
        let id = UUID()
        let name: String
        let ratio: String
        let resolutions: [String]
    }

    static let resolutionGroups: [ResolutionGroup] = [
        ResolutionGroup(name: "16:10", ratio: "Widescreen", resolutions: [
            "1280x800", "1440x900", "1680x1050", "1920x1200", "2304x1440", "2560x1600"
        ]),
        ResolutionGroup(name: "16:9", ratio: "HD/4K", resolutions: [
            "1280x720", "1366x768", "1600x900", "1920x1080", "2560x1440", "3840x2160"
        ]),
        ResolutionGroup(name: "4:3", ratio: "Classic", resolutions: [
            "1024x768", "1280x960", "1600x1200"
        ]),
        ResolutionGroup(name: "3:2", ratio: "Surface/Pixel", resolutions: [
            "1920x1280", "2160x1440", "2736x1824"
        ]),
        ResolutionGroup(name: "5:3", ratio: "Tablet Wide", resolutions: [
            "2000x1200", "2560x1536", "2800x1680"
        ]),
        ResolutionGroup(name: "4:3", ratio: "iPad", resolutions: [
            "2048x1536", "2224x1668", "2388x1668", "2732x2048"
        ])
    ]

    static let commonResolutions = [
        "1920x1080", "1920x1200", "2560x1440", "2560x1600"
    ]

    static var allResolutions: [String] {
        resolutionGroups.flatMap { $0.resolutions }
    }

    var effectiveBitrate: Int {
        return gamingBoost ? 1000 : bitrate
    }

    var effectiveQuality: String {
        return gamingBoost ? "ultralow" : quality
    }

    var effectiveRefreshRate: Int {
        return gamingBoost ? 120 : refreshRate
    }

    func toggleServer() {
        onToggleServer?()
    }

    func resetToDefaults() {
        let keys = ["resolution", "refreshRate", "hiDPI", "bitrate", "quality",
                    "gamingBoost", "port", "rotation", "flipHorizontal", "flipVertical", "showAllResolutions",
                    "customWidth", "customHeight", "touchEnabled", "autoStartStreamingOnLaunch", "startupMode"]
        for key in keys {
            defaults.removeObject(forKey: keyPrefix + key)
        }

        resolution = "1920x1200"
        refreshRate = 120  // Default: highest FPS
        hiDPI = false
        bitrate = 1000  // Default: 1000 Mbps
        quality = "ultralow"  // Default: fastest encoding
        gamingBoost = false
        port = 54321
        rotation = 0
        flipHorizontal = false
        flipVertical = false
        showAllResolutions = false
        customWidth = 1920
        customHeight = 1200
        touchEnabled = true
        autoStartStreamingOnLaunch = false
        startupMode = .usb

        print("Settings reset to defaults")
    }

    var resolutionSize: (width: Int, height: Int) {
        let parts = resolution.split(separator: "x")
        let baseWidth = Int(parts[0]) ?? 1920
        let baseHeight = Int(parts[1]) ?? 1200
        if rotation == 90 || rotation == 270 {
            return (baseHeight, baseWidth)
        }
        return (baseWidth, baseHeight)
    }

    static func isValidCustomResolution(width: Int, height: Int) -> Bool {
        width >= 640 && width <= 7680 && height >= 480 && height <= 4320
    }

    func applyCustomResolution() {
        if DisplaySettings.isValidCustomResolution(width: customWidth, height: customHeight) {
            resolution = "\(customWidth)x\(customHeight)"
        }
    }
}

// MARK: - Window Controller

class SettingsWindowController: NSWindowController, NSWindowDelegate {
    convenience init(settings: DisplaySettings) {
        let window = ConstrainedWindow(
            contentRect: NSRect(origin: .zero, size: SettingsView.windowSize),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )

        window.title = "NicosSideScreen"
        // Fork: the settings window is always dark.
        window.appearance = NSAppearance(named: .darkAqua)
        window.titlebarAppearsTransparent = true
        window.backgroundColor = .windowBackgroundColor
        window.isMovableByWindowBackground = true
        window.center()
        window.contentView = NSHostingView(rootView: SettingsView(settings: settings))
        // Resizable within limits; the size is remembered between launches.
        window.contentMinSize = SettingsView.minWindowSize
        window.contentMaxSize = SettingsView.maxWindowSize
        window.setFrameAutosaveName("SideScreenSettingsWindow")
        window.isReleasedWhenClosed = false

        self.init(window: window)
        window.delegate = self
    }

    func windowDidMove(_ notification: Notification) {
        guard let window = notification.object as? NSWindow,
              let screen = window.screen ?? NSScreen.main else { return }

        var frame = window.frame
        let visibleFrame = screen.visibleFrame
        let minVisibleWidth: CGFloat = 100
        let minVisibleHeight: CGFloat = 50

        if frame.maxX < visibleFrame.minX + minVisibleWidth {
            frame.origin.x = visibleFrame.minX - frame.width + minVisibleWidth
        } else if frame.minX > visibleFrame.maxX - minVisibleWidth {
            frame.origin.x = visibleFrame.maxX - minVisibleWidth
        }

        if frame.maxY < visibleFrame.minY + minVisibleHeight {
            frame.origin.y = visibleFrame.minY - frame.height + minVisibleHeight
        } else if frame.minY > visibleFrame.maxY - minVisibleHeight {
            frame.origin.y = visibleFrame.maxY - minVisibleHeight
        }

        if window.frame != frame {
            window.setFrame(frame, display: true)
        }
    }
}

class ConstrainedWindow: NSWindow {
    override func constrainFrameRect(_ frameRect: NSRect, to screen: NSScreen?) -> NSRect {
        guard let screen = screen ?? self.screen ?? NSScreen.main else {
            return frameRect
        }

        var constrainedRect = frameRect
        let visibleFrame = screen.visibleFrame
        let minVisibleWidth: CGFloat = 100
        let minVisibleHeight: CGFloat = 50

        if constrainedRect.maxX < visibleFrame.minX + minVisibleWidth {
            constrainedRect.origin.x = visibleFrame.minX - constrainedRect.width + minVisibleWidth
        } else if constrainedRect.minX > visibleFrame.maxX - minVisibleWidth {
            constrainedRect.origin.x = visibleFrame.maxX - minVisibleWidth
        }

        if constrainedRect.maxY < visibleFrame.minY + minVisibleHeight {
            constrainedRect.origin.y = visibleFrame.minY - constrainedRect.height + minVisibleHeight
        } else if constrainedRect.minY > visibleFrame.maxY - minVisibleHeight {
            constrainedRect.origin.y = visibleFrame.maxY - minVisibleHeight
        }

        return constrainedRect
    }
}

// MARK: - Wireless Section

struct WirelessSection: View {
    @ObservedObject var settings: DisplaySettings
    let pairedDeviceStore: PairedDeviceStore
    @State private var qrImage: NSImage?
    @State private var pairedDevices: [PairedDevice] = []
    @State private var showResetConfirm = false
    /// Used to force the relative-time labels to recompute every tick even when
    /// the underlying lastConnected timestamp hasn't changed (e.g. while a
    /// device is disconnected and we still want "5 minutes ago" to count up).
    @State private var nowTick: Date = Date()

    var body: some View {
        VStack(spacing: 22) {
            if !settings.isRunning {
                SettingsSection {
                    NoticeRow(symbol: "exclamationmark.triangle.fill", tint: .orange,
                              message: "Click Start in the sidebar to begin listening, then scan the QR.")
                }
            }

            SettingsSection("Pair Device") {
                VStack(spacing: 8) {
                    if let qr = qrImage {
                        Image(nsImage: qr)
                            .interpolation(.none)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 170, height: 170)
                            .padding(10)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(Color.white)
                            )
                    } else {
                        Text("Generating QR…").foregroundColor(.secondary)
                    }
                    Text("Scan this QR from Side Screen Android (Wireless tab)")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.top, 4)
                    // verbatim: keep the port as "54321", not "54.321".
                    Text(verbatim: LANAddressResolver.primaryIPv4().map { "Listening: \($0):\(settings.port)" } ?? "WiFi disconnected — no LAN address")
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)

                if let code = settings.pairingCode {
                    RowDivider()
                    VStack(spacing: 6) {
                        Text("No camera on your tablet?")
                            .font(.system(size: 12, weight: .medium))
                        Text(PairingCode.display(code))
                            .font(.system(size: 28, weight: .semibold, design: .monospaced))
                            .kerning(3)
                            .textSelection(.enabled)
                        Text("Type this one-time code in the Android app instead.\nA new code is issued after each pairing.")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                }
            }

            SettingsSection("Paired Devices (\(pairedDevices.count))") {
                if pairedDevices.isEmpty {
                    SettingsRow("No devices paired yet.")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(pairedDevices, id: \.name) { device in
                        let isLive = settings.currentWirelessDevice == device.name
                        SettingsRow(device.name,
                                    subtitle: isLive ? "Connected" : relativeTimeString(from: device.lastConnected, to: nowTick),
                                    icon: "ipad.landscape",
                                    tint: isLive ? .green : .gray) {
                            Button("Forget") {
                                pairedDeviceStore.forget(name: device.name)
                                refreshPaired()
                            }
                            .controlSize(.small)
                        }
                        RowDivider()
                    }
                }
                if pairedDevices.isEmpty { RowDivider() }
                SettingsRow("Reset Token", subtitle: "Forget all devices; each one must scan the new QR.") {
                    Button("Reset…", role: .destructive) {
                        showResetConfirm = true
                    }
                    .controlSize(.small)
                }
            } trailing: {
                Button(action: {
                    nowTick = Date()
                    refreshPaired()
                }) {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 12, weight: .medium))
                }
                .buttonStyle(.borderless)
                .help("Refresh list and timestamps")
            }
        }
        .onAppear {
            refreshQR()
            refreshPaired()
            nowTick = Date()
        }
        // One-parameter onChange(of:perform:) works on macOS 13+. The
        // two-parameter form requires macOS 14 and would block Ventura.
        // Deprecation is a compile-time warning only on Xcode 15+ SDKs.
        .onChange(of: settings.port) { _ in refreshQR() }
        .onReceive(Timer.publish(every: 5, on: .main, in: .common).autoconnect()) { now in
            nowTick = now
            refreshPaired()
        }
        .alert("Reset Token?", isPresented: $showResetConfirm) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                _ = WirelessAuth.reset()
                pairedDeviceStore.clear()
                refreshQR()
                refreshPaired()
            }
        } message: {
            Text("This will disconnect all paired devices. They will need to scan the new QR to connect again.")
        }
    }

    private func refreshQR() {
        let token = WirelessAuth.loadOrCreate()
        let host = LANAddressResolver.primaryIPv4() ?? "0.0.0.0"
        let name = Host.current().localizedName ?? "Mac"
        let url = PairingURL.build(host: host, port: settings.port, token: token, name: name)
        qrImage = QRRenderer.render(url: url, size: 180)
    }

    private func refreshPaired() {
        pairedDevices = pairedDeviceStore.all()
    }

    private func relativeTimeString(from past: Date, to now: Date) -> String {
        let elapsed = max(0, now.timeIntervalSince(past))
        if elapsed < 30 { return "just now" }
        if elapsed < 60 { return "\(Int(elapsed)) seconds ago" }
        if elapsed < 3600 {
            let m = Int(elapsed / 60)
            return "\(m) minute\(m == 1 ? "" : "s") ago"
        }
        if elapsed < 86400 {
            let h = Int(elapsed / 3600)
            return "\(h) hour\(h == 1 ? "" : "s") ago"
        }
        let d = Int(elapsed / 86400)
        return "\(d) day\(d == 1 ? "" : "s") ago"
    }
}
