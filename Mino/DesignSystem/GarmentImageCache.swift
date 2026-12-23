import UIKit

/// Decoded garment photos, so that scrolling the dressing does not decode the same PNG again
/// and again. In memory only: iOS empties it when it needs room, and nothing is written to disk.
enum GarmentImageCache {
    private static let images: NSCache<NSData, UIImage> = {
        let cache = NSCache<NSData, UIImage>()
        cache.totalCostLimit = 96 * 1024 * 1024
        return cache
    }()

    /// The photo itself is the key: a new photo can never show the previous one.
    static func cached(_ photo: Data) -> UIImage? {
        images.object(forKey: photo as NSData)
    }

    /// Decodes away from the main thread, then remembers the result.
    static func load(_ photo: Data) async -> UIImage? {
        if let image = cached(photo) { return image }
        return await Task.detached(priority: .userInitiated) { () -> UIImage? in
            guard let source = UIImage(data: photo) else { return nil }
            let image = source.preparingForDisplay() ?? source
            let pixels = image.size.width * image.scale * image.size.height * image.scale
            images.setObject(image, forKey: photo as NSData, cost: Int(pixels) * 4 + photo.count)
            return image
        }.value
    }

    static func removeAll() {
        images.removeAllObjects()
    }
}
