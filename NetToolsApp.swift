import SwiftUI

@main
struct NetToolsApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    var body: some View {
        TabView {
            Tab("4G", systemImage: "antenna.radiowaves.left.and.right") {
                CellIdentityCalculator(
                    title: "4G",
                    identifierName: "CellID",
                    resultName: "eNB",
                    divisor: 256,
                    bitLengthOptions: [:],
                    symbol: "antenna.radiowaves.left.and.right"
                )
            }

            Tab("5G SA", systemImage: "antenna.radiowaves.left.and.right") {
                CellIdentityCalculator(
                    title: "5G SA",
                    identifierName: "CellID",
                    resultName: "gNB",
                    divisor: 16_384,
                    bitLengthOptions: [22: 16_384, 21: 32_768, 20: 65_536],
                    symbol: "antenna.radiowaves.left.and.right"
                )
            }
        }
        .tabViewStyle(.tabBarOnly)
        .tint(.blue)
    }
}

private struct CellIdentityCalculator: View {
    let title: String
    let identifierName: String
    let resultName: String
    let divisor: Int
    let bitLengthOptions: [Int: Int]
    let symbol: String

    @State private var cellID = ""
    @State private var selectedBitLength = 22
    @FocusState private var isCellIDFocused: Bool

    private var activeDivisor: Int {
        bitLengthOptions[selectedBitLength] ?? divisor
    }

    private var calculatedNodeID: Int? {
        guard let value = UInt64(cellID), !cellID.isEmpty else { return nil }
        return Int(value / UInt64(activeDivisor))
    }

    private var calculatedSectorID: Int? {
        guard let value = UInt64(cellID), !cellID.isEmpty else { return nil }
        return Int(value % UInt64(activeDivisor))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 28) {
                Image(systemName: symbol)
                    .font(.system(size: 52, weight: .light))
                    .foregroundStyle(.blue)
                    .padding(.top, 32)

                VStack(alignment: .leading, spacing: 10) {
                    Text(identifierName)
                        .font(.headline)

                    TextField("Paste or enter CellID", text: $cellID)
                        .keyboardType(.numberPad)
                        .textFieldStyle(.roundedBorder)
                        .accessibilityLabel("CellID")
                        .focused($isCellIDFocused)
                        .overlay(alignment: .trailing) {
                            if !cellID.isEmpty {
                                Button {
                                    cellID = ""
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundStyle(.secondary)
                                }
                                .padding(.trailing, 8)
                                .accessibilityLabel("Clear CellID")
                            }
                        }
                }

                if !bitLengthOptions.isEmpty {
                    Picker("Bit length", selection: $selectedBitLength) {
                        ForEach(bitLengthOptions.keys.sorted(by: >), id: \.self) { bitLength in
                            Text("\(bitLength)-bit").tag(bitLength)
                        }
                    }
                    .pickerStyle(.segmented)
                    .accessibilityLabel("5G SA bit length")
                }

                VStack {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(resultName)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Text(calculatedNodeID.map(String.init) ?? "—")
                                .font(.system(size: 32, weight: .semibold, design: .rounded))
                                .contentTransition(.numericText())
                                .accessibilityLabel(calculatedNodeID.map { "\(resultName) \($0)" } ?? "Enter a CellID")
                        }
                        Spacer(minLength: 16)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Sector ID")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Text(calculatedSectorID.map(String.init) ?? "—")
                                .font(.system(size: 32, weight: .semibold, design: .rounded))
                                .contentTransition(.numericText())
                                .accessibilityLabel(calculatedSectorID.map { "Sector ID \($0)" } ?? "Enter a CellID")
                        }
                    }
                    .padding(.horizontal, 24)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 24)
                .background(.blue.opacity(0.08), in: RoundedRectangle(cornerRadius: 18))

                VStack(spacing: 2) {
                    Text("\(resultName) = CellID ÷ \(activeDivisor.formatted())")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    Text("Sector ID = CellID mod \(activeDivisor.formatted())")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                if !bitLengthOptions.isEmpty {
                    Text("\(selectedBitLength)-bit CellID")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Spacer()
            }
            .padding(.horizontal, 24)
            .navigationTitle(title)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        if let string = UIPasteboard.general.string {
                            // Filter out non-numeric characters if needed
                            let digits = string.filter { $0.isNumber }
                            if !digits.isEmpty {
                                cellID = digits
                            }
                        }
                    } label: {
                        Image(systemName: "doc.on.clipboard")
                    }
                    .accessibilityLabel("Paste CellID")
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isCellIDFocused.toggle()
                    } label: {
                        Image(systemName: isCellIDFocused ? "keyboard.chevron.compact.down" : "keyboard")
                    }
                    .accessibilityLabel(isCellIDFocused ? "Hide Keyboard" : "Show Keyboard")
                }
                }
            }
                }
            }
        

    
