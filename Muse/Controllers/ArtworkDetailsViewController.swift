import UIKit

final class ArtworkDetailsViewController: UIViewController {
    @IBOutlet private weak var artworkImageView: UIImageView!
    @IBOutlet private weak var styleLabel: UILabel!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var artistLabel: UILabel!
    @IBOutlet private weak var dateLabel: UILabel!
    @IBOutlet private weak var descriptionLabel: UILabel!
    @IBOutlet private weak var metadataLabel: UILabel!
    @IBOutlet private weak var collectButton: UIButton!
    @IBOutlet private weak var favoriteButton: UIButton!
    @IBOutlet private weak var recordButton: UIButton!
    @IBOutlet private weak var collectionStatusLabel: UILabel!

    var artwork: Artwork?
    private let store = MuseumStore.shared

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Artwork"
        [collectButton, favoriteButton, recordButton].forEach { Theme.round($0) }
        guard let artwork else {
            titleLabel.text = "Artwork unavailable"
            collectButton.isEnabled = false
            favoriteButton.isEnabled = false
            recordButton.isEnabled = false
            return
        }
        ArtworkImage.configure(artworkImageView, artwork: artwork)
        styleLabel.text = (artwork.style?.nilIfEmpty ?? artwork.artworkType?.nilIfEmpty ?? "ARTWORK").uppercased()
        titleLabel.text = artwork.title
        artistLabel.text = artwork.artist
        dateLabel.text = artwork.date
        descriptionLabel.text = artwork.plainDescription
        let fields: [(String, String?)] = [
            ("Type", artwork.artworkType),
            ("Medium", artwork.medium),
            ("Dimensions", artwork.dimensions),
            ("Culture", artwork.origin),
            ("Department", artwork.department)
        ]
        let rows = fields.compactMap { name, value -> String? in
            guard let value, !value.isEmpty else { return nil }
            return "\(name): \(value)"
        }
        metadataLabel.text = (rows + ["Museum: Cleveland Museum of Art"]).joined(separator: "\n\n")
        updateSavedState()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateSavedState()
    }

    // MARK: - Actions

    @IBAction private func collectTapped(_ sender: UIButton) {
        guard let artwork,
              let controller = storyboard?.instantiateViewController(withIdentifier: "CurateVC") as? CurateViewController else { return }
        controller.artwork = artwork
        controller.collections = store.data.collections
        controller.delegate = self
        present(UINavigationController(rootViewController: controller), animated: true)
    }

    @IBAction private func favoriteTapped(_ sender: UIButton) {
        guard let artwork else { return }
        store.toggleFavorite(artwork)
        updateSavedState()
    }

    @IBAction private func recordTapped(_ sender: UIButton) {
        guard let url = artwork?.museumURL else { return }
        UIApplication.shared.open(url)
    }

    private func updateSavedState() {
        guard let artwork else { return }
        let isSaved = store.isFavorite(artwork)
        favoriteButton.setTitle(isSaved ? "♥  Remove from Favorites" : "♡  Save to Favorites", for: .normal)
        let names = store.data.collections.filter { collection in
            collection.artworks.contains { $0.id == artwork.id }
        }.map(\.name)
        collectionStatusLabel.text = names.isEmpty ? "Not in a personal exhibition yet." : "In your museum: " + names.joined(separator: ", ")
    }
}

// MARK: - Data passed back

extension ArtworkDetailsViewController: CollectionDelegate {
    func collectionDidSave(_ draft: CollectionDraft) {
        guard let artwork else { return }
        store.add(artwork, to: draft)
        updateSavedState()
    }
}

extension UIViewController {
    func showArtwork(_ artwork: Artwork) {
        guard let controller = storyboard?.instantiateViewController(withIdentifier: "ArtworkDetailsVC") as? ArtworkDetailsViewController else { return }
        controller.artwork = artwork
        navigationController?.pushViewController(controller, animated: true)
    }
}
