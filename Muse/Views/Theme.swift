import UIKit

enum Theme {
    static let ink = UIColor(red: 37/255, green: 39/255, blue: 34/255, alpha: 1)
    static let olive = UIColor(red: 70/255, green: 84/255, blue: 67/255, alpha: 1)
    static let ivory = UIColor(red: 247/255, green: 244/255, blue: 237/255, alpha: 1)

    static func round(_ button: UIButton?) {
        guard let button else { return }
        button.layer.cornerRadius = 9
        button.clipsToBounds = true
    }
}
