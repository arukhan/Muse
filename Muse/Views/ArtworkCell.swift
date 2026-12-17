import UIKit

final class ArtworkCell: UITableViewCell {
    static let reuseID = "ArtworkCell"

    @IBOutlet private weak var artworkImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var artistLabel: UILabel!
    @IBOutlet private weak var dateLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        artworkImageView.layer.cornerRadius = 5
        artworkImageView.clipsToBounds = true
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        ArtworkImage.reset(artworkImageView)
        titleLabel.text = nil
        artistLabel.text = nil
        dateLabel.text = nil
    }

    func configure(with artwork: Artwork) {
        titleLabel.text = artwork.title
        artistLabel.text = artwork.artist
        dateLabel.text = artwork.date
        artworkImageView.accessibilityLabel = artwork.title
        ArtworkImage.configure(artworkImageView, artwork: artwork)
    }
}
