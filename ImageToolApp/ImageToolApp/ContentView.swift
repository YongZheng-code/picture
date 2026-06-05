import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = HomeViewModel()
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    headerView
                    
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                        ForEach(viewModel.features) { feature in
                            FeatureCard(feature: feature)
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .navigationTitle("极简图片工具")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    private var headerView: some View {
        VStack(spacing: 8) {
            Text("纯本地处理")
                .font(.subheadline)
                .foregroundColor(.secondary)
            Text("无需网络，保护隐私")
                .font(.caption)
                .foregroundColor(.gray)
        }
        .padding(.bottom, 10)
    }
}

struct FeatureCard: View {
    let feature: FeatureItem
    
    var body: some View {
        NavigationLink(destination: destinationView) {
            VStack(spacing: 12) {
                Image(systemName: feature.icon)
                    .font(.system(size: 32))
                    .foregroundColor(feature.color)
                
                Text(feature.title)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text(feature.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity, minHeight: 120)
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .gray.opacity(0.2), radius: 4, x: 0, y: 2)
        }
    }
    
    @ViewBuilder
    private var destinationView: some View {
        switch feature.type {
        case .longImage:
            LongImageStitchView()
        case .gridCut:
            GridCutView()
        case .compress:
            ImageCompressView()
        case .formatConvert:
            FormatConvertView()
        case .filter:
            SimpleFilterView()
        }
    }
}

#Preview {
    ContentView()
}
