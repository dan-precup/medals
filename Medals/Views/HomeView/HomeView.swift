//
//  ContentView.swift
//  Medals
//
//  Created by Dan Precup on 2026-07-10.
//

import SwiftUI

/// The home screen: activity rings, achievements rail and recent workouts.
struct HomeView: View {
    private struct Constants {
        static let ringLineWidth: CGFloat = 20
        static let ringLineWidthSmall: CGFloat = 10
        static let medalsViewHeight: CGFloat = 100
        static let caloriesRingColor: Color = .red
        static let timeRingColor: Color = .cyan
        static let stepsRingColor: Color = .green
    }

    @State private var viewModel: HomeViewModel
    @Environment(AppCoordinator.self) var coordinator
    @Environment(\.scenePhase) private var scenePhase

    /// Creates a HomeView bound to the given view model.
    /// - Parameter viewModel: The view model driving the screen.
    init(viewModel: HomeViewModel) {
        self.viewModel = viewModel
    }
    
    private var caloriesRing: ActivityRing.ViewData {
        ActivityRing.ViewData(lineWidth: Constants.ringLineWidth, value: viewModel.caloriesProgress, color: Constants.caloriesRingColor)
    }
    private var stepsRing: ActivityRing.ViewData {
        ActivityRing.ViewData(lineWidth: Constants.ringLineWidth, value: viewModel.stepsProgress, color: Constants.stepsRingColor)
    }
    private var timeRing: ActivityRing.ViewData {
        ActivityRing.ViewData(lineWidth: Constants.ringLineWidth, value: viewModel.exerciseTimeProgress, color: Constants.timeRingColor)
    }
    
    var body: some View {
        ScrollView(.vertical) {
            LazyVStack(spacing: .spacingXLarge) {
                
                ActivityRingsView(viewData: [caloriesRing, stepsRing, timeRing])
                
                VStack(alignment: .leading, spacing: 0) {
                    HomeViewHeader(title: "Today", subtitle: "How's your activity looking like today")
                    
                    IndividualActivityRingsStack(viewData: [
                        stackEntry(ring: caloriesRing, label: "Calories", value: viewModel.caloriesValueText, goal: viewModel.caloriesGoalText),
                        stackEntry(ring: stepsRing, label: "Steps", value: viewModel.stepsValueText, goal: viewModel.stepsGoalText),
                        stackEntry(ring: timeRing, label: "Active time", value: viewModel.exerciseTimeValueText, goal: viewModel.exerciseTimeGoalText),
                    ])
                    .padding(.top, .spacingSmall)
                }.padding(.horizontal)
                
                VStack {
                    Button(action: {
                        coordinator.push(.medalsGridView)
                    }) {
                        HStack {
                            HomeViewHeader(title: "Achievements", subtitle: "Records and races you've earned")
                            Spacer()
                            Image(systemName: "arrow.right.circle").font(.footnote)
                        }.foregroundStyle(Color(uiColor: .label))
                    }.padding(.horizontal)
                    
                    Loadable(isLoading: viewModel.isLoading) {
                        ScrollView(.horizontal) {
                            LazyHStack(alignment: .top) {
                                ForEach(viewModel.userMedals) { medal in
                                    MedalView(medal: medal)
                                        .frame(height: Constants.medalsViewHeight)
                                        .onTapGesture {
                                            coordinator.push(.medalsGridView)
                                        }
                                }
                            }
                        }.scrollIndicators(.hidden)
                    }.padding(.top)
                }
                
                VStack(alignment: .leading) {
                    HomeViewHeader(title: "Workouts", subtitle: viewModel.workoutsSubtitle)
                    Loadable(isLoading: viewModel.isLoading) {
                        VStack {
                            ForEach(viewModel.workouts) { workout in
                                WorkoutRow(workout: workout)
                            }
                        }
                    }
                    .padding(.top)
                }.padding(.horizontal)
            }
            
        }
        .alert("Sorry", isPresented: Binding(get: { viewModel.errorMesage != nil }, set: { if !$0 { viewModel.errorMesage = nil } })) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(viewModel.errorMesage ?? "")
        }
        .navigationTitle("Home")
        .navigationSubtitle(viewModel.isLoading ? "Loading..." : "Updated " + viewModel.lastUpdateDate.formatted(.relative(presentation: .named)))
        .task {
            await viewModel.trigger(.viewIsLoaded)
        }
        .onChange(of: scenePhase) { _, newPhase in
            guard newPhase == .active else { return }
            Task { await viewModel.trigger(.viewIsLoaded) }
        }
    }
    
    /// Builds a stack entry that mirrors a ring's color at a smaller line width.
    /// - Parameters:
    ///   - ring: Source ring providing the value and color.
    ///   - label: Metric label (e.g. `"Calories"`).
    ///   - value: Current value text.
    ///   - goal: Goal text.
    /// - Returns: A ready-to-render ``IndividualActivityRingsStack/ViewData``.
    private func stackEntry(ring: ActivityRing.ViewData, label: String, value: String, goal: String) -> IndividualActivityRingsStack.ViewData {
        let small = ActivityRing.ViewData(lineWidth: Constants.ringLineWidthSmall, value: ring.value, color: ring.color)
        return IndividualActivityRingsStack.ViewData(ringViewData: small, label: label, value: value, goal: goal)
    }
    
}

#Preview {
    NavigationStack {
        HomeView(viewModel: .preview)
    }.environment(AppCoordinator())
}
