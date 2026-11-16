import SwiftUI
import iOS_Common_Libraries

extension ServiceAppearance {

    static let cloud = ServiceAppearance(symbol: "cloud.fill", color: .nordicLake)
    static let crashes = ServiceAppearance(symbol: "exclamationmark.octagon.fill", color: .nordicRed)
    static let reboots = ServiceAppearance(symbol: "arrow.clockwise.circle.fill", color: .orange)
    static let firmware = ServiceAppearance(symbol: "cpu.fill", color: .indigo)
}

struct AvatarView: View {

    let name: String
    var size: CGFloat = 44

    private var initials: String {
        let words = name.split(separator: " ").prefix(2)
        let letters = words.compactMap(\.first).map(String.init).joined()
        return letters.isEmpty ? "?" : letters.uppercased()
    }

    private var colors: [Color] {
        let palette: [[Color]] = [
            [.nordicBlue, .nordicBlueslate],
            [.nordicLake, .indigo],
            [.nordicPink, .purple],
            [.nordicFall, .nordicRed],
            [.nordicPower, .teal]
        ]
        let index = abs(name.unicodeScalars.reduce(0) { $0 &+ Int($1.value) }) % palette.count
        return palette[index]
    }

    var body: some View {
        Text(initials)
            .font(.system(size: size * 0.38, weight: .bold, design: .rounded))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing), in: Circle())
            .overlay(Circle().strokeBorder(.white.opacity(0.3), lineWidth: 0.75))
            .shadow(color: colors[0].opacity(0.35), radius: 6, y: 3)
            .accessibilityHidden(true)
    }
}

struct VersionChip: View {

    let text: String
    var tint: Color = .secondary
    var prominent = false

    var body: some View {
        Text(text)
            .font(.caption.monospaced().weight(.semibold))
            .lineLimit(1)
            .foregroundStyle(prominent ? .white : tint)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background {
                Capsule(style: .continuous)
                    .fill(prominent ? AnyShapeStyle(tint.gradient) : AnyShapeStyle(tint.opacity(0.14)))
            }
    }
}

struct ProgressRing: View {

    let progress: Double?
    var tint: Color = .accentColor
    var lineWidth: CGFloat = 5
    var isSpinning = true

    @State private var rotation: Double = 0

    var body: some View {
        ZStack {
            Circle()
                .stroke(tint.opacity(0.15), lineWidth: lineWidth)

            if let progress {
                Circle()
                    .trim(from: 0, to: max(0.02, min(progress, 1)))
                    .stroke(tint.gradient, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.smooth, value: progress)
            } else if isSpinning {
                Circle()
                    .trim(from: 0, to: 0.28)
                    .stroke(tint.gradient, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                    .rotationEffect(.degrees(rotation))
                    .onAppear {
                        withAnimation(.linear(duration: 1).repeatForever(autoreverses: false)) {
                            rotation = 360
                        }
                    }
            }
        }
    }
}

struct CloudSignInCard: View {

    let isSigningIn: Bool
    let action: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 14) {
                GlyphTile(appearance: .cloud, size: 44)

                VStack(alignment: .leading, spacing: 3) {
                    Text("nRF Cloud")
                        .font(.body.weight(.semibold))
                    Text("Pick an nRF Cloud project and see crashes and reboots of your devices.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            Button(action: action) {
                HStack(spacing: 8) {
                    if isSigningIn {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Image(systemName: "person.crop.circle.fill")
                    }
                    Text(isSigningIn ? "Signing in…" : "Sign in to myNordic")
                }
                .font(.body.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 4)
            }
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.capsule)
            .controlSize(.large)
            .allowsHitTesting(!isSigningIn)
            .opacity(isSigningIn ? 0.85 : 1)
        }
        .padding(.vertical, 6)
        .animation(.snappy, value: isSigningIn)
    }
}

struct CloudAccountRow: View {

    let userName: String
    let onSignOut: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            AvatarView(name: userName)

