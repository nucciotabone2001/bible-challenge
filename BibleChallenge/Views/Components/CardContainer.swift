//
//  CardContainer.swift
//  BibleChallenge
//
//  Reusable rounded "card" surface used throughout the UI.
//

import SwiftUI

/// A rounded, subtly-filled container that groups related content into a card.
///
/// Uses only system materials/colors so it adapts automatically to Dark Mode
/// and the user's accent color.
struct CardContainer<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
            .background(.quaternary, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

/// A labelled statistic shown inside a card: a caption, a large value, and an
/// optional accent tint for the value.
struct StatRow: View {
    let title: String
    let value: String
    var systemImage: String? = nil
    var valueColor: Color = .primary

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label {
                Text(title)
            } icon: {
                if let systemImage {
                    Image(systemName: systemImage)
                }
            }
            .font(.headline)
            .foregroundStyle(.secondary)

            Text(value)
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundStyle(valueColor)
                .contentTransition(.numericText())
        }
    }
}
