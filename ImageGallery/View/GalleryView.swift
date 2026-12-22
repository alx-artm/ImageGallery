//
//  GalleryView.swift
//  ImageGallery
//
//  Created by Alex on 17.12.25.
//


import SwiftUI

struct GalleryView: View {
    
    @StateObject private var viewModel = GalleryViewModel(
        loader: ImageLoader(),
        cache: CoreDataImageCache(context: CoreDataStack.shared.context),
        maxItems: 100
    )
    
    let columns: [GridItem] = [
        GridItem(.adaptive(minimum: 150, maximum: 600), spacing: nil, alignment: nil),
    ]
    
    var body: some View {
        
        Text("Items count: \(viewModel.items.count.description)")
            .padding()
        
        ScrollView {
            LazyVGrid(columns: columns, alignment: .center, spacing: nil) {
                ForEach(viewModel.items) {item in
                    PhotoCellView(photo: item)
                        .onAppear {
                            Task {
                                await viewModel.loadMoreIfNeeded(currentItem: item)
                            }
                        }
                }
            }
            .padding(8)
        }
        .onAppear {
            viewModel.loadInitial()
        }
    }
}


#Preview {
    GalleryView()
}
