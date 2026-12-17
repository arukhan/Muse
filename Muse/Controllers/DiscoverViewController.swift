import UIKit

final class DiscoverViewController: UIViewController {
    @IBOutlet private weak var searchField: UITextField!
    @IBOutlet private weak var searchButton: UIButton!
    @IBOutlet private weak var filtersButton: UIButton!
    @IBOutlet private weak var countLabel: UILabel!
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var statusStack: UIStackView!
    @IBOutlet private weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet private weak var statusTitle: UILabel!
    @IBOutlet private weak var statusMessage: UILabel!
    @IBOutlet private weak var retryButton: UIButton!

    private enum State {
        case loading, content, empty, error(String)
    }

    private let api = ArtworkAPI()
    private var filters = GalleryFilters()
    private var artworks: [Artwork] = []
    private var visibleArtworks: [Artwork] = []
    private var lastQuery = ""
    private var state = State.loading
    private var requestTask: Task<Void, Never>?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.dataSource = self
        tableView.delegate = self
        tableView.keyboardDismissMode = .onDrag
        searchField.delegate = self
        [searchButton, filtersButton, retryButton].forEach { Theme.round($0) }
        loadArtworks()
    }

    deinit { requestTask?.cancel() }

    // MARK: - Actions

    @IBAction private func searchTapped(_ sender: UIButton) {
        submitSearch()
    }

    @IBAction private func filterTapped(_ sender: UIButton) {
        guard let controller = storyboard?.instantiateViewController(withIdentifier: "FiltersVC") as? FiltersViewController else { return }
        controller.filters = filters
        controller.delegate = self
        present(UINavigationController(rootViewController: controller), animated: true)
    }

    @IBAction private func retryTapped(_ sender: UIButton) {
        switch state {
        case .empty:
            filters = GalleryFilters(imagesOnly: false)
            if artworks.isEmpty {
                searchField.text = ""
                submitSearch()
            } else {
                updateResults()
            }
        default:
            loadArtworks()
        }
    }

    private func submitSearch() {
        searchField.resignFirstResponder()
        lastQuery = searchField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        loadArtworks()
    }

    // MARK: - Networking and rendering

    private func loadArtworks() {
        requestTask?.cancel()
        artworks = []
        visibleArtworks = []
        render(.loading)
        let query = lastQuery
        requestTask = Task { [weak self, api = self.api] in
            do {
                let results = try await api.fetchArtworks(search: query)
                guard !Task.isCancelled, let self else { return }
                self.artworks = results
                self.updateResults()
            } catch {
                guard !Task.isCancelled, let self else { return }
                self.render(.error(error.localizedDescription))
            }
        }
    }

    private func updateResults() {
        visibleArtworks = filters.apply(to: artworks)
        tableView.reloadData()
        render(visibleArtworks.isEmpty ? .empty : .content)
    }

    private func render(_ state: State) {
        self.state = state
        // Task inherits the view controller's main-actor context.
        activityIndicator.stopAnimating()
        retryButton.isHidden = true
        statusStack.isHidden = false
        tableView.isHidden = true
        filtersButton.isEnabled = true

        switch state {
        case .loading:
            activityIndicator.startAnimating()
            filtersButton.isEnabled = false
            countLabel.text = "CLEVELAND MUSEUM OF ART"
            statusTitle.text = "Opening the gallery…"
            statusMessage.text = "Discovering artworks from the museum."
        case .content:
            statusStack.isHidden = true
            tableView.isHidden = false
        case .empty:
            countLabel.text = "NO RESULTS"
            statusTitle.text = "No artworks found"
            statusMessage.text = "Try a different search or clear your filters."
            retryButton.setTitle("Clear filters / search", for: .normal)
            retryButton.isHidden = false
        case .error(let message):
            countLabel.text = "GALLERY UNAVAILABLE"
            statusTitle.text = "The gallery is temporarily closed"
            statusMessage.text = "Check your connection and try again.\n\(message)"
            retryButton.setTitle("Try again", for: .normal)
            retryButton.isHidden = false
            filtersButton.isEnabled = false
        }
    }
}

// MARK: - Table view

extension DiscoverViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        visibleArtworks.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: ArtworkCell.reuseID, for: indexPath)
        if let cell = cell as? ArtworkCell {
            cell.configure(with: visibleArtworks[indexPath.row])
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        showArtwork(visibleArtworks[indexPath.row])
    }
}

// MARK: - Search and custom delegate

extension DiscoverViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        submitSearch()
        return true
    }
}

extension DiscoverViewController: FiltersDelegate {
    func filtersDidChange(_ filters: GalleryFilters) {
        self.filters = filters
        updateResults()
    }
}
