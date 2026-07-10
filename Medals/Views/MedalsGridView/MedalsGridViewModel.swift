//
//  MedalsGridViewModel.swift
//  Medals
//
//  Created by Dan Precup on 2026-07-10.
//

import Foundation
import OSLog

struct MedalsGridSection: Identifiable {
    var id: String { leadingtitle + (trailingTitle ?? "-") }
    let leadingtitle: String
    let trailingTitle: String?
    let items: [MedalsGridItem]
}

struct MedalsGridItem: Identifiable {
    var id: String { imageName + title + subtitle }
    let imageName: String
    let title: String
    let subtitle: String
    let reducedOpacity: Bool
}

@Observable
@MainActor
final class MedalsGridViewModel {
    private struct Constants {
        static let tag = "MedalsGridViewModel"
    }
    enum Input {
        case viewHasLoaded
    }

    private let medalsService: any MedalsService
    var isLoading = false
    var errorMesage: String?
    var sections = [MedalsGridSection]()
    
    init(medalsService: any MedalsService) {
        self.medalsService = medalsService
    }
    
    func trigger(_ input: Input) async {
        switch input {
        case .viewHasLoaded:
            
            guard !isLoading else { return }
            isLoading = true
//            defer {
//                isLoading = false
//            }
            
            var userMedals = [MedalType: Medal]()
            var userMedalsForCategoryCount = [MedalCategory: Int]()
            
            do {
                for medal in try await medalsService.getUserMedals() {
                    userMedals[medal.type] = medal
                    userMedalsForCategoryCount[medal.type.category] = (userMedalsForCategoryCount[medal.type.category] ?? 0) + 1
                }
            } catch {
                handleError(error, logMessage: "Cannot fetch user medals")
                return
            }
            
            var medalTypes = [MedalType]()
            do {
                medalTypes = try await medalsService.getAllMedalTypes()
            } catch {
                handleError(error, logMessage: "Cannot fetch medals types")
                return
            }
            
            
            var medalCategories = [MedalCategory]()
            do {
                medalCategories = try await medalsService.getMedalCategories()
            } catch {
                handleError(error, logMessage: "Cannot fetch medals categories")
                return
            }
            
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
            
            var sections = [MedalsGridSection]()
            for category in medalCategories {
                let allMedalsCount = medals[category]?.count ?? 0
                // No point in showing just the section title if it's empty
                guard allMedalsCount > 0 else { continue }
                let userMedalCount = userMedalsForCategoryCount[category] ?? 0
                let trailingTitle = category.needsCount ? "\(userMedalCount)/\(allMedalsCount)" : nil
                
                sections.append(MedalsGridSection(leadingtitle: category.title,
                                                  trailingTitle: trailingTitle,
                                                  items: medals[category] ?? []))
            }
            
            
            self.sections = sections
            
        }
    }
    
    private func handleError(_ error: any Error, logMessage: String) {
        let errorCode = (error as NSError).code
        Logger().error("\(Constants.tag): \(logMessage) [\(error.localizedDescription)][\(errorCode)]")
        errorMesage = "Cannot fetch the required information. Please try again later.(error code: \(errorCode))"
    }
    
    private func computeMedalSubtitle(_ medalDataType: MedalDataType, value: Double) -> String {
        switch medalDataType {
        case .time:
            Duration.seconds(value).formatted(.time(pattern: .hourMinuteSecond(padHourToLength: 2)))
        case .height:
            Measurement(value: value, unit: UnitLength.feet).formatted(.measurement(width: .abbreviated))
        }
    }
}
