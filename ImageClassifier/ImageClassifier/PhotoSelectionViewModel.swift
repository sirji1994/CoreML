import SwiftUI
import PhotosUI
import Observation
import CoreML
import UIKit

@MainActor
@Observable
class PhotoSelectionViewModel {
    var selectedItem: PhotosPickerItem?
    var selectedImage: UIImage?
    var isLoading: Bool = false
    var errorMessage: String?
    var imageClassification: String?

    private let service: PhotoLibraryServiceProtocol

    init(service: PhotoLibraryServiceProtocol) {
        self.service = service
    }

    func loadSelectedItem() async {
        guard let item = selectedItem else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            let image = try await service.loadUIImage(from: item)
            selectedImage = image
        } catch {
            errorMessage = "Couldn't load photo."
        }
    }

    func removePhoto() {
        selectedItem = nil
        selectedImage = nil
        errorMessage = nil
    }
    
    func getImageClassification() async {
        guard let uiImage = selectedImage else {
            errorMessage = "No image selected."
            return
        }

        do {
            let config = MLModelConfiguration()
            let model = try ImageClassifier(configuration: config)

            let constraint = model.model.modelDescription
                .inputDescriptionsByName
                .values
                .first?
                .imageConstraint
            let width = constraint?.pixelsWide ?? 224
            let height = constraint?.pixelsHigh ?? 224

            guard let pixelBuffer = uiImage.pixelBuffer(width: width, height: height) else {
                errorMessage = "Couldn't prepare image."
                return
            }
            let output = try model.prediction(image: pixelBuffer)
            imageClassification = output.target
        } catch {
            errorMessage = "Classification failed."
            return
        }
    }

    
}


