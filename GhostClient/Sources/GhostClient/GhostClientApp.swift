import SwiftUI
import AppKit

@main
struct GhostClientApp: App {
    var body: some Scene {
        WindowGroup {
            LauncherView()
                .frame(minWidth: 760, minHeight: 520)
                .preferredColorScheme(.dark)
        }
        .windowStyle(.titleBar)
    }
}

struct LauncherView: View {
    @State private var selectedTab = "Home"
    @State private var mods: [URL] = []
    @State private var logs = "GhostClient gestart.\n"
    @State private var javaPath = "/usr/bin/java"
    @State private var arguments = ""

    private let tabs = ["Home", "Mods", "Logs"]

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("GHOSTCLIENT")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                    Text("Minecraft Java Launcher")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }
                Spacer()
                Circle().fill(Color.green).frame(width: 8, height: 8)
                Text("READY").font(.caption).foregroundColor(.secondary)
            }
            .padding(20)

            HStack(spacing: 8) {
                ForEach(tabs, id: \.self) { tab in
                    Button(tab) { selectedTab = tab }
                        .buttonStyle(.plain)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(selectedTab == tab ? Color.white.opacity(0.13) : Color.clear)
                        .cornerRadius(8)
                }
                Spacer()
            }
            .padding(.horizontal, 16)

            Divider().padding(.top, 12)

            Group {
                switch selectedTab {
                case "Mods": modsPage
                case "Logs": logsPage
                default: homePage
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding(20)
        }
        .background(Color(red: 0.09, green: 0.10, blue: 0.12))
        .foregroundColor(.white)
    }

    private var homePage: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Welcome back").font(.system(size: 26, weight: .semibold))
            Text("GhostClient is a starter launcher interface. Minecraft sign-in, version downloads, Fabric setup and automatic launch arguments are not implemented yet.")
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            GroupBox("Java configuration") {
                VStack(alignment: .leading, spacing: 10) {
                    TextField("Java executable path", text: $javaPath)
                    Text("Launch arguments")
                        .foregroundColor(.secondary)
                    TextEditor(text: $arguments)
                        .frame(height: 90)
                    Text("Use only trusted launch arguments. Do not paste passwords or access tokens here.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(6)
            }

            HStack {
                Label("Minecraft integration not configured", systemImage: "info.circle")
                    .foregroundColor(.secondary)
                Spacer()
            }
            Spacer()
        }
    }

    private var modsPage: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Installed mods").font(.title2.bold())
                Spacer()
                Button("Add .jar mod") { addMod() }
            }
            if mods.isEmpty {
                Text("No mods added yet. Add trusted Fabric .jar files here.")
                    .foregroundColor(.secondary)
            } else {
                List {
                    ForEach(mods, id: \.path) { mod in
                        HStack {
                            Image(systemName: "shippingbox")
                            Text(mod.lastPathComponent)
                            Spacer()
                            Button("Remove") { removeMod(mod) }
                        }
                    }
                }
                .frame(minHeight: 180)
            }
            Spacer()
        }
    }

    private var logsPage: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Launcher logs").font(.title2.bold())
                Spacer()
                Button("Clear") { logs = "" }
            }
            TextEditor(text: $logs)
                .font(.system(size: 11, design: .monospaced))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func addMod() {
        let panel = NSOpenPanel()
        panel.allowedFileTypes = ["jar"]
        panel.allowsMultipleSelection = true
        panel.canChooseDirectories = false
        if panel.runModal() == .OK {
            mods.append(contentsOf: panel.urls)
            logs += "Selected \(panel.urls.count) mod file(s).\n"
        }
    }

    private func removeMod(_ mod: URL) {
        mods.removeAll { $0 == mod }
        logs += "Removed from list: \(mod.lastPathComponent)\n"
    }
}
