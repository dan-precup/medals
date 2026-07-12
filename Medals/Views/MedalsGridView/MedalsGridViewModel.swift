//
//  MedalsGridViewModel.swift
//  Medals
//
//  Created by Dan Precup on 2026-07-10.
//

import Foundation
import OSLog

/// One category section in the medal grid.
struct MedalsGridSection: Identifiable {
    var id: String { leadingtitle + (trailingTitle ?? "-") }
    /// Title shown on the leading side of the header.
    let leadingtitle: String
    /// Optional trailing header text, typically a `earned/total` count.
    let trailingTitle: String?
    /// Items in the section.
    let items: [MedalsGridItem]
}

/// Presentation data for a single medal cell.
struct MedalsGridItem: Identifiable {
    var id: String { imageName + title + subtitle }
    /// Name of the image asset.
    let imageName: String
    /// Medal name.
    let title: String
    /// Value or descriptor shown under the title.
    let subtitle: String
    /// Whether the cell should render at reduced opacity (medal not yet earned).
    let reducedOpacity: Bool
}

/// View model backing ``MedalsGridView``.
@Observable
@MainActor
final class MedalsGridViewModel {
    private struct Constants {
        static let tag = "MedalsGridViewModel"
    }
    /// Lifecycle inputs from the view.
    enum Input {
        /// Fired once when the view has loaded.
        case viewHasLoaded
    }

    private let medalsService: any MedalsService
    /// Whether a fetch is in progress.
    var isLoading = false
    /// Error message currently surfaced to the user, or `nil` when none.
    var errorMesage: String?
    /// Grid sections to render.
    var sections = [MedalsGridSection]()

    /// Creates a view model with the given medals service.
    /// - Parameter medalsService: Service used to read medals.
    init(medalsService: any MedalsService) {
        self.medalsService = medalsService
    }

    /// Handles a lifecycle input from the view.
    /// - Parameter input: The input to process.
    func trigger(_ input: Input) async {
        switch input {
        case .viewHasLoaded:
            
            guard !isLoading else { return }
            isLoading = true
            defer {
                isLoading = false
            }
    
            do {

                async let fechedUserMedals = medalsService.getUserMedals()
                async let fetchedMedalTypes = medalsService.getAllMedalTypes()
                async let fetchedMedalCategories = medalsService.getMedalCategories()
                
                var userMedals = [MedalType: Medal]()
                var userMedalsCountByCateg = [MedalCategory: Int]()
                
                let (medalTypes, medalCategories) = try await (fetchedMedalTypes, fetchedMedalCategories)
                
                for medal in try await fechedUserMedals {
                    userMedals[medal.type] = medal
                    userMedalsCountByCateg[medal.type.category] = (userMedalsCountByCateg[medal.type.category] ?? 0) + 1
                }
                
                let gridItems = makeMedalGridItemsByCategory(medalTypes: medalTypes, userMedals: userMedals)
                sections = makeGridSection(medalCategories: medalCategories,
                                           gridItems: gridItems,
                                           userMedalsCountByCateg: userMedalsCountByCateg)
            } catch {
                handleError(error, logMessage: "Cannot fetch user data")
                return
            }
        }
    }
    
    /// Builds the ordered grid sections, skipping empty categories.
    /// - Parameters:
    ///   - medalCategories: Categories to render, in order.
    ///   - gridItems: Grid items keyed by category.
    ///   - userMedalsCountByCateg: Count of earned medals per category.
    /// - Returns: The grid sections to render.
    private func makeGridSection(medalCategories: [MedalCategory],
                                 gridItems: [MedalCategory: [MedalsGridItem]],
                                 userMedalsCountByCateg: [MedalCategory: Int]) -> [MedalsGridSection] {
        var sections = [MedalsGridSection]()
        for category in medalCategories {
            let allMedalsCount = gridItems[category]?.count ?? 0
            // No point in showing just the section title if it's empty
            guard allMedalsCount > 0 else { continue }
            let userMedalCount = userMedalsCountByCateg[category] ?? 0
            let trailingTitle = category.needsCount ? "\(userMedalCount)/\(allMedalsCount)" : nil
            
            sections.append(MedalsGridSection(leadingtitle: category.title,
                                              trailingTitle: trailingTitle,
                                              items: gridItems[category] ?? []))
        }
        
        return sections
    }
    
    /// Groups grid items by category, marking unearned medals with reduced opacity.
    /// - Parameters:
    ///   - medalTypes: All known medal types.
    ///   - userMedals: The user's earned medals keyed by type.
    /// - Returns: Grid items grouped by category.
    private func makeMedalGridItemsByCategory(medalTypes: [MedalType], userMedals: [MedalType: Medal]) -> [MedalCategory: [MedalsGridItem]] {
        var medals = [MedalCategory: [MedalsGridItem]]()
        for medal in medalTypes {
            if medals[medal.category] == nil {
                medals[medal.category] = []
            }
            let userMedal = userMedals[medal]
            medals[medal.category]?.append(
                MedalsGridItem(
                    imageName: medal.imageName,
                    title: medal.name,
                    subtitle: computeMedalSubtitle(medal.dataType, value: userMedal?.value ?? 0),
                    reducedOpacity: userMedal == nil
                )
            )
            
        }
        
        return medals
    }
    
    /// Logs the error and surfaces a user-facing message.
    /// - Parameters:
    ///   - error: The error to log and surface.
    ///   - logMessage: Contextual message written to the log.
    private func handleError(_ error: any Error, logMessage: String) {
        let errorCode = (error as NSError).code
        Logger().error("\(Constants.tag): \(logMessage) [\(error.localizedDescription)][\(errorCode)]")
        errorMesage = "Cannot fetch the required information. Please try again later.(error code: \(errorCode))"
    }

    /// Formats a medal's value based on its data type.
    /// - Parameters:
    ///   - medalDataType: The medal's data type.
    ///   - value: The raw value to format.
    /// - Returns: The formatted display string.
    private func computeMedalSubtitle(_ medalDataType: MedalDataType, value: Double) -> String {
        switch medalDataType {
        case .time:
            Duration.seconds(value).formatted(.time(pattern: .hourMinuteSecond(padHourToLength: 2)))
        case .height:
            Measurement(value: value, unit: UnitLength.feet).formatted(.measurement(width: .abbreviated, usage: .asProvided))
        }
    }
}
