// PlacesService.swift
// SCC200 Group 6-5 — Lancashire Places Integration
//
// Extends DBSccAPIClient with all /api/places/* endpoints.
// Drop into TrainApp/TrainApp/App/ and import alongside the existing client.

import Foundation

// MARK: - Lancaster station coordinates

extension CLLocationCoordinate2D {
    static let lancasterStation = CLLocationCoordinate2D(
        latitude:  54.0466,
        longitude: -2.8007
    )
}

import CoreLocation

// MARK: - Places endpoints

extension DBSccAPIClient {

    // MARK: Nearby

    /// Find places within `radius` km of a point.
    /// Defaults to Lancaster station if no coordinates given.
    func getPlacesNearby(
        lat:      Double  = 54.0466,
        lon:      Double  = -2.8007,
        radius:   Double  = 1.0,
        category: PlaceCategory? = nil,
        limit:    Int     = 20,
        fields:   String? = nil
    ) async throws -> PlacesNearbyResponse {
        var params: [String: String] = [
            "lat":    String(lat),
            "lon":    String(lon),
            "radius": String(radius),
            "limit":  String(limit),
        ]
        if let category = category { params["category"] = category.rawValue }
        if let fields   = fields   { params["fields"]   = fields }

        return try await makeRequest(endpoint: "/api/places/nearby", queryParams: params)
    }

    /// Convenience: places near Lancaster station
    func getPlacesNearStation(
        radius:   Double  = 1.0,
        category: PlaceCategory? = nil,
        limit:    Int     = 20
    ) async throws -> PlacesNearbyResponse {
        return try await getPlacesNearby(
            lat:      54.0466,
            lon:      -2.8007,
            radius:   radius,
            category: category,
            limit:    limit
        )
    }

    // MARK: Keyword search

    /// Full-text keyword search across name, cuisine, address, town.
    func searchPlaces(
        query:    String,
        category: PlaceCategory? = nil,
        town:     String? = nil,
        limit:    Int     = 20
    ) async throws -> PlacesSearchResponse {
        var params: [String: String] = [
            "q":     query,
            "limit": String(limit),
        ]
        if let category = category { params["category"] = category.rawValue }
        if let town     = town     { params["town"]     = town }

        return try await makeRequest(endpoint: "/api/places/search", queryParams: params)
    }

    // MARK: Semantic search

    /// AI semantic search — understands the *meaning* of a query, not just keywords.
    ///
    /// Examples:
    /// - "romantic dinner for two"
    /// - "family day out with kids"
    /// - "cheap lunch near the station"
    /// - "traditional British pub"
    /// - "things to do outdoors"
    func searchPlacesSemantic(
        query:     String,
        category:  PlaceCategory? = nil,
        limit:     Int    = 20,
        threshold: Double = 0.2
    ) async throws -> PlacesSemanticResponse {
        var params: [String: String] = [
            "q":         query,
            "limit":     String(limit),
            "threshold": String(threshold),
        ]
        if let category = category { params["category"] = category.rawValue }

        return try await makeRequest(endpoint: "/api/places/semantic", queryParams: params)
    }

    // MARK: Categories & stats

    func getPlacesCategories() async throws -> PlacesCategoriesResponse {
        return try await makeRequest(endpoint: "/api/places/categories")
    }

    func getPlacesStats() async throws -> PlacesStatsResponse {
        return try await makeRequest(endpoint: "/api/places/stats")
    }
}

// MARK: - PlaceCategory enum

enum PlaceCategory: String, CaseIterable, Identifiable {
    case restaurants
    case cafes
    case pubs
    case hotels
    case attractions

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .restaurants: return "Restaurants"
        case .cafes:       return "Cafés"
        case .pubs:        return "Pubs"
        case .hotels:      return "Hotels"
        case .attractions: return "Attractions"
        }
    }

    var icon: String {
        switch self {
        case .restaurants: return "fork.knife"
        case .cafes:       return "cup.and.saucer"
        case .pubs:        return "wineglass"
        case .hotels:      return "bed.double"
        case .attractions: return "star"
        }
    }
}
