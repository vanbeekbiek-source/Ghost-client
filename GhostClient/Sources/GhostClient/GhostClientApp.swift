
import SwiftUI
import AppKit
import Foundation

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
    @State private var javaStatus = "Nog niet gecontroleerd"
    @State private var launcherStatus = "Niet gecontroleerd"

    private let tabs = ["Home", "Mods", "Logs"]
    private let launcherPath = "/Applications/Minecraft.app"

    private var minecraftFolder: URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Application Support/minecraft")
    }

    private var modsFolder: URL {
        minecraftFolder.appendingPathComponent("mods")
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("GHOSTCLIENT")
                        .font(.system(size: 22, weight: .bold))
                    Text("Minecraft Java Client")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }

                Spacer()

                Circle()
                    .fill(Color.green)
                    .frame(width: 8, height: 8)

                Text("READY")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(20)

            HStack(spacing: 8) {
                ForEach(tabs, id: \.self) { tab in
                    Button(tab) {
                        selectedTab = tab
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(
                        selectedTab == tab
                        ? Color.white.opacity(0.13)
                        : Color.clear
                    )
                    .cornerRadius(8)
                }
                Spacer()
            }
            .padding(.horizontal, 16)

            Divider().padding(.top, 12)

            Group {
                switch selectedTab {
                case "Mods":
                    modsPage
                case "Logs":
                    logsPage
                default:
                    homePage
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(20)
        }
        .background(Color(red: 0.09, green: 0.10, blue: 0.12))
        .foregroundColor(.white)
        .onAppear {
            loadMods()
            checkJava()
            checkLauncher()
        }
    }

    private var homePage: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Welcome to GhostClient")
                .font(.system(size: 27, weight: .semibold))

            Text("Your Minecraft client for macOS.")
                .foregroundColor(.secondary)

            GroupBox("Minecraft") {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "gamecontroller")
                        Text("Minecraft Launcher")
                        Spacer()
                        Text(launcherStatus)
                            .foregroundColor(.secondary)
                    }

                    Button(action: openMinecraft) {
                        Label(
                            "Open Minecraft Launcher",
                            systemImage: "play.fill"
                        )
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.green)
                }
                .padding(6)
            }

            GroupBox("Java configuration") {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "terminal")
                        Text("Java 21")
                        Spacer()
                        Text(javaStatus)
                            .foregroundColor(.secondary)
                    }

                    Button("Check Java 21") {
                        checkJava()
                    }
                }
                .padding(6)
            }

            GroupBox("Quick actions") {
                HStack {
                    Button("Open Minecraft folder") {
                        openFolder(minecraftFolder)
                    }

                    Spacer()

                    Button("Open Mods") {
                        openFolder(modsFolder)
                    }
                }
                .padding(6)
            }

            Spacer()
        }
    }

    private var modsPage: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Installed mods")
                    .font(.title2.bold())

                Spacer()

                Button("Add .jar mod") {
                    addMod()
                }
            }

            Text("Mods worden opgeslagen in je echte Minecraft mods-map.")
                .font(.caption)
                .foregroundColor(.secondary)

            if mods.isEmpty {
                Spacer()
                Text("Geen mods gevonden.")
                    .foregroundColor(.secondary)
                Spacer()
            } else {
                List {
                    ForEach(mods, id: \.path) { mod in
                        HStack {
                            Image(systemName: "shippingbox")
                            Text(mod.lastPathComponent)

                            Spacer()

                            Button("Remove") {
                                removeMod(mod)
                            }
                            .foregroundColor(.red)
                        }
                    }
                }
            }

            Button("Open Mods Folder") {
                openFolder(modsFolder)
            }
        }
    }

    private var logsPage: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Launcher logs")
                    .font(.title2.bold())

                Spacer()

                Button("Clear") {
                    logs = ""
                }
            }

            TextEditor(text: $logs)
                .font(.system(size: 11, design: .monospaced))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func checkLauncher() {
        if FileManager.default.fileExists(atPath: launcherPath) {
            launcherStatus = "Installed"
            logs += "Minecraft Launcher gevonden.\n"
        } else {
            launcherStatus = "Not found"
            logs += "Minecraft Launcher niet gevonden.\n"
        }
    }

    private func openMinecraft() {
        let appURL = URL(fileURLWithPath: launcherPath)

        guard FileManager.default.fileExists(atPath: launcherPath) else {
            logs += "FOUT: Minecraft Launcher niet gevonden.\n"
            NSWorkspace.shared.open(
                URL(string: "https://www.minecraft.net/download")!
            )
            return
        }

        let success = NSWorkspace.shared.open(appURL)

        if success {
            logs += "Minecraft Launcher geopend.\n"
        } else {
            logs += "FOUT: Minecraft Launcher kon niet openen.\n"
        }
    }

    private func checkJava() {
        let process = Process()
        let pipe = Pipe()

        process.executableURL = URL(
            fileURLWithPath: "/usr/libexec/java_home"
        )
        process.arguments = ["-v", "21"]
        process.standardOutput = pipe
        process.standardError = pipe

        do {
            try process.run()
            process.waitUntilExit()

            if process.terminationStatus == 0 {
                let output = pipe.fileHandleForReading
                    .readDataToEndOfFile()

                let path = String(
                    data: output,
                    encoding: .utf8
                )?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

                javaStatus = "Installed"
                logs += "Java 21 gevonden: \(path)\n"
            } else {
                javaStatus = "Not installed"
                logs += "Java 21 niet gevonden.\n"
            }
        } catch {
            javaStatus = "Error"
            logs += "Java controle mislukt: \(error.localizedDescription)\n"
        }
    }

    private func loadMods() {
        do {
            try FileManager.default.createDirectory(
                at: modsFolder,
                withIntermediateDirectories: true
            )

            let files = try FileManager.default.contentsOfDirectory(
                at: modsFolder,
                includingPropertiesForKeys: nil
            )

            mods = files.filter {
                $0.pathExtension.lowercased() == "jar"
            }

            logs += "\(mods.count) mod(s) gevonden.\n"
        } catch {
            logs += "Mods laden mislukt: \(error.localizedDescription)\n"
        }
    }

    private func addMod() {
        let panel = NSOpenPanel()
        panel.allowedFileTypes = ["jar"]
        panel.allowsMultipleSelection = true
        panel.canChooseDirectories = false

        if panel.runModal() == .OK {
            for source in panel.urls {
                let destination = modsFolder
                    .appendingPathComponent(source.lastPathComponent)

                do {
                    if FileManager.default.fileExists(
                        atPath: destination.path
                    ) {
                        try FileManager.default.removeItem(
                            at: destination
                        )
                    }

                    try FileManager.default.copyItem(
                        at: source,
                        to: destination
                    )

                    logs += "Mod geïnstalleerd: \(source.lastPathComponent)\n"
                } catch {
                    logs += "Mod installeren mislukt: \(error.localizedDescription)\n"
                }
            }

            loadMods()
        }
    }

    private func removeMod(_ mod: URL) {
        do {
            try FileManager.default.removeItem(at: mod)
            logs += "Mod verwijderd: \(mod.lastPathComponent)\n"
            loadMods()
        } catch {
            logs += "Verwijderen mislukt: \(error.localizedDescription)\n"
        }
    }

    private func openFolder(_ folder: URL) {
        do {
            try FileManager.default.createDirectory(
                at: folder,
                withIntermediateDirectories: true
            )

            NSWorkspace.shared.open(folder)
            logs += "Map geopend: \(folder.path)\n"
        } catch {
            logs += "Map openen mislukt: \(error.localizedDescription)\n"
        }
    }
}
