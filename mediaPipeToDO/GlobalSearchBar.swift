//
//  GlobalSearchBar.swift
//  mediaPipeToDO
//
//  Created by Shriyans Agrawal on 06/09/25.
//

import SwiftUI

struct GlobalSearchBar: View {
    @ObservedObject var searchManager: SearchManager
    @Binding var selectedSidebarItem: ContentView.SidebarItem?
    @FocusState private var isSearchFocused: Bool
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            // Search Field
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                    .font(.system(size: 16))
                
                TextField("Search tasks, lists, and boards...", text: $searchManager.searchText)
                    .textFieldStyle(.plain)
                    .font(.system(size: 14))
                    .onSubmit {
                        // Handle search submission if needed
                    }
                    .onChange(of: searchManager.searchText) { newValue in
                        searchManager.search(newValue)
                    }
                    .focused($isSearchFocused, equals: true)
                
                if !searchManager.searchText.isEmpty {
                    Button(action: {
                        searchManager.clearSearch()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                            .font(.system(size: 14))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(.controlBackgroundColor))
                    .stroke(Color(.separatorColor), lineWidth: 1)
            )
            .frame(maxWidth: 400)
            .padding(.horizontal, 16)
            .padding(.top, 12)
            
            // Search Results Overlay
            if searchManager.isShowingResults && !searchManager.searchResults.isEmpty {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(searchManager.searchResults.prefix(10)) { result in
                        SearchResultRow(result: result) {
                            searchManager.selectResult(result)
                        }
                    }
                }
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(.regularMaterial)
                        .stroke(Color(.separatorColor), lineWidth: 1)
                )
                .frame(maxWidth: 400)
                .shadow(color: .black.opacity(0.15), radius: 12, x: 0, y: 6)
                .padding(.horizontal, 16)
                .padding(.top, 56) // Position below the search field
                .zIndex(1000)
            }
        }
        .onAppear {
            searchManager.setSidebarBinding($selectedSidebarItem)
        }
    }
}

struct SearchResultRow: View {
    let result: SearchResult
    let onSelect: () -> Void
    @State private var isHovered = false
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(isHovered ? Color(.selectedControlColor).opacity(0.5) : Color.clear)
                .animation(.easeInOut(duration: 0.15), value: isHovered)
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 8) {
                    Image(systemName: iconForType(result.type))
                        .foregroundColor(colorForType(result.type))
                        .font(.system(size: 14))
                        .frame(width: 16)
                    Text(result.name)
                        .font(.system(size: 14))
                        .foregroundColor(.primary)
                        .lineLimit(1)
                    Spacer(minLength: 0)
                    Text(result.type.displayName)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal, 8)
                // Small gray text below each result
                if let taskboardName = result.taskboardName, !taskboardName.isEmpty {
                    Text("in → \(taskboardName)")
                        .font(.system(size: 11))
                        .foregroundColor(.gray)
                        .padding(.horizontal, 8)
                }
            }
        }
        .frame(minHeight: 50, maxHeight: 50)
        .contentShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .onTapGesture {
            onSelect()
        }
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.15)) {
                isHovered = hovering
            }
        }
    }
    
    private func iconForType(_ type: SearchResult.SearchResultType) -> String {
        switch type {
        case .task:
            return "checkmark.circle"
        case .taskList:
            return "list.bullet"
        case .taskboard:
            return "square.stack.3d.up"
        }
    }
    
    private func colorForType(_ type: SearchResult.SearchResultType) -> Color {
        switch type {
        case .task:
            return .blue
        case .taskList:
            return .green
        case .taskboard:
            return .orange
        }
    }
}