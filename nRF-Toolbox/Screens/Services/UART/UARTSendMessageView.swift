import SwiftUI
import iOS_Common_Libraries

struct UARTSendMessageView: View {
    
    @Environment(UARTViewModel.self) private var viewModel: UARTViewModel
    @FocusState private var isFocused: Bool
    
    var body: some View {
        @Bindable var bindableVM = viewModel
        HStack(spacing: 8) {
            TextField("UART Message", text: $bindableVM.newMessage, prompt: Text("Write new message here"))
                .focused($isFocused)
                .submitLabel(.send)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Capsule(style: .continuous).fill(Color(uiColor: .tertiarySystemFill)))
            
            Button {
                viewModel.sendMessage()
            } label: {
                Image(systemName: "arrow.up")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 34, height: 34)
                    .background(Circle().fill(Color.accentColor))
            }
            .buttonStyle(.plain)
            .opacity(viewModel.newMessage.isEmpty ? 0.4 : 1)
            .scaleEffect(viewModel.newMessage.isEmpty ? 0.9 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: viewModel.newMessage.isEmpty)
            .sensoryFeedback(.impact(weight: .light), trigger: viewModel.messages.count)
            .accessibilityLabel("Send")
        }
        .onAppear {
            self.isFocused = true
        }
    }
}
