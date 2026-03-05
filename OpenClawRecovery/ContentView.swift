import SwiftUI
import Foundation

struct ContentView: View {
    @State private var isRecovering = false
    @State private var statusMessage = ""
    @State private var availableBackups: [String] = []
    
    var body: some View {
        VStack(spacing: 15) {
            Text("🔧 OpenClaw Recovery")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Revert config to backup & restart")
                .font(.caption)
                .foregroundColor(.secondary)
            
            if !statusMessage.isEmpty {
                Text(statusMessage)
                    .font(.caption)
                    .foregroundColor(statusMessage.contains("Success") ? .green : .red)
                    .multilineTextAlignment(.center)
            }
            
            VStack(spacing: 8) {
                Button(action: {
                    performRecovery(backupSuffix: ".bak")
                }) {
                    HStack {
                        Image(systemName: "clock.arrow.circlepath")
                        Text("Latest Backup")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(isRecovering)
                
                Button(action: {
                    performRecovery(backupSuffix: ".bak.1")
                }) {
                    HStack {
                        Image(systemName: "clock.badge.exclamationmark")
                        Text("Previous Backup")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .disabled(isRecovering)
            }
            
            Divider()
            
            Button(action: {
                showConfigDirectory()
            }) {
                HStack {
                    Image(systemName: "folder")
                    Text("Show Config Directory")
                }
                .font(.caption)
            }
            .buttonStyle(.plain)
            .foregroundColor(.blue)
            
            if isRecovering {
                ProgressView()
                    .scaleEffect(0.8)
            }
        }
        .padding()
        .onAppear {
            loadAvailableBackups()
        }
    }
    
    private func loadAvailableBackups() {
        let configPath = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(".openclaw")
        
        availableBackups = []
        
        do {
            let files = try FileManager.default.contentsOfDirectory(at: configPath, includingPropertiesForKeys: nil)
            availableBackups = files
                .map { $0.lastPathComponent }
                .filter { $0.hasPrefix("openclaw.json.bak") }
                .sorted()
        } catch {
            print("Error loading backups: \(error)")
        }
    }
    
    private func performRecovery(backupSuffix: String) {
        isRecovering = true
        statusMessage = "Recovering..."
        
        DispatchQueue.global(qos: .userInitiated).async {
            let result = self.recoverConfig(backupSuffix: backupSuffix)
            
            DispatchQueue.main.async {
                self.isRecovering = false
                self.statusMessage = result.message
                
                if result.success {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        self.statusMessage = ""
                    }
                }
            }
        }
    }
    
    private func recoverConfig(backupSuffix: String) -> (success: Bool, message: String) {
        let homeDir = FileManager.default.homeDirectoryForCurrentUser
        let openclawDir = homeDir.appendingPathComponent(".openclaw")
        let currentConfigPath = openclawDir.appendingPathComponent("openclaw.json")
        let backupConfigPath = openclawDir.appendingPathComponent("openclaw.json\(backupSuffix)")
        
        // Check if backup exists
        guard FileManager.default.fileExists(atPath: backupConfigPath.path) else {
            return (false, "Backup file not found")
        }
        
        // Create autopsy filename with timestamp
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd-HHmmss"
        let timestamp = formatter.string(from: Date())
        let autopsyPath = openclawDir.appendingPathComponent("openclaw.json.autopsy-\(timestamp)")
        
        do {
            // Rename current config for autopsy
            if FileManager.default.fileExists(atPath: currentConfigPath.path) {
                try FileManager.default.moveItem(at: currentConfigPath, to: autopsyPath)
            }
            
            // Copy backup to current config
            try FileManager.default.copyItem(at: backupConfigPath, to: currentConfigPath)
            
            // Restart OpenClaw
            let killTask = Process()
            killTask.launchPath = "/usr/bin/pkill"
            killTask.arguments = ["-f", "openclaw"]
            killTask.launch()
            killTask.waitUntilExit()
            
            // Give it a moment to shut down
            Thread.sleep(forTimeInterval: 2.0)
            
            // Check if openclaw binary exists
            let openclawPath = "/opt/homebrew/bin/openclaw"
            guard FileManager.default.fileExists(atPath: openclawPath) else {
                return (false, "OpenClaw binary not found at \(openclawPath)")
            }
            
            // Restart it in background
            let restartTask = Process()
            restartTask.launchPath = openclawPath
            restartTask.arguments = ["gateway", "start"]
            restartTask.standardOutput = FileHandle.nullDevice
            restartTask.standardError = FileHandle.nullDevice
            try restartTask.run()
            
            return (true, "Success! Config reverted & OpenClaw restarted")
            
        } catch {
            return (false, "Error: \(error.localizedDescription)")
        }
    }
    
    private func showConfigDirectory() {
        let openclawDir = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(".openclaw")
        NSWorkspace.shared.open(openclawDir)
    }
}

#Preview {
    ContentView()
}