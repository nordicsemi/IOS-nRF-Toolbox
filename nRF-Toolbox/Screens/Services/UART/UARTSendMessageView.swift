import SwiftUI
import iOS_Common_Libraries

struct UARTSendMessageView: View {
    
    @Environment(UARTViewModel.self) private var viewModel: UARTViewModel
    @FocusState private var isFocused: Bool
    
    var body: some View {
        @Bindable var bindableVM = viewModel
        HStack(spacing: 8) {
            HStack(spacing: 8) {
                SilkscreenLabel(text: "TX", tint: .nordicGlow)
                TextField("UART Message", text: $bindableVM.newMessage, prompt: Text("Write new message here").foregroundStyle(Color.inkFaint))
                    .font(.body.monospaced())
                    .foregroundStyle(.white)
                    .focused($isFocused)
                    .submitLabel(.send)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 11)
            .background {
                Capsule(style: .continuous)
                    .fill(Color.white.opacity(0.07))
                    .overlay(Capsule(style: .continuous).strokeBorder(isFocused ? Color.nordicGlow.opacity(0.5) : Color.glassStroke, lineWidth: 0.75))
            }
            .animation(.easeOut(duration: 0.2), value: isFocused)
            
            Button {
                viewModel.sendMessage()
            } label: {
                Image(systemName: "arrow.up")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 38, height: 38)
                    .background {
                        Circle()
                            .fill(LinearGradient(colors: [Color.nordicGlow, Color.nordicBlue], startPoint: .top, endPoint: .bottom))
                            .shadow(color: Color.nordicBlue.opacity(0.6), radius: 8)
                    }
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
