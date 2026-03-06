// PlacesViewModel.swift
// SCC200 Group 6-5 — Lancashire Places Integration
//
// ObservableObject ViewModel that drives PlacesView.
// Drop into TrainApp/TrainApp/App/

import Foundation
import Combine

@MainActor
final class PlacesViewModel: ObservableObject {

    // MARK: Published state

    @Published var places:       [Place]  = []
    @Published var isLoading:    Bool     = false
    @Published var errorMessage: String?  = nil
    @Published var searchQuery:  String   = ""
    @Published var selectedCategory: PlaceCategory? = nil
    @Published var searchMode:   SearchMode = .nearby
    @Published var radius:       Double   = 1.0  // km

    // MARK: Types

    enum SearchMode: String, CaseIterable, Identifiable {
        case nearby   = "Near Station"
        case keyword  = "Search"
        case semantic = "Ask AI"
        var id: String { rawValue }
    }

    private let client = DBSccAPIClient.shared

    // MARK: - Load

    func load() async {
        isLoading = true
        errorMessage = nil

        do {
            switch searchMode {
            case .nearby:
                let result = try await client.getPlacesNearStation(
                    radius:   radius,
                    category: selectedCategory,
                    limit:    50
                )
                places = result.data

            case .keyword:
                guard !searchQuery.isEmpty else {
                    places = []
                    isLoading = false
                    return
                }
                let result = try await client.searchPlaces(
                    query:    searchQuery,
                    category: selectedCategory,
                    limit:    40
                )
                places = result.data

            case .semantic:
                guard !searchQuery.isEmpty else {
                    places = []
                    isLoading = false
                    return
                }
                let result = try await client.searchPlacesSemantic(
                    query:    searchQuery,
                    category: selectedCategory,
                    limit:    20
                )
                places = result.data
            }
        } catch {
            errorMessage = error.localizedDescription
            places = []
        }

        isLoading = false
    }

    // MARK: - Helpers

    func selectCategory(_ category: PlaceCategory?) {
        selectedCategory = category
        Task { await load() }
    }

    func setRadius(_ r: Double) {
        radius = r
        if searchMode == .nearby {
            Task { await load() }
        }
    }

    func setMode(_ mode: SearchMode) {
        searchMode = mode
        searchQuery = ""
        places = []
        if mode == .nearby {
            Task { await load() }
        }
    }
}
