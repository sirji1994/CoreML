import Foundation
import _PhotosUI_SwiftUI
import PhotosUI
import UIKit

protocol PhotoLibraryServiceProtocol {
    func loadUIImage(from item: PhotosPickerItem) async throws -> UIImage
}

struct PhotoLibraryService: PhotoLibraryServiceProtocol {
    func loadUIImage(from item: PhotosPickerItem) async throws -> UIImage {
        if let data = try await item.loadTransferable(type: Data.self),
           let image = UIImage(data: data) {
            return image
        }
        throw PhotoLoadError.unsupported
    }

    enum PhotoLoadError: Error {
        case unsupported
    }
}


