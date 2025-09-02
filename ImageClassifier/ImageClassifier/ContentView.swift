//
//  ContentView.swift
//  ImageClassifier
//
//  Created by Piyush Singh on 20/08/25.
//

import SwiftUI
import PhotosUI
import Observation

struct ContentView: View {
    @State private var viewModel = PhotoSelectionViewModel(service: PhotoLibraryService())

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .center, spacing: 16) {
                    if let image = viewModel.selectedImage {
                        ImageDisplayView(image: image)
                    } else {
                        ImagePlaceholderView()
                    }
                    
                    if viewModel.isLoading {
                        ProgressView("Loading photo…")
                            .frame(maxWidth: .infinity, alignment: .center)
                    }
                    
                    if let error = viewModel.errorMessage {
                        Text(error)
                            .font(.footnote)
                            .foregroundStyle(.red)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .accessibilityLabel(Text("Error: \(error)"))
                    }
                    
                    PhotosPicker(
                        selection: $viewModel.selectedItem,
                        matching: .images,
                        photoLibrary: .shared()
                    ) {
                        Label("Choose Photo", systemImage: "photo.on.rectangle")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .accessibilityAddTraits(.isButton)
                    
                    if viewModel.selectedImage != nil {
                        Button(role: .destructive) {
                            viewModel.removePhoto()
                        } label: {
                            Label("Remove Photo", systemImage: "trash")
                                .frame(maxWidth: .infinity)
                        }
                        .accessibilityAddTraits(.isButton)
                        
                        Text(viewModel.imageClassification ?? "")
                            .font(.title)
                            .foregroundStyle(.primary)
                    }
                }
                .padding()
            }
            .navigationTitle("Select Photo")
        }
        .onChange(of: viewModel.selectedItem) { _ in
            Task {
                await viewModel.loadSelectedItem()
                await viewModel.getImageClassification()
            }
        }
    }
}

#Preview {
    ContentView()
}
