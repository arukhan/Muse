import UIKit

final class MuseumViewController: UIViewController {
    @IBOutlet private weak var statsLabel: UILabel!
    @IBOutlet private weak var modeControl: UISegmentedControl!
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var emptyStack: UIStackView!
    @IBOutlet private weak var emptyTitle: UILabel!
    @IBOutlet private weak var emptyMessage: UILabel!
    @IBOutlet private weak var exploreButton: UIButton!

    private let store = MuseumStore.shared
    private var showingFavorites: Bool { modeControl.selectedSegmentIndex == 1 }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.dataSource = self
        tableView.delegate = self
        Theme.round(exploreButton)
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Manage", style: .plain, target: self, action: #selector(manageCollections)
        )
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refresh()
    }

    private func refresh() {
        let unique = Set(store.data.collections.flatMap { $0.artworks.map(\.id) })
        statsLabel.text = "\(store.data.collections.count) collections   ·   \(unique.count) artworks   ·   \(store.data.favorites.count) favorites"
        let isEmpty = showingFavorites ? store.data.favorites.isEmpty : store.data.collections.isEmpty
        emptyStack.isHidden = !isEmpty
        tableView.isHidden = isEmpty
        emptyTitle.text = showingFavorites ? "Nothing saved yet" : "Your museum begins here"
        emptyMessage.text = showingFavorites
            ? "Save the art you love and revisit it anytime."
            : "Find an artwork in Discover and add it to your first exhibition."
        tableView.reloadData()
    }

    // MARK: - Actions

    @IBAction private func modeChanged(_ sender: UISegmentedControl) { refresh() }

    @IBAction private func exploreTapped(_ sender: UIButton) {
        tabBarController?.selectedIndex = 0
    }

    @objc private func manageCollections() {
        let collections = store.data.collections
        let alert = UIAlertController(title: "Delete an exhibition", message: "Favorites are kept separately.", preferredStyle: .actionSheet)
        for collection in collections {
            alert.addAction(UIAlertAction(title: collection.name, style: .destructive) { [weak self] _ in
                self?.confirmDelete(collection)
            })
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.popoverPresentationController?.barButtonItem = navigationItem.rightBarButtonItem
        present(alert, animated: true)
    }

    private func confirmDelete(_ collection: MuseumCollection) {
        let alert = UIAlertController(title: "Delete \(collection.name)?", message: "This removes the exhibition from your museum.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
            self?.store.deleteCollection(id: collection.id)
            self?.refresh()
        })
        present(alert, animated: true)
    }

    private func artwork(at indexPath: IndexPath) -> Artwork {
        showingFavorites ? store.data.favorites[indexPath.row] : store.data.collections[indexPath.section].artworks[indexPath.row]
    }
}

// MARK: - Table view

extension MuseumViewController: UITableViewDataSource, UITableViewDelegate {
    func numberOfSections(in tableView: UITableView) -> Int {
        showingFavorites ? 1 : store.data.collections.count
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        showingFavorites ? store.data.favorites.count : store.data.collections[section].artworks.count
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        guard !showingFavorites else { return "Saved artworks" }
        let collection = store.data.collections[section]
        return "\(collection.name) · \(collection.artworks.count)"
    }

    func tableView(_ tableView: UITableView, titleForFooterInSection section: Int) -> String? {
        guard !showingFavorites else { return nil }
        let collection = store.data.collections[section]
        let note = collection.note.nilIfEmpty
        return collection.artworks.isEmpty ? [note, "No artworks yet."].compactMap { $0 }.joined(separator: "\n") : note
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: ArtworkCell.reuseID, for: indexPath)
        if let cell = cell as? ArtworkCell {
            cell.configure(with: artwork(at: indexPath))
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        showArtwork(artwork(at: indexPath))
    }

    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        guard editingStyle == .delete else { return }
        let item = artwork(at: indexPath)
        if showingFavorites {
            store.toggleFavorite(item)
        } else {
            let collection = store.data.collections[indexPath.section]
            store.removeArtwork(id: item.id, from: collection.id)
        }
        refresh()
    }
}