            VStack(alignment: .leading, spacing: 2) {
                Text(userName)
                    .font(.body.weight(.semibold))
                    .lineLimit(1)

                Label("Signed in to myNordic", systemImage: "checkmark.seal.fill")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .labelStyle(TintedIconLabelStyle(tint: .green))
            }

            Spacer()

            Menu {
                Button("Sign Out", systemImage: "rectangle.portrait.and.arrow.right", role: .destructive, action: onSignOut)
            } label: {
                Image(systemName: "ellipsis")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .frame(width: 32, height: 32)
                    .background(Color(uiColor: .tertiarySystemFill), in: Circle())
            }
            .accessibilityLabel("Account options")
        }
        .padding(.vertical, 4)
    }
}

struct TintedIconLabelStyle: LabelStyle {

    let tint: Color

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 4) {
            configuration.icon
                .foregroundStyle(tint)
            configuration.title
        }
    }
}

struct CloudProjectRow: View {

    let project: String?
    var organization: String?
    let isLoading: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                GlyphTile(appearance: .cloud, size: 44)

                VStack(alignment: .leading, spacing: 2) {
                    Text(project ?? "Select project")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(project == nil ? Color.accentColor : .primary)
                    Text(project == nil ? "Choose where crashes are loaded from" : (organization ?? "nRF Cloud project"))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                if isLoading {
                    ProgressView()
                } else {
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.tertiary)
                }
            }
            .padding(.vertical, 4)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct CrashHealthRow: View {

    let count: Int
    let latest: Date?
    var noun: (singular: String, plural: String) = ("crash", "crashes")
    var appearance: ServiceAppearance = .crashes
    let isLoading: Bool
    let onRefresh: (() -> Void)?

    private var isHealthy: Bool { count == 0 }

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill((isHealthy ? Color.green : appearance.color).opacity(0.14))
                Image(systemName: isHealthy ? "checkmark.shield.fill" : appearance.symbol)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle((isHealthy ? Color.green : appearance.color).gradient)
                    .symbolEffect(.bounce, value: count)
            }
            .frame(width: 48, height: 48)

            VStack(alignment: .leading, spacing: 2) {
                if isHealthy {
                    Text("No \(noun.plural) reported")
                        .font(.body.weight(.semibold))
                    Text("This device is running smoothly")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } else {
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text("\(count)")
                            .font(.system(.title2, design: .rounded).weight(.bold))
                            .monospacedDigit()
                            .contentTransition(.numericText(value: Double(count)))
                            .foregroundStyle(appearance.color)
                        Text("\(count == 1 ? noun.singular : noun.plural) reported")
                            .font(.body.weight(.semibold))
                    }
                    if let latest {
                        Text("Latest \(latest.formatted(.relative(presentation: .named)))")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Spacer()

            if let onRefresh {
                CloudRefreshButton(isLoading: isLoading, action: onRefresh)
            }
        }
        .padding(.vertical, 4)
    }
}

struct CloudRefreshButton: View {

    let isLoading: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "arrow.clockwise")
                .font(.subheadline.weight(.semibold))
                .rotationEffect(.degrees(isLoading ? 360 : 0))
                .animation(isLoading ? .linear(duration: 1).repeatForever(autoreverses: false) : .default, value: isLoading)
                .frame(width: 32, height: 32)
                .background(Color.accentColor.opacity(0.12), in: Circle())
        }
        .buttonStyle(.borderless)
        .disabled(isLoading)
        .accessibilityLabel("Refresh crashes")
    }
}

struct CloudLoadingRow: View {

    let text: String

