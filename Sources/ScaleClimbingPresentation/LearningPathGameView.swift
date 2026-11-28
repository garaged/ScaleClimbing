import MusicTheoryCore
import SwiftUI

public struct LearningPathGameView: View {
    @StateObject private var viewModel: LearningPathViewModel

    public init(
        viewModel: @autoclosure @escaping () -> LearningPathViewModel = LearningPathViewModel()
    ) {
        _viewModel = StateObject(wrappedValue: viewModel())
    }

    public var body: some View {
        PracticeScreen {
            VStack(alignment: .leading, spacing: 16) {
                Text("Today’s mixed practice")
                    .font(.title3.weight(.semibold))
                    .accessibilityIdentifier("path.title")

                if viewModel.storageUnavailable {
                    Text("Saved learning progress cannot be read. Existing data has been preserved. Restart the app or seek support before changing progress.")
                        .accessibilityIdentifier("path.storageUnavailable")
                } else {
                    Toggle(
                        "Simplified explanations",
                        isOn: Binding(
                            get: { viewModel.progress.accessibility.simplifiedExplanations },
                            set: { viewModel.setSimplified($0) }
                        )
                    )
                    .accessibilityIdentifier("path.simple")

                    Toggle(
                        "Large controls",
                        isOn: Binding(
                            get: { viewModel.progress.accessibility.largeControls },
                            set: { viewModel.setLargeControls($0) }
                        )
                    )
                    .accessibilityIdentifier("path.large")

                    Text("Mark reviewed records your own report; it does not measure mastery.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)

                    ForEach(viewModel.plan) { item in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(AppCopy.text(item.skill.title))
                                .font(.headline)
                            Text(
                                viewModel.progress.accessibility.simplifiedExplanations
                                    ? "Review due."
                                    : AppCopy.text(item.reason)
                            )
                            .foregroundStyle(.secondary)

                            if let route = AppRoute(rawValue: item.skill.routeIdentifier) {
                                NavigationLink(String(format: AppCopy.text("Open %@"), AppCopy.text(item.skill.title)), value: route)
                                    .accessibilityIdentifier("path.open.\(item.skill.rawValue)")
                            }

                            Button("Mark reviewed") {
                                viewModel.markReviewed(item.skill)
                            }
                            .buttonStyle(.borderedProminent)
                            .controlSize(
                                viewModel.progress.accessibility.largeControls ? .large : .regular
                            )
                            .accessibilityIdentifier("path.review.\(item.skill.rawValue)")
                        }
                        .padding()
                        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
                    }
                }
            }
            .padding(.vertical)
        }
        .navigationTitle("Learning Path")
    }
}
