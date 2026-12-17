import UIKit

protocol FiltersDelegate: AnyObject {
    func filtersDidChange(_ filters: GalleryFilters)
}

final class FiltersViewController: UIViewController {
    @IBOutlet private weak var imagesSwitch: UISwitch!
    @IBOutlet private weak var paintingsSwitch: UISwitch!
    @IBOutlet private weak var sortControl: UISegmentedControl!
    @IBOutlet private weak var applyButton: UIButton!

    weak var delegate: FiltersDelegate?
    var filters = GalleryFilters()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Filters"
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .cancel, target: self, action: #selector(cancel)
        )
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Reset", style: .plain, target: self, action: #selector(reset)
        )
        Theme.round(applyButton)
        displayFilters()
    }

    private func displayFilters() {
        imagesSwitch.isOn = filters.imagesOnly
        paintingsSwitch.isOn = filters.paintingsOnly
        sortControl.selectedSegmentIndex = filters.sort.rawValue
    }

    // MARK: - Actions

    @objc private func cancel() { dismiss(animated: true) }

    @objc private func reset() {
        filters = GalleryFilters()
        displayFilters()
    }

    @IBAction private func applyTapped(_ sender: UIButton) {
        let updated = GalleryFilters(
            imagesOnly: imagesSwitch.isOn,
            paintingsOnly: paintingsSwitch.isOn,
            sort: ArtworkSort(rawValue: sortControl.selectedSegmentIndex) ?? .relevance
        )
        delegate?.filtersDidChange(updated)
        dismiss(animated: true)
    }
}
