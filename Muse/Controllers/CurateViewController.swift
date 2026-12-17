import UIKit

protocol CollectionDelegate: AnyObject {
    func collectionDidSave(_ draft: CollectionDraft)
}

final class CurateViewController: UIViewController {
    @IBOutlet private weak var previewImage: UIImageView!
    @IBOutlet private weak var artworkLabel: UILabel!
    @IBOutlet private weak var nameField: UITextField!
    @IBOutlet private weak var noteField: UITextField!
    @IBOutlet private weak var chooseButton: UIButton!
    @IBOutlet private weak var saveButton: UIButton!
    @IBOutlet private weak var hintLabel: UILabel!

    weak var delegate: CollectionDelegate?
    var artwork: Artwork?
    var collections: [MuseumCollection] = []
    private var selectedID: UUID?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Add to Collection"
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .cancel, target: self, action: #selector(cancel)
        )
        [chooseButton, saveButton].forEach { Theme.round($0) }
        if let artwork {
            artworkLabel.text = artwork.title + "\n" + artwork.artist
            ArtworkImage.configure(previewImage, artwork: artwork)
        }
        nameField.delegate = self
        noteField.delegate = self
        chooseButton.isEnabled = !collections.isEmpty
        hintLabel.text = collections.isEmpty ? "Create your first exhibition below." : "Choose an existing exhibition or create a new one."
        updateSaveButton()
    }

    // MARK: - Actions

    @objc private func cancel() { dismiss(animated: true) }

    @IBAction private func chooseTapped(_ sender: UIButton) {
        let alert = UIAlertController(title: "Your Exhibitions", message: nil, preferredStyle: .actionSheet)
        for collection in collections {
            alert.addAction(UIAlertAction(title: collection.name, style: .default) { [weak self] _ in
                self?.selectedID = collection.id
                self?.nameField.text = collection.name
                self?.noteField.text = collection.note
                self?.noteField.isEnabled = false
                self?.updateSaveButton()
            })
        }
        alert.addAction(UIAlertAction(title: "Create a new one", style: .default) { [weak self] _ in
            self?.selectedID = nil
            self?.nameField.text = ""
            self?.noteField.text = ""
            self?.noteField.isEnabled = true
            self?.updateSaveButton()
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.popoverPresentationController?.sourceView = sender
        alert.popoverPresentationController?.sourceRect = sender.bounds
        present(alert, animated: true)
    }

    @IBAction private func nameChanged(_ sender: UITextField) {
        if selectedID != nil { noteField.text = "" }
        selectedID = nil
        noteField.isEnabled = true
        updateSaveButton()
    }

    @IBAction private func saveTapped(_ sender: UIButton) {
        let name = nameField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !name.isEmpty, artwork != nil else { return }
        let draft = CollectionDraft(
            name: name,
            note: noteField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
            existingID: selectedID
        )
        delegate?.collectionDidSave(draft)
        dismiss(animated: true)
    }

    private func updateSaveButton() {
        let name = nameField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        saveButton.isEnabled = !name.isEmpty && artwork != nil
        saveButton.alpha = saveButton.isEnabled ? 1 : 0.5
    }
}

// MARK: - Keyboard

extension CurateViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}
