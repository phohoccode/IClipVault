import SwiftUI
import UIKit

final class KeyboardViewController: UIInputViewController {
    private let viewModel = KeyboardViewModel()
    private var hostingController: UIHostingController<KeyboardRootView>?
    private var heightConstraint: NSLayoutConstraint?
    private var isSearchExpanded: Bool = false

    override func viewDidLoad() {
        super.viewDidLoad()

        let rootView = KeyboardRootView(
            viewModel: viewModel,
            onInsertText: { [weak self] text in
                self?.textDocumentProxy.insertText(text)
            },
            onDeleteBackward: { [weak self] in
                self?.textDocumentProxy.deleteBackward()
            },
            onInsertSpace: { [weak self] in
                self?.textDocumentProxy.insertText(" ")
            },
            onInsertReturn: { [weak self] in
                self?.textDocumentProxy.insertText("\n")
            },
            onAdvanceInputMode: { [weak self] in
                self?.advanceToNextInputMode()
            },
            onConfigureGlobeButton: { [weak self] button in
                guard let self else { return }
                button.addTarget(
                    self,
                    action: #selector(UIInputViewController.handleInputModeList(from:with:)),
                    for: .allTouchEvents
                )
            },
            onSearchModeChanged: { [weak self] searching in
                guard let self else { return }
                self.isSearchExpanded = searching
                self.updateKeyboardHeight()
            }
        )

        let hosting = UIHostingController(rootView: rootView)
        hosting.view.backgroundColor = .clear
        hosting.view.translatesAutoresizingMaskIntoConstraints = false

        addChild(hosting)
        view.addSubview(hosting.view)
        NSLayoutConstraint.activate([
            hosting.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            hosting.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            hosting.view.topAnchor.constraint(equalTo: view.topAnchor),
            hosting.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        hosting.didMove(toParent: self)
        self.hostingController = hosting

        let constraint = view.heightAnchor.constraint(equalToConstant: preferredKeyboardHeight())
        constraint.priority = UILayoutPriority(999)
        constraint.isActive = true
        self.heightConstraint = constraint
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateKeyboardHeight()
        viewModel.refreshAsync(
            hasFullAccess: hasFullAccess,
            needsInputModeSwitchKey: needsInputModeSwitchKey
        )
    }

    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        updateKeyboardHeight()
    }

    private func updateKeyboardHeight() {
        let targetHeight = preferredKeyboardHeight()
        if heightConstraint?.constant != targetHeight {
            heightConstraint?.constant = targetHeight
        }
    }

    private func preferredKeyboardHeight() -> CGFloat {
        let isLandscape = traitCollection.verticalSizeClass == .compact
        if isSearchExpanded {
            return isLandscape ? 252 : 340
        }
        return isLandscape ? 216 : 292
    }
}
