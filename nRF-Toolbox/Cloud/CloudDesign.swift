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
    var tint: Color = .nordicGlow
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
                .stroke(Color.white.opacity(0.08), lineWidth: lineWidth)

            if let progress {
                Circle()
                    .trim(from: 0, to: max(0.02, min(progress, 1)))
                    .stroke(tint.gradient, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .shadow(color: tint.opacity(0.7), radius: 5)
                    .animation(.smooth, value: progress)
            } else if isSpinning {
                Circle()
                    .trim(from: 0, to: 0.28)
                    .stroke(tint.gradient, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                    .shadow(color: tint.opacity(0.7), radius: 5)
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
                        .foregroundStyle(Color.inkMuted)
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
            }
            .buttonStyle(PrimaryCapsuleButtonStyle())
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
                    .foregroundStyle(Color.inkMuted)
                    .labelStyle(TintedIconLabelStyle(tint: .green))
            }

            Spacer()

            Menu {
                Button("Sign Out", systemImage: "rectangle.portrait.and.arrow.right", role: .destructive, action: onSignOut)
            } label: {
                Image(systemName: "ellipsis")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Color.inkMuted)
                    .frame(width: 32, height: 32)
                    .background(Color.white.opacity(0.06), in: Circle())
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
                        .foregroundStyle(project == nil ? Color.nordicGlow : .white)
                    Text(project == nil ? "Choose where crashes are loaded from" : (organization ?? "nRF Cloud project"))
                        .font(.caption)
                        .foregroundStyle(Color.inkMuted)
                }

                Spacer()

                if isLoading {
                    ProgressView()
                } else {
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Color.inkFaint)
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
                        .foregroundStyle(Color.inkMuted)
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
                            .foregroundStyle(Color.inkMuted)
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
                .foregroundStyle(Color.inkMuted)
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
                    .foregroundStyle(Color.inkMuted)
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
        }
        .buttonStyle(PrimaryCapsuleButtonStyle(tint: tint == .accentColor ? .nordicBlue : tint))
        .listRowSeparator(.hidden)
    }
}

struct CloudSecondaryButton: View {

    let title: String
    let systemImage: String
    var tint: Color = .accentColor
    var isWorking = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            if isWorking {
                HStack(spacing: 8) {
                    ProgressView()
                    Text(title)
                }
            } else {
                Label(title, systemImage: systemImage)
            }
        }
        .buttonStyle(GlassCapsuleButtonStyle(tint: tint == .accentColor ? .nordicGlow : tint))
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

    private var tint: Color { colors.first ?? .nordicBlue }

    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(RadialGradient(colors: [tint.opacity(0.5), .clear], center: .center, startRadius: 4, endRadius: 75))
                    .frame(width: 160, height: 160)
                    .blur(radius: 10)
                ChipGlyph(image: Image(systemName: symbol), tint: tint, size: 72, scale: 0.48)
                    .shadow(color: tint.opacity(0.55), radius: 16)
            }
            .frame(height: 112)

            Text(title)
                .font(.system(size: 26, weight: .bold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            Text(message)
                .font(.subheadline)
                .foregroundStyle(Color.inkMuted)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            if !chips.isEmpty {
                HStack(spacing: 6) {
                    ForEach(chips, id: \.self) { chip in
                        Text(chip)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background {
                                Capsule(style: .continuous)
                                    .fill(Color.glassFill)
                                    .overlay(Capsule(style: .continuous).strokeBorder(Color.glassStroke, lineWidth: 0.75))
                            }
                    }
                }
                .padding(.top, 4)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .listRowBackground(Color.clear)
        .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 4, trailing: 0))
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
                    .foregroundStyle(.white)
                Text(slug)
                    .font(.caption.monospaced())
                    .foregroundStyle(Color.inkMuted)
            }

            Spacer()

            Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                .font(.title3)
                .foregroundStyle(isSelected ? AnyShapeStyle(Color.nordicGlow) : AnyShapeStyle(Color.inkFaint))
                .contentTransition(.symbolEffect(.replace))
        }
        .padding(.vertical, 2)
        .contentShape(Rectangle())
        .animation(.snappy, value: isSelected)
    }
}
