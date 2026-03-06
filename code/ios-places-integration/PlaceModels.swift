// PlaceModels.swift
// SCC200 Group 6-5 — Lancashire Places Integration
//
// Data models for the /api/places/* endpoints.
// Drop into TrainApp/TrainApp/Models/

import Foundation
import CoreLocation

// MARK: - Place

struct Place: Decodable, Identifiable {
    let id: Int
    let name: String
    let category: String
    let type: String?
    let cuisine: String?
    let address: String?
    let postcode: String?
    let town: String?
    let latitude: Double?
    let longitude: Double?
    let phone: String?
    let website: String?
    let opening_hours: String?
    let stars: Double?
    let wheelchair: String?
    let distance_km: Double?        // present in /nearby results
    let relevance_score: Double?    // present in /semantic results

    enum CodingKeys: String, CodingKey {
        case id = "osm_id"
        case name, category, type, cuisine, address, postcode, town
        case latitude, longitude, phone, website, opening_hours, stars, wheelchair
        case distance_km, relevance_score
    }

    /// Category display name
    var categoryDisplay: String {
        switch category {
        case "restaurants": return "Restaurant"
        case "cafes":       return "Café"
        case "pubs":        return "Pub"
        case "hotels":      return "Hotel"
        case "attractions": return "Attraction"
        default:            return category.capitalized
        }
    }

    /// SF Symbol icon for the category
    var categoryIcon: String {
        switch category {
        case "restaurants": return "fork.knife"
        case "cafes":       return "cup.and.saucer"
        case "pubs":        return "wineglass"
        case "hotels":      return "bed.double"
        case "attractions": return "star"
        default:            return "mappin"
        }
    }

    /// CoreLocation coordinate (nil if lat/lon missing)
    var coordinate: CLLocationCoordinate2D? {
        guard let lat = latitude, let lon = longitude else { return nil }
        return CLLocationCoordinate2D(latitude: lat, longitude: lon)
    }

    /// Star string for hotels
    var starDisplay: String? {
        guard let s = stars else { return nil }
        return String(repeating: "★", count: Int(s))
    }

    /// Distance formatted as "0.4 km" or "320 m"
    var distanceDisplay: String? {
        guard let d = distance_km else { return nil }
        return d < 1.0 ? "\(Int(d * 1000)) m" : String(format: "%.1f km", d)
    }
}

// MARK: - API Response wrappers

struct PlacesNearbyResponse: Decodable {
    let status: String
    let lat: Double
    let lon: Double
    let radius_km: Double
    let count: Int
    let data: [Place]
}

struct PlacesSearchResponse: Decodable {
    let status: String
    let query: String
    let count: Int
    let data: [Place]
}

struct PlacesSemanticResponse: Decodable {
    let status: String
    let query: String
    let mode: String
    let count: Int
    let data: [Place]
}

struct PlacesCategoryCount: Decodable, Identifiable {
    var id: String { category }
    let category: String
    let count: Int
}

struct PlacesCategoriesResponse: Decodable {
    let status: String
    let data: [PlacesCategoryCount]
}

struct PlacesStatsData: Decodable {
    let total_places: Int
    let by_category: [PlacesCategoryCount]
    let top_towns: [TownCount]
}

struct TownCount: Decodable, Identifiable {
    var id: String { town }
    let town: String
    let count: Int
}

struct PlacesStatsResponse: Decodable {
    let status: String
    let data: PlacesStatsData
}
