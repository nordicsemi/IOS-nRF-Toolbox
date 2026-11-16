import SwiftUI


struct ObservabilityView: View {

    @Environment(ObservabilityViewModel.self) private var viewModel: ObservabilityViewModel

    var body: some View {
        HStack(spacing: 8) {
            TileLabel(title: "Status", systemImage: viewModel.status.systemImage)
                .lineLimit(1)
                .layoutPriority(1)

            Text(viewModel.status.title)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .foregroundStyle(Color.secondary)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }

        LabeledContent {
            Text(viewModel.chunksInfo.pendingBytesString())
                .monospacedDigit()
        } label: {
            TileLabel(title: "Pending", systemImage: "clock.arrow.circlepath", tint: .nordicSun)
        }

        LabeledContent {
            Text(viewModel.chunksInfo.uploadedBytesString())
                .monospacedDigit()
        } label: {
            TileLabel(title: "Uploaded", systemImage: "checkmark.icloud", tint: .nordicPower)
        }
    }
}
