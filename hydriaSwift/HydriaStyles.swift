import SwiftUI

// MARK: - Color Extensions
extension Color {
    static let textBlue = Color(red: 56/255, green: 64/255, blue: 78/255)
    static let textGray = Color(red: 119/255, green: 129/255, blue: 145/255)
    static let backgroundGray = Color(red: 250/255, green: 250/255, blue: 250/255)
    static let progressBlue = Color(red: 65/255, green: 170/255, blue: 255/255)
    static let progressBackground = Color(red: 240/255, green: 224/255, blue: 215/255)
    static let cardBorderBlue = Color(red: 129/255, green: 196/255, blue: 249/255).opacity(0.7)
    static let statsBorder = Color(red: 200/255, green: 226/255, blue: 245/255).opacity(0.7)
    static let statsGray = Color(red: 140/255, green: 140/255, blue: 141/255)
    static let editButtonBg = Color(red: 253/255, green: 253/255, blue: 253/255)
    
    // MARK: - Hex Color Initializer
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Font Extensions
extension Font {

    // Base Quicksand variable font
    private static func quicksand(
        size: CGFloat,
        weight: Font.Weight = .regular
    ) -> Font {
        Font
            .custom("Quicksand-SemiBold", size: size)
            .weight(weight)
    }

    // MARK: - Semantic Typography

    static let hydriaMainTitle = quicksand(size: 24, weight: .bold)
    static let hydriaCardTitle = quicksand(size: 22, weight: .bold)
    static let hydriaStats = quicksand(size: 20, weight: .semibold)

    static let hydriaSubtitle = quicksand(size: 16, weight: .medium)
    static let hydriaLabel = quicksand(size: 18, weight: .medium)
    static let hydriaStatsLabel = quicksand(size: 12, weight: .regular)

    // MARK: - Flexible Helpers (optional)

    static func hydriaTitle(_ size: CGFloat) -> Font {
        quicksand(size: size, weight: .bold)
    }

    static func hydriaBody(_ size: CGFloat) -> Font {
        quicksand(size: size, weight: .regular)
    }
}

// MARK: - View Modifiers
struct CardStyle: ViewModifier {
    let borderColor: Color
    let backgroundColor: Color

