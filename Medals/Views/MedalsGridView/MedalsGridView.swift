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
                }
            } else {
                MedalsGridViewContent(sections: viewModel.sections)
            }
        }
        .padding(.vertical)
        .task {
            await viewModel.trigger(.viewHasLoaded)
        }
        .navigationTitle("Achievements")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.navBar, for: .navigationBar)
            .toolbarBackgroundVisibility(.visible, for: .navigationBar)
    }
}

struct MedalsGridViewContent: View {
    @State var sections: [MedalsGridSection]
    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: .spacingMedium), GridItem(.flexible(), spacing: .spacingMedium)]) {
            ForEach(sections) { section in
                
                Section {
                    
                    
                } header: {
                    Text(section.leadingtitle)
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
