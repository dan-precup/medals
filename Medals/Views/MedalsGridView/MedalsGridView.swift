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
            spacing: .spacingXLarge,
            pinnedViews: [.sectionHeaders]
        ) {
            ForEach(sections) { section in
                
                Section {
                    ForEach(section.items) { item in
                        VStack {
                            Image(item.imageName)
                            
                            VStack {
                                Text(item.title).font(.footnote)
                                    .bold()
                                Text(item.subtitle).font(.caption)
                            }.padding(.top, .spacingSmall)
                        }.padding(.horizontal)
                    }
        
                } header: {

                    HStack {
                        Text(section.leadingtitle).font(.footnote).bold()
                            .foregroundStyle(Color.headerTextSecondary)
                        Spacer()
                        if let trailingTitle = section.trailingTitle {
                            Text(trailingTitle)
                                .foregroundStyle(Color.headerTextTertiary)
                        }
                    }
                    .padding(.spacingSmall)
                    .background(Color.headerBackground)
                    .font(.footnote).bold()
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
