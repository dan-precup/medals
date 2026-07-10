//
//  MedalsGridView.swift
//  Medals
//
//  Created by Dan Precup on 2026-07-10.
//

import SwiftUI

struct MedalsGridView: View {
    @State private var viewModel: MedalsGridViewModel
    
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
                }
            }
        })
        .task {
            await viewModel.trigger(.viewHasLoaded)
        }
        .navigationTitle("Achievements")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.navBar, for: .navigationBar)
            .toolbarBackgroundVisibility(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
    }
}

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
