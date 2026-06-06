//
//  ViewController.swift
//  SwiftTerm
//
//  Synthetic scrollback harness used to reproduce the iOS scroll-corruption bug.
//  It feeds the terminal a large amount of coloured content (mimicking a TUI like
//  Claude Code) so that there is plenty of scrollback to drag through. No SSH or
//  network is involved — the bug, if present, is purely in SwiftTerm's rendering.
//

import UIKit
import SwiftTerm

class ViewController: UIViewController {
    private var terminalView: TerminalView!

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black

        let tv = TerminalView(frame: view.bounds, font: UIFont.monospacedSystemFont(ofSize: 13, weight: .regular))
        tv.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tv)
        NSLayoutConstraint.activate([
            tv.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tv.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tv.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tv.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
        terminalView = tv
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // Feed once the view has its final size so cols/rows are known.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            self?.feedSynthetic()
        }
    }

    private func feedSynthetic() {
        let esc = "\u{1b}"
        var s = ""

        // A coloured "welcome box" similar to a TUI app, repeated, plus many
        // plain + coloured scrollback lines so there is lots to scroll through.
        func box(_ title: String) -> String {
            let bg = "\(esc)[48;5;52m\(esc)[38;5;217m" // pink-ish bg, light fg
            let reset = "\(esc)[0m"
            var b = ""
            b += "\(bg) ╭───────────────────────────────────────────╮ \(reset)\r\n"
            b += "\(bg) │  \(title.padding(toLength: 39, withPad: " ", startingAt: 0))│ \(reset)\r\n"
            b += "\(bg) │  Choose a plan that looks best            │ \(reset)\r\n"
            b += "\(bg) │  > 1. Pro    2. Max    3. Enterprise      │ \(reset)\r\n"
            b += "\(bg) ╰───────────────────────────────────────────╯ \(reset)\r\n"
            return b
        }

        for i in 0..<60 {
            s += "\(esc)[38;5;244mbash-5.2# \(esc)[0mecho line \(i) --dangerously-skip-permissions\r\n"
            s += "Welcome to Claude — iteration \(i)\r\n"
            if i % 5 == 0 {
                s += box("Welcome to Claude (\(i))")
            }
            // A line with several different cell background colours across the row.
            var rainbow = ""
            for c in 0..<12 {
                rainbow += "\(esc)[48;5;\(16 + c * 18)m  \(esc)[0m"
            }
            s += rainbow + "  agents, reliability improvements\r\n"
        }
        s += "\(esc)[38;5;244mbash-5.2# \(esc)[0m"

        terminalView.feed(text: s)
    }
}
