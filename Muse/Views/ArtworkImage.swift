import UIKit
import Kingfisher

enum ArtworkImage {
    static func configure(_ imageView: UIImageView, artwork: Artwork) {
        let placeholder = UIImage(named: "ArtworkPlaceholder")
        reset(imageView)
        imageView.image = placeholder
        guard let url = artwork.imageURL else { return }
        imageView.kf.setImage(
            with: url,
            placeholder: placeholder,
            options: [.transition(.fade(0.2)), .onFailureImage(placeholder)],
            completionHandler: { result in
                if case .failure(let error) = result {
                    print("Muse image request failed: \(url.absoluteString) — \(error)")
                }
            }
        )
    }

    static func reset(_ imageView: UIImageView) {
        imageView.kf.cancelDownloadTask()
        imageView.kf.setImage(with: nil as URL?, placeholder: UIImage(named: "ArtworkPlaceholder"))
    }
}