    func body(content: Content) -> some View {
        content
            .background(backgroundColor)
            .overlay(
                RoundedRectangle(cornerRadius: Layout.CornerRadius.card)
                    .stroke(borderColor, lineWidth: 1.5)
            )
            .clipShape(RoundedRectangle(cornerRadius: Layout.CornerRadius.card))
    }
}

extension View {
    func cardStyle(
        borderColor: Color,
        backgroundColor: Color = .white
    ) -> some View {
        modifier(
            CardStyle(
                borderColor: borderColor,
                backgroundColor: backgroundColor
            )
        )
    }
}

// MARK: - Button Styles
struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.hydriaLabel)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: Layout.Height.button)
            .background(
                RoundedRectangle(cornerRadius: Layout.CornerRadius.button)
                    .fill(Color(red: 0/255, green: 122/255, blue: 255/255))
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

struct IconButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.9 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - Layout Constants
enum Layout {

    enum Padding {
        static let standard: CGFloat = 16
        static let cardHorizontal: CGFloat = 67
        static let cardVertical: CGFloat = 24
        static let statsCard: CGFloat = 26
    }

    enum CornerRadius {
        static let card: CGFloat = 36
        static let button: CGFloat = 22
        static let progressBar: CGFloat = 33.575
        static let editButton: CGFloat = 17
    }

    enum Height {
        static let header: CGFloat = 44
        static let mainCard: CGFloat = 514
        static let statsCard: CGFloat = 149
        static let button: CGFloat = 56
        static let progressBar: CGFloat = 10.382
    }

    enum Spacing {
        static let small: CGFloat = 6
        static let medium: CGFloat = 20
        static let large: CGFloat = 28
        static let statsGap: CGFloat = 67
    }
}

// MARK: - Gradient Backgrounds
extension LinearGradient {
    static let mainCardGradient = LinearGradient(
        gradient: Gradient(colors: [
            Color(red: 216/255, green: 229/255, blue: 241/255).opacity(0.6),
            Color(red: 255/255, green: 218/255, blue: 195/255).opacity(0.6)
        ]),
        startPoint: .top,
        endPoint: .bottom
    )
}

// MARK: - Animation Presets
extension Animation {
    static let hydriaSpring = Animation.spring(
        response: 0.4,
        dampingFraction: 0.7,
        blendDuration: 0
    )

    static let hydriaEaseInOut = Animation.easeInOut(duration: 0.3)
}

// MARK: - Responsive Design System
// MARK: - Screen Size Detection
enum DeviceSize {
    case compact   // iPhone SE, 12 mini (< 380pt)
    case standard  // iPhone 12-15 (380-420pt)
    case large     // iPhone 16 Pro Max (> 420pt)
    
    static func current(width: CGFloat) -> DeviceSize {
        switch width {
        case ..<380: return .compact
        case 380..<420: return .standard
        default: return .large
        }
    }
}

// MARK: - Adaptive Layout
struct AdaptiveLayout {
    let screenWidth: CGFloat
    let screenHeight: CGFloat
    
    var deviceSize: DeviceSize {
        DeviceSize.current(width: screenWidth)
    }
    
    // MARK: - Card Padding
    
    // Card horizontal padding (scales with screen)
    var cardHorizontalPadding: CGFloat {
        switch deviceSize {
        case .compact:  return 24  // More content space on small screens
        case .standard: return 40  // Balanced
        case .large:    return 67  // Design spec padding
        }
    }
    
    var statsCardPadding: CGFloat {
        switch deviceSize {
        case .compact:  return 20
        case .standard: return 24
        case .large:    return 26
        }
    }
    
    // MARK: - Card Heights
    
    // Main card height (proportional to screen height)
    var mainCardHeight: CGFloat {
        let percentage: CGFloat = 0.52  // Card takes ~52% of screen
        let calculatedHeight = screenHeight * percentage
        // Ensure it stays within reasonable bounds
        return min(max(calculatedHeight, 380), 520)
    }
    
    // Stats card height
    var statsCardHeight: CGFloat {
        let percentage: CGFloat = 0.175  // ~17.5% of screen
        return min(max(screenHeight * percentage, 130), 149)
    }
    
    // MARK: - Image Sizes
    
    // Image size (scales with available space)
    var hydriaImageWidth: CGFloat {
        let contentWidth = screenWidth - (cardHorizontalPadding * 2)
        let imageWidthRatio: CGFloat = 0.45  // Image takes 45% of card width
        let calculatedWidth = contentWidth * imageWidthRatio
        return min(max(calculatedWidth, 140), 179)
    }
    
    var hydriaImageHeight: CGFloat {
        hydriaImageWidth * (247.0 / 179.0)  // Maintain design aspect ratio
    }
    
    // MARK: - Font Sizes (Optional: scale for accessibility)
    
    var titleSize: CGFloat {
        deviceSize == .compact ? 22 : 24
    }
    
    var subtitleSize: CGFloat {
        deviceSize == .compact ? 14 : 16
    }
    
    var cardTitleSize: CGFloat {
        deviceSize == .compact ? 20 : 22
    }
    
    var statsSize: CGFloat {
        deviceSize == .compact ? 18 : 20
    }
    
    var dayLabelSize: CGFloat {
        switch deviceSize {
        case .compact:  return 14
        case .standard: return 15
        case .large:    return 16
        }
    }
    
    // MARK: - Spacing
    
    var statsGap: CGFloat {
        switch deviceSize {
        case .compact:  return 40
        case .standard: return 55
        case .large:    return 67
        }
    }
    
    var cardSpacing: CGFloat {
        deviceSize == .compact ? 8 : 10
    }
    
    // MARK: - Adaptive Fonts
    
    var adaptiveMainTitle: Font {
        Font.custom("Quicksand-SemiBold", size: titleSize).weight(.bold)
    }
    
    var adaptiveSubtitle: Font {
        Font.custom("Quicksand-SemiBold", size: subtitleSize).weight(.medium)
    }
    
    var adaptiveCardTitle: Font {
        Font.custom("Quicksand-SemiBold", size: cardTitleSize).weight(.bold)
    }
    
    var adaptiveStats: Font {
        Font.custom("Quicksand-SemiBold", size: statsSize).weight(.semibold)
    }
}

// MARK: - Adaptive View Modifier
struct AdaptiveLayoutModifier: ViewModifier {
    @State private var layout: AdaptiveLayout = AdaptiveLayout(screenWidth: 390, screenHeight: 844)
    
    func body(content: Content) -> some View {
        GeometryReader { geometry in
            content
                .onAppear {
                    layout = AdaptiveLayout(
                        screenWidth: geometry.size.width,
                        screenHeight: geometry.size.height
                    )
                }
                .onChange(of: geometry.size) { oldSize, newSize in
                    layout = AdaptiveLayout(
                        screenWidth: newSize.width,
                        screenHeight: newSize.height
                    )
                }
                .environment(\.adaptiveLayout, layout)
        }
    }
}

// MARK: - Environment Key for Adaptive Layout
private struct AdaptiveLayoutKey: EnvironmentKey {
    static let defaultValue = AdaptiveLayout(screenWidth: 390, screenHeight: 844)
}

extension EnvironmentValues {
    var adaptiveLayout: AdaptiveLayout {
        get { self[AdaptiveLayoutKey.self] }
        set { self[AdaptiveLayoutKey.self] = newValue }
    }
}

extension View {
    func adaptiveLayout() -> some View {
        modifier(AdaptiveLayoutModifier())
    }
}
