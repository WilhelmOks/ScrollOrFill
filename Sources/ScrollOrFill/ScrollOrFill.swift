import SwiftUI

public struct ScrollOrFill<Content: View>: View {
    let axes: Axis.Set
    let showsIndicators: Bool
    let alignment: Alignment
    let scrollDisabledIfFits: Bool
    
    @ViewBuilder let content: Content
    
    @State private var scrollViewSize: CGSize?
    @State private var contentSize: CGSize?
    
    public init(
        axes: Axis.Set = .vertical,
        showsIndicators: Bool = true,
        alignment: Alignment = .center,
        scrollDisabledIfFits: Bool = true,
        @ViewBuilder content: () -> Content
    ) {
        self.axes = axes
        self.showsIndicators = showsIndicators
        self.alignment = alignment
        self.scrollDisabledIfFits = scrollDisabledIfFits
        self.content = content()
    }
    
    private var scrollEnabled: Bool {
        if scrollDisabledIfFits {
            if let contentSize, let scrollViewSize {
                contentSize.width > scrollViewSize.width || contentSize.height > scrollViewSize.height
            } else {
                false
            }
        } else {
            true
        }
    }
    
    public var body: some View {
        let scrollView = ScrollView(axes, showsIndicators: showsIndicators) {
            content
                .measureSize { size in
                    contentSize = size
                }
                .frame(
                    minWidth: scrollViewSize?.width,
                    minHeight: scrollViewSize?.height,
                    alignment: alignment
                )
        }
        .measureSize { size in
            scrollViewSize = size
        }
        
        if #available(iOS 16, *) {
            scrollView.scrollDisabled(!scrollEnabled)
        } else {
            scrollView
        }
    }
}

private struct SizePK: PreferenceKey {
    typealias T = CGSize
    static let defaultValue: T = T()
    static func reduce(value: inout T, nextValue: () -> T) {}
}

private extension View {
    func measureSize<PK: PreferenceKey>(pkType: PK.Type, onChange: @escaping (CGSize) -> Void) -> some View where PK.Value == CGSize {
        self.background(
            GeometryReader { geo in
                Color.clear.preference(key: pkType, value: geo.size)
            }
        )
        .onPreferenceChange(pkType) { newValue in
            onChange(newValue)
        }
    }
    
    func measureSize(onChange: @escaping (CGSize) -> Void) -> some View {
        measureSize(pkType: SizePK.self, onChange: onChange)
    }
}

private struct ExampleView: View {
    @State var textIsLong = false
    
    let longText = """
        Lorem ipsum dolor sit amet, consectetur adipiscing elit. Duis sit amet ex non nibh euismod luctus. Fusce interdum a magna id dapibus. Nam mattis suscipit nibh vitae ultrices. Maecenas lacinia purus nec orci aliquet, nec porttitor est ullamcorper. Suspendisse ac ipsum porttitor, iaculis sapien id, euismod mi. In hac habitasse platea dictumst. Pellentesque lacinia at ipsum et pharetra. Vivamus odio erat, tristique vel tellus sit amet, tincidunt maximus quam.
        
        Sed venenatis blandit porttitor. Praesent gravida tempus nulla, in vulputate libero iaculis sit amet. Curabitur quis lectus dui. Praesent quis ligula eget est lobortis ullamcorper. Etiam lorem felis, tempor rutrum laoreet et, mollis ac tellus. Aenean vitae tellus non ex aliquam varius. Donec leo lectus, ultrices at pulvinar eu, fringilla eget enim. Donec vestibulum nunc et arcu condimentum sagittis. Sed massa tortor, vestibulum ac arcu ut, congue tempus sapien. Cras vitae mi ut nisl pharetra efficitur quis auctor leo. Praesent viverra erat in ipsum imperdiet tempor. Aenean a magna justo.
        
        Vivamus porta rutrum lectus, at blandit libero pharetra vitae. Quisque sodales urna nisl, a auctor nibh tempus sed. Donec finibus egestas mi, quis facilisis orci molestie facilisis. Donec tellus massa, luctus quis felis nec, aliquet condimentum arcu. Praesent euismod varius erat. Lorem ipsum dolor sit amet, consectetur adipiscing elit. Vestibulum eu est sed erat pulvinar posuere. Vivamus convallis mattis lacus non mollis. Donec cursus felis eros, ac aliquet justo sagittis vel. Nulla eget consequat urna. Mauris nulla dui, blandit et porta vitae, aliquet et diam.
        
        Quisque ullamcorper dui vel tincidunt volutpat. Donec ultrices lacus sed semper placerat. Nulla nec ligula ullamcorper, consequat orci nec, finibus elit. Nullam nec augue a magna tincidunt feugiat quis et dui. Ut dolor neque, finibus eu erat in, tristique dignissim tortor. Aenean eget lorem non velit hendrerit mattis. Suspendisse a mi dolor. Etiam volutpat ac erat vitae aliquam. Nunc aliquam posuere lacus, a ultricies lacus pretium eget. Donec eget orci vel ex feugiat commodo. Quisque turpis velit, tempor et faucibus eleifend, luctus nec mi. Donec ultrices enim dui, ac blandit mauris ultrices euismod. Phasellus eget auctor massa, et tristique erat. Praesent imperdiet enim quis gravida cursus. Duis at dictum ex. Pellentesque sagittis et ipsum vitae interdum.
        
        Nullam augue libero, iaculis sed dui et, dignissim ultricies leo. Etiam in semper ante. Sed imperdiet non ligula ac tincidunt. Ut maximus, leo elementum interdum condimentum, leo tortor pellentesque arcu, eu molestie velit turpis in sapien. Praesent nibh libero, bibendum. 
        """
    
    let shortText = "Lorem ipsum"
    
    var body: some View {
        ScrollOrFill {
            VStack {
                Button("toggle short/long text") {
                    textIsLong.toggle()
                }
                
                Text(textIsLong ? longText : shortText)
            }
            .padding()
        }
    }
}

#Preview {
    ExampleView()
}
