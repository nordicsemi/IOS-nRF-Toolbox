//
//  BlinkyView.swift
//  nRF Toolbox
//
//  Created by Dinesh Harjani on 5/6/25.
//  Copyright © 2025 Nordic Semiconductor. All rights reserved.
//


import SwiftUI

// MARK: - BlinkyView

struct BlinkyView: View {
    
    @Environment(BlinkyViewModel.self) private var viewModel: BlinkyViewModel
    
    var body: some View {
        HStack(spacing: 12) {
            LEDTile(isOn: viewModel.isLedOn) {
                viewModel.isLedOn.toggle()
            }
            
            ButtonTile(isPressed: viewModel.isButtonPressed)
        }
        .padding(.vertical, 6)
        .listRowBackground(Color.clear)
        .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0))
    }
}

private struct LEDTile: View {
    
    let isOn: Bool
    let toggle: () -> Void
    
    var body: some View {
        Button(action: toggle) {
            VStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(RadialGradient(colors: [Color.nordicSun.opacity(isOn ? 0.75 : 0), .clear], center: .center, startRadius: 4, endRadius: 60))
                        .frame(width: 120, height: 120)
                        .blur(radius: 6)
                    
                    Image(systemName: isOn ? "lightbulb.max.fill" : "lightbulb")
                        .font(.system(size: 46, weight: .regular))
                        .foregroundStyle(isOn ? AnyShapeStyle(LinearGradient(colors: [.yellow, .nordicFall], startPoint: .top, endPoint: .bottom)) : AnyShapeStyle(Color.inkFaint))
                        .shadow(color: isOn ? .yellow.opacity(0.8) : .clear, radius: 14)
                        .contentTransition(.symbolEffect(.replace))
                }
                .frame(height: 84)
                
                VStack(spacing: 2) {
                    Text("LED")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                    Text(isOn ? "ON" : "OFF")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(isOn ? Color.nordicSand : Color.inkMuted)
                        .contentTransition(.interpolate)
                    SilkscreenLabel(text: "0x1525 · write")
                        .padding(.top, 2)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(Color.glassFill)
                    .overlay {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .strokeBorder(Color.glassStroke, lineWidth: 0.75)
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .fill(LinearGradient(colors: [Color.nordicSun.opacity(isOn ? 0.22 : 0), .clear], startPoint: .top, endPoint: .bottom))
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .strokeBorder(Color.nordicSun.opacity(isOn ? 0.6 : 0), lineWidth: 1)
                    }
            }
        }
        .buttonStyle(PressableCardStyle())
        .animation(.spring(response: 0.35, dampingFraction: 0.7), value: isOn)
        .sensoryFeedback(.impact(weight: .medium), trigger: isOn)
        .accessibilityLabel("LED")
        .accessibilityValue(isOn ? "On" : "Off")
        .accessibilityAddTraits(.isToggle)
        .accessibilityIdentifier("blinky_led")
        .accessibilityHint("Double tap to toggle the LED")
    }
}

private struct ButtonTile: View {
    
    let isPressed: Bool
    
    var body: some View {
        VStack(spacing: 14) {
            ZStack {
                Ellipse()
                    .fill(Color.black.opacity(0.35))
                    .frame(width: 74, height: 22)
                    .offset(y: 26)
                    .blur(radius: 4)
                
                Capsule(style: .continuous)
                    .fill(Color.white.opacity(0.12))
                    .overlay(Capsule(style: .continuous).strokeBorder(Color.glassStroke, lineWidth: 0.75))
                    .frame(width: 80, height: 24)
                    .offset(y: 18)
                
                Circle()
                    .fill(
                        LinearGradient(colors: isPressed ? [Color.nordicGlow, Color.nordicBlue.mix(with: .black, by: 0.15)] : [Color.white.opacity(0.28), Color.white.opacity(0.10)],
                                       startPoint: .top, endPoint: .bottom)
                    )
                    .frame(width: 64, height: 64)
                    .overlay(Circle().strokeBorder(.white.opacity(0.35), lineWidth: 1))
                    .shadow(color: isPressed ? Color.nordicGlow.opacity(0.7) : .black.opacity(0.18), radius: isPressed ? 14 : 4, y: isPressed ? 0 : 6)
                    .offset(y: isPressed ? 10 : 0)
            }
            .frame(height: 84)
            
            VStack(spacing: 2) {
                Text("Button")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                Text(isPressed ? "Pressed" : "Released")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(isPressed ? Color.nordicGlow : Color.inkMuted)
                    .contentTransition(.interpolate)
                SilkscreenLabel(text: "0x1524 · notify")
                    .padding(.top, 2)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.glassFill)
                .overlay {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(LinearGradient(colors: [Color.nordicGlow.opacity(isPressed ? 0.18 : 0), .clear], startPoint: .top, endPoint: .bottom))
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .strokeBorder(isPressed ? Color.nordicGlow.opacity(0.5) : Color.glassStroke, lineWidth: isPressed ? 1 : 0.75)
                }
        )
        .animation(.spring(response: 0.2, dampingFraction: 0.6), value: isPressed)
        .sensoryFeedback(.impact(weight: .light), trigger: isPressed)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Button")
        .accessibilityValue(isPressed ? "Pressed" : "Released")
    }
}