    var body: some View {
        HStack(spacing: 14) {
            ProgressRing(progress: nil, tint: .nordicLake, lineWidth: 4)
                .frame(width: 28, height: 28)
                .frame(width: 48, height: 48)
            Text(text)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}

struct CloudUnregisteredRow: View {

    let isLoading: Bool
    let onRefresh: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color.nordicMiddleGrey.opacity(0.14))
                Image(systemName: "icloud.slash.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Color.nordicMiddleGrey)
            }
            .frame(width: 48, height: 48)

            VStack(alignment: .leading, spacing: 2) {
                Text("Not in nRF Cloud yet")
                    .font(.body.weight(.semibold))
                Text("This device is not registered in the nRF Cloud project")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            CloudRefreshButton(isLoading: isLoading, action: onRefresh)
        }
        .padding(.vertical, 4)
    }
}

struct CloudPrimaryButton: View {

    let title: String
    let systemImage: String
    var tint: Color = .accentColor
    var isWorking = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if isWorking {
                    ProgressView()
                        .tint(.white)
                } else {
                    Image(systemName: systemImage)
                }
                Text(title)
            }
            .font(.body.weight(.semibold))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 2)
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.capsule)
        .controlSize(.large)
        .tint(tint)
        .listRowSeparator(.hidden)
    }
}

struct CloudSecondaryButton: View {

    let title: String
    let systemImage: String
    var tint: Color = .accentColor
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.bordered)
        .buttonBorderShape(.capsule)
        .tint(tint)
        .listRowSeparator(.hidden)
    }
}

struct CloudErrorRow: View {

    let message: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(Color.nordicRed)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(Color.nordicRed)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.nordicRed.opacity(0.1), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .listRowSeparator(.hidden)
    }
}

struct CloudHeroHeader: View {

    let title: String
    let message: String
    let symbol: String
    let colors: [Color]
    var chips: [String] = []

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: symbol)
                .font(.system(size: 26, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 54, height: 54)
                .background(.white.opacity(0.18), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(.white.opacity(0.35), lineWidth: 0.75))
                .padding(.bottom, 6)

            Text(title)
                .font(.system(.title2, design: .rounded).weight(.bold))
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)

            Text(message)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.85))
                .fixedSize(horizontal: false, vertical: true)

            if !chips.isEmpty {
                FlowLayout(spacing: 6, lineSpacing: 6) {
                    ForEach(chips, id: \.self) { chip in
                        GlassCapsule {
                            Text(chip)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.white)
                        }
                        .environment(\.colorScheme, .dark)
                    }
                }
                .padding(.top, 6)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            ZStack {
                LivingGradient(colors: colors, speed: 0.2)
                LinearGradient(colors: [.clear, .black.opacity(0.22)], startPoint: .top, endPoint: .bottom)
                Image(systemName: symbol)
                    .font(.system(size: 170, weight: .bold))
                    .foregroundStyle(.white.opacity(0.08))
                    .rotationEffect(.degrees(-12))
                    .offset(x: 120, y: 30)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .shadow(color: (colors.first ?? .clear).opacity(0.3), radius: 16, y: 8)
        .listRowBackground(Color.clear)
        .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 4, trailing: 0))
    }
}

struct ProjectRowView: View {

    let name: String
    let slug: String
    let isSelected: Bool

    private var tint: Color {
        let palette: [Color] = [.nordicLake, .indigo, .nordicPink, .nordicFall, .teal, .purple, .nordicPower]
        return palette[abs(slug.unicodeScalars.reduce(0) { $0 &+ Int($1.value) }) % palette.count]
    }

    var body: some View {
        HStack(spacing: 14) {
            GlyphTile(appearance: ServiceAppearance(symbol: "folder.fill", color: tint), size: 40)

            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.body.weight(.medium))
                    .foregroundStyle(.primary)
                Text(slug)
                    .font(.caption.monospaced())
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                .font(.title3)
                .foregroundStyle(isSelected ? AnyShapeStyle(Color.accentColor) : AnyShapeStyle(.tertiary))
                .contentTransition(.symbolEffect(.replace))
        }
        .padding(.vertical, 2)
        .contentShape(Rectangle())
        .animation(.snappy, value: isSelected)
    }
}
