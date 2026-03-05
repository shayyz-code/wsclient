//
//  ContentView.swift
//  wsclient
//
//  Created by Ya Hs on 06/03/2026.
//

import SwiftUI
import Combine

struct ContentView: View {
    @StateObject private var client = WebSocketChatClient()

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            TextField("WebSocket URL (wss://...)", text: $client.urlText)
                .textFieldStyle(.roundedBorder)
                .disabled(client.isConnected)

            SecureField("Token", text: $client.tokenText)
                .textFieldStyle(.roundedBorder)
                .disabled(client.isConnected)

            HStack {
                Button("Connect") {
                    client.connect()
                }
                .disabled(client.isConnected || client.urlText.isEmpty)

                Button("Disconnect") {
                    client.disconnect()
                }
                .disabled(!client.isConnected)

                Spacer()

                Text(client.connectionLabel)
                    .foregroundStyle(client.isConnected ? .green : .secondary)
            }

            ScrollView {
                LazyVStack(alignment: .leading, spacing: 8) {
                    ForEach(client.messages) { message in
                        Text(message.text)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color.gray.opacity(0.15))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }
            }
            .frame(maxHeight: .infinity)

            HStack {
                TextField("Message", text: $client.outgoingMessage)
                    .textFieldStyle(.roundedBorder)

                Button("Send") {
                    client.sendMessage()
                }
                .disabled(!client.isConnected || client.outgoingMessage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }

            if !client.errorText.isEmpty {
                Text(client.errorText)
                    .foregroundStyle(.red)
            }
        }
        .padding()
        .frame(minWidth: 640, minHeight: 520)
    }
}

#Preview {
    ContentView()
}

struct ChatMessage: Identifiable {
    let id = UUID()
    let text: String
}

@MainActor
final class WebSocketChatClient: ObservableObject {
    @Published var urlText = ""
    @Published var tokenText = ""
    @Published var outgoingMessage = ""
    @Published var messages: [ChatMessage] = []
    @Published var connectionLabel = "Disconnected"
    @Published var errorText = ""
    @Published private(set) var isConnected = false

    private var socketTask: URLSessionWebSocketTask?

    func connect() {
        errorText = ""
        guard let url = URL(string: urlText), let scheme = url.scheme?.lowercased(), scheme == "ws" || scheme == "wss" else {
            errorText = "Enter a valid ws:// or wss:// URL."
            return
        }

        var request = URLRequest(url: url)
        let cleanToken = tokenText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !cleanToken.isEmpty {
            request.setValue("Bearer \(cleanToken)", forHTTPHeaderField: "Authorization")
        }

        let task = URLSession.shared.webSocketTask(with: request)
        socketTask = task
        task.resume()

        isConnected = true
        connectionLabel = "Connected"
        messages.append(ChatMessage(text: "Connected to \(url.absoluteString)"))
        receiveMessage()
    }

    func disconnect() {
        socketTask?.cancel(with: .normalClosure, reason: nil)
        socketTask = nil
        isConnected = false
        connectionLabel = "Disconnected"
    }

    func sendMessage() {
        let text = outgoingMessage.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else {
            return
        }
        guard let socketTask else {
            errorText = "Not connected."
            return
        }

        socketTask.send(.string(text)) { [weak self] error in
            Task { @MainActor in
                guard let self else { return }
                if let error {
                    self.errorText = error.localizedDescription
                    self.connectionLabel = "Error"
                    return
                }
                self.messages.append(ChatMessage(text: "You: \(text)"))
                self.outgoingMessage = ""
            }
        }
    }

    private func receiveMessage() {
        guard let socketTask else { return }

        socketTask.receive { [weak self] result in
            Task { @MainActor in
                guard let self else { return }
                switch result {
                case let .success(message):
                    switch message {
                    case let .string(text):
                        self.messages.append(ChatMessage(text: "Remote: \(text)"))
                    case let .data(data):
                        self.messages.append(ChatMessage(text: "Remote (data): \(data.base64EncodedString())"))
                    @unknown default:
                        self.messages.append(ChatMessage(text: "Received unsupported message type"))
                    }
                    self.receiveMessage()
                case let .failure(error):
                    self.errorText = error.localizedDescription
                    self.connectionLabel = "Disconnected"
                    self.isConnected = false
                    self.socketTask = nil
                }
            }
        }
    }
}
