import SwiftUI

struct OnboardingView: View {
    let onFinish: () -> Void
    @State private var currentPage = 0
    
    let pages: [(title: String, description: String, image: String, color: Color)] = [
        ("Create decks", "Build your own decks of options with custom themes and icons.", "plus.circle.fill", .orangeAccent),
        ("Add your options", "Fill decks with cards representing your choices, tags, and weights.", "rectangle.stack.fill", .goldAccent),
        ("Draw and decide", "Pull a card to make a decision with exciting animations.", "hand.draw.fill", .red)
    ]
    
    var body: some View {
        ZStack {
            LinearGradient(gradient: Gradient(colors: [Color.black, Color.darkRed]), startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            
            TabView(selection: $currentPage) {
                ForEach(0..<pages.count, id: \.self) { index in
                    OnboardingPage(title: pages[index].title, description: pages[index].description, image: pages[index].image, color: pages[index].color)
                        .tag(index)
                }
            }
            .tabViewStyle(PageTabViewStyle())
            .indexViewStyle(.page(backgroundDisplayMode: .always))
            
            VStack {
                Spacer()
                Button(currentPage == pages.count - 1 ? "Start" : "Next") {
                    if currentPage < pages.count - 1 {
                        withAnimation {
                            currentPage += 1
                        }
                    } else {
                        onFinish()
                    }
                }
                .font(.headline)
                .padding()
                .frame(maxWidth: .infinity)
                .background(LinearGradient(gradient: Gradient(colors: [.orangeAccent, .goldAccent]), startPoint: .leading, endPoint: .trailing))
                .foregroundColor(.black)
                .clipShape(RoundedRectangle(cornerRadius: 15))
                .shadow(color: .orangeAccent, radius: 10)
                .padding(.horizontal, 40)
                .padding(.bottom, 50)
            }
            
            HStack {
                Spacer()
                Button("Skip") {
                    onFinish()
                }
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.8))
                .padding()
            }
        }
    }
}

struct OnboardingPage: View {
    let title: String
    let description: String
    let image: String
    let color: Color
    @State private var iconScale: CGFloat = 1.0
    @State private var glowOpacity: Double = 0.5
    
    var body: some View {
        VStack(spacing: 30) {
            ZStack {
                Circle()
                    .fill(LinearGradient(gradient: Gradient(colors: [color.opacity(0.3), Color.clear]), startPoint: .center, endPoint: .bottomTrailing))
                    .frame(width: 200, height: 200)
                
                Image(systemName: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 100, height: 100)
                    .foregroundColor(color)
                    .scaleEffect(iconScale)
                    .shadow(color: color.opacity(glowOpacity), radius: 15, x: 0, y: 0)
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                    iconScale = 1.1
                    glowOpacity = 1.0
                }
            }
            
            Text(title)
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            
            Text(description)
                .font(.system(size: 18, design: .rounded))
                .foregroundColor(.white.opacity(0.9))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }
}
