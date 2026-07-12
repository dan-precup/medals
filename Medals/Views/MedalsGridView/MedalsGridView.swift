//
//  MedalsGridView.swift
//  Medals
//
//  Created by Dan Precup on 2026-07-10.
//

import SwiftUI

/// Screen that shows the user's medals grouped by category.
struct MedalsGridView: View {
    @State private var viewModel: MedalsGridViewModel

    /// Creates a grid view bound to the given view model.
    /// - Parameter viewModel: The view model driving the screen.
    init(viewModel: MedalsGridViewModel) {
        self.viewModel = viewModel
    }
    
    var body: some View {
        ScrollView {
            if viewModel.isLoading {
                HStack {
                    ProgressView()
                    Text("Loading...").font(.footnote)
                }.padding(.vertical)
            } else {
                MedalsGridViewContent(sections: viewModel.sections)
            }
        }
        .toolbar(content: {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                   // no op
                } label: {
                    Image(systemName: "ellipsis")
                        .rotationEffect(.degrees(-90))
                }
            }
        })
        .task {
            await viewModel.trigger(.viewHasLoaded)
        }
        .alert("Sorry", isPresented: Binding(
              get: { viewModel.errorMesage != nil },
              set: { if !$0 { viewModel.errorMesage = nil } }
          )) {
              Button("OK", role: .cancel) { }
          } message: {
              Text(viewModel.errorMesage ?? "")
          }
        .navigationTitle("Achievements")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.navBar, for: .navigationBar)
            .toolbarBackgroundVisibility(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
    }
}

/// Renders the sectioned medal grid, adapting column count to size class.
struct MedalsGridViewContent: View {
    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    private let minSize: CGFloat = 150
    private var columns: [GridItem] {
        switch horizontalSizeClass {
        case .regular:
            [GridItem(.adaptive(minimum: minSize))]
        case .compact:
            [
                GridItem(
                    .flexible(minimum: minSize),
                    spacing: .spacingXLarge
                ),
                GridItem(.flexible(minimum: minSize), spacing: .spacingXLarge)
            ]
            
            
        case .none, .some(_):
            [GridItem(.adaptive(minimum: minSize))]
        }
    }
    /// Sections to render in the grid.
    var sections: [MedalsGridSection]
    var body: some View {
        LazyVGrid(
            columns: columns,
            alignment: .center,
            spacing: .spacingXLarge,
            pinnedViews: [.sectionHeaders]
        ) {
            ForEach(sections) { section in
                
                Section {
                    ForEach(section.items) { item in
                        MedalView(medal: item)
                    }
        
                } header: {
                    MedalsGridViewSectionTitle(title: section.leadingtitle, subtitle: section.trailingTitle)
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        MedalsGridView(viewModel: MedalsGridViewModel(medalsService: MedalsServiceImpl()))
    }
}
