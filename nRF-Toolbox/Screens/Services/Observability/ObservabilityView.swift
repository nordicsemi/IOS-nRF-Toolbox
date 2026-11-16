import SwiftUI


struct ObservabilityView: View {

    @Environment(ObservabilityViewModel.self) private var viewModel: ObservabilityViewModel

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(viewModel.status.imageColor.opacity(0.16))
                Circle()
                    .strokeBorder(viewModel.status.imageColor.opacity(0.4), lineWidth: 0.75)
                Image(systemName: viewModel.status.systemImage)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(viewModel.status.imageColor.mix(with: .white, by: 0.3))
                    .contentTransition(.symbolEffect(.replace))
            }
            .frame(width: 52, height: 52)
            .shadow(color: viewModel.status.imageColor.opacity(0.4), radius: 10)
            
            VStack(alignment: .leading, spacing: 3) {
                Text(viewModel.status.title)
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.white)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                SilkscreenLabel(text: "Memfault MDS · chunk relay")
            }
            
            Spacer(minLength: 0)
        }
        .padding(.vertical, 6)
        
        HStack(spacing: 10) {
            StatTile(title: "Pending", value: viewModel.chunksInfo.pendingBytesString(), systemImage: "clock.arrow.circlepath", tint: .nordicSun, compact: true)
            StatTile(title: "Uploaded", value: viewModel.chunksInfo.uploadedBytesString(), systemImage: "checkmark.icloud.fill", tint: .nordicPower, compact: true)
        }
        .listRowSeparator(.hidden)
    }
}
