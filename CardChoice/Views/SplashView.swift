import SwiftUI

struct SplashView: View {
    @State private var glowOpacity: Double = 0.5
    @State private var sparklesRotation: Double = 0
    @State private var cardScale: CGFloat = 1.0
    @State private var blixOffset: CGFloat = -150
    
    var body: some View {
        ZStack {
            LinearGradient(gradient: Gradient(colors: [Color.black, Color.darkRed, Color.black]), startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            
            // Sparks background
            ForEach(0..<20) { _ in
                Circle()
                    .fill(Color.orangeAccent)
                    .frame(width: CGFloat.random(in: 2...5), height: CGFloat.random(in: 2...5))
                    .position(x: CGFloat.random(in: 0...UIScreen.main.bounds.width), y: CGFloat.random(in: 0...UIScreen.main.bounds.height))
                    .opacity(Double.random(in: 0.3...0.8))
                    .animation(.easeInOut(duration: Double.random(in: 1...3)).repeatForever(autoreverses: true), value: UUID())
            }
            
            VStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(LinearGradient(gradient: Gradient(colors: [Color.gray, Color.white, Color.gray]), startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 120, height: 180)
                        .scaleEffect(cardScale)
                        .rotationEffect(.degrees(sparklesRotation))
                        .shadow(color: Color.orangeAccent.opacity(glowOpacity), radius: 20, x: 0, y: 0)
                    
                    // Blix (glare) animation
                    LinearGradient(gradient: Gradient(colors: [Color.clear, Color.white.opacity(0.5), Color.clear]), startPoint: .leading, endPoint: .trailing)
                        .frame(width: 300, height: 180)
                        .offset(x: blixOffset)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .frame(width: 120, height: 180)
                }
                .onAppear {
                    withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                        glowOpacity = 1.0
                    }
                    withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
                        sparklesRotation = 360
                    }
                    withAnimation(.easeInOut(duration: 1).repeatForever(autoreverses: true)) {
                        cardScale = 1.05
                    }
                    withAnimation(.linear(duration: 1.5).delay(0.5)) {
                        blixOffset = 150
                    }
                }
                
                Text("Card Choice")
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .shadow(color: .orangeAccent, radius: 5, x: 0, y: 0)
                    .padding(.top, 20)
            }
        }
    }
}

#Preview {
    SplashView()
}
