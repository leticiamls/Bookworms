//
//  UIImage+Resize.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 07/12/26.
//
import UIKit

extension UIImage {
    /// Reduz a imagem para caber em maxDimension x maxDimension e devolve JPEG.
    func resizedJPEGData(maxDimension: CGFloat = 512, quality: CGFloat = 0.8) -> Data? {
        let largest = max(size.width, size.height)
        guard largest > 0 else { return nil }

        let scale = min(1, maxDimension / largest)
        let newSize = CGSize(width: size.width * scale, height: size.height * scale)

        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        let resized = UIGraphicsImageRenderer(size: newSize, format: format).image { _ in
            draw(in: CGRect(origin: .zero, size: newSize))
        }
        return resized.jpegData(compressionQuality: quality)
    }
}
