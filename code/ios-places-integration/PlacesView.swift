// PlacesView.swift
// SCC200 Group 6-5 — Lancashire Places Integration
//
// SwiftUI view for browsing Lancashire places near Lancaster station.
// Drop into TrainApp/TrainApp/App/
// Add to ContentView.swift or as a tab in your TabView.

import SwiftUI
import MapKit

// MARK: - Root view

struct PlacesView: View {
    @StateObject private var vm = PlacesViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Mode picker
                Picker("Mode", selection: Binding(
                    get:  { vm.searchMode },
                    set:  { vm.setMode($0) }
                )) {
                    ForEach(PlacesViewModel.SearchMode.allCases) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.top, 8)

                // Search bar (keyword / semantic modes)
                if vm.searchMode != .nearby {
                    HStack {
                        Image(systemName: vm.searchMode == .semantic ? "sparkles" : "magnifyingglass")
                            .foregroundStyle(.secondary)
                        TextField(
                            vm.searchMode == .semantic
                                ? "e.g. romantic dinner, family day out..."
                                : "Search places...",
                            text: $vm.searchQuery
                        )
                        .autocorrectionDisabled()
                        .submitLabel(.search)
                        .onSubmit { Task { await vm.load() } }

                        if !vm.searchQuery.isEmpty {
                            Button { vm.searchQuery = ""; vm.places = [] } label: {
                                Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                            }
                        }
                    }
                    .padding(10)
                    .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 10))
                    .padding(.horizontal)
                    .padding(.top, 8)
                }

                // Category filter chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        CategoryChip(label: "All", icon: "mappin", selected: vm.selectedCategory == nil) {
                            vm.selectCategory(nil)
                        }
                        ForEach(PlaceCategory.allCases) { cat in
                            CategoryChip(
                                label:    cat.displayName,
                                icon:     cat.icon,
                                selected: vm.selectedCategory == cat
                            ) {
                                vm.selectCategory(vm.selectedCategory == cat ? nil : cat)
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                }

                // Radius slider (nearby mode only)
                if vm.searchMode == .nearby {
                    HStack {
                        Image(systemName: "location.circle").foregroundStyle(.secondary)
                        Slider(value: Binding(
                            get: { vm.radius },
                            set: { vm.setRadius($0) }
                        ), in: 0.5...10, step: 0.5)
                        Text("\(String(format: "%.1f", vm.radius)) km")
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                            .frame(width: 55, alignment: .trailing)
                    }
                    .padding(.horizontal)
                }

                Divider()

                // Content
                if vm.isLoading {
                    Spacer()
                    ProgressView("Loading places...")
                    Spacer()

                } else if let error = vm.errorMessage {
                    Spacer()
                    ContentUnavailableView("Couldn't load places", systemImage: "wifi.slash", description: Text(error))
                    Spacer()

                } else if vm.places.isEmpty && vm.searchMode != .nearby {
                    Spacer()
                    ContentUnavailableView(
                        "No results",
                        systemImage: vm.searchMode == .semantic ? "sparkles" : "magnifyingglass",
                        description: Text(vm.searchMode == .semantic
                            ? "Try describing what you're looking for"
                            : "Try a different search term")
                    )
                    Spacer()

                } else {
                    List(vm.places) { place in
                        NavigationLink(destination: PlaceDetailView(place: place)) {
                            PlaceRowView(place: place)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Places")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                if vm.searchMode == .nearby {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            Task { await vm.load() }
                        } label: {
                            Image(systemName: "arrow.clockwise")
                        }
                    }
                }
                if vm.searchMode != .nearby && !vm.searchQuery.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Search") {
                            Task { await vm.load() }
                        }
                    }
                }
            }
            .task { await vm.load() }
        }
    }
}

// MARK: - Place row

struct PlaceRowView: View {
    let place: Place

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Icon
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(categoryColor(place.category).opacity(0.15))
                    .frame(width: 40, height: 40)
                Image(systemName: place.categoryIcon)
                    .foregroundStyle(categoryColor(place.category))
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(place.name)
                    .font(.headline)
                    .lineLimit(1)

                HStack(spacing: 4) {
                    Text(place.categoryDisplay)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    if let cuisine = place.cuisine, !cuisine.isEmpty {
                        Text("·")
                            .foregroundStyle(.tertiary)
                        Text(cuisine.capitalized)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    if let stars = place.starDisplay {
                        Text("·")
                            .foregroundStyle(.tertiary)
                        Text(stars)
                            .font(.caption)
                            .foregroundStyle(.orange)
                    }
                }

                if let town = place.town, !town.isEmpty {
                    Text(town)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                if let dist = place.distanceDisplay {
                    Text(dist)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
                if let score = place.relevance_score {
                    Text("\(Int(score * 100))%")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
    }

    func categoryColor(_ category: String) -> Color {
        switch category {
        case "restaurants": return .orange
        case "cafes":       return .brown
        case "pubs":        return .purple
        case "hotels":      return .blue
        case "attractions": return .green
        default:            return .gray
        }
    }
}

// MARK: - Place detail

struct PlaceDetailView: View {
    let place: Place

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {

                // Header
                VStack(alignment: .leading, spacing: 6) {
                    Text(place.name)
                        .font(.title2.bold())
                    HStack {
                        Label(place.categoryDisplay, systemImage: place.categoryIcon)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        if let stars = place.starDisplay {
                            Text(stars).foregroundStyle(.orange)
                        }
                    }
                    if let dist = place.distanceDisplay {
                        Label(dist + " from station", systemImage: "location")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.horizontal)

                Divider()

                // Map (if coordinates available)
                if let coord = place.coordinate {
                    Map(position: .constant(.region(MKCoordinateRegion(
                        center: coord,
                        latitudinalMeters: 500,
                        longitudinalMeters: 500
                    )))) {
                        Annotation(place.name, coordinate: coord) {
                            Image(systemName: place.categoryIcon)
                                .padding(6)
                                .background(.white, in: Circle())
                                .shadow(radius: 2)
                        }
                    }
                    .frame(height: 200)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal)
                }

                // Details
                VStack(alignment: .leading, spacing: 12) {
                    if let address = place.address, !address.isEmpty {
                        DetailRow(icon: "mappin", label: "Address", value: address)
                    }
                    if let town = place.town, !town.isEmpty {
                        DetailRow(icon: "building.2", label: "Town", value: town + (place.postcode.map { ", \($0)" } ?? ""))
                    }
                    if let cuisine = place.cuisine, !cuisine.isEmpty {
                        DetailRow(icon: "fork.knife", label: "Cuisine", value: cuisine.capitalized)
                    }
                    if let hours = place.opening_hours, !hours.isEmpty {
                        DetailRow(icon: "clock", label: "Hours", value: hours)
                    }
                    if let phone = place.phone, !phone.isEmpty {
                        DetailRow(icon: "phone", label: "Phone", value: phone)
                        Button {
                            if let url = URL(string: "tel:\(phone.replacingOccurrences(of: " ", with: ""))") {
                                UIApplication.shared.open(url)
                            }
                        } label: {
                            Label("Call", systemImage: "phone.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.green)
                        .padding(.horizontal)
                    }
                    if let website = place.website, !website.isEmpty, let url = URL(string: website) {
                        DetailRow(icon: "globe", label: "Website", value: website)
                        Link(destination: url) {
                            Label("Open Website", systemImage: "safari")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .padding(.horizontal)
                    }
                    if let wheelchair = place.wheelchair {
                        DetailRow(
                            icon: "figure.roll",
                            label: "Wheelchair",
                            value: wheelchair == "yes" ? "Accessible ✓" : wheelchair.capitalized
                        )
                    }
                }
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .navigationTitle(place.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Supporting views

struct CategoryChip: View {
    let label:    String
    let icon:     String
    let selected: Bool
    let action:   () -> Void

    var body: some View {
        Button(action: action) {
            Label(label, systemImage: icon)
                .font(.caption.weight(.medium))
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(
                    selected
                        ? Color.accentColor
                        : Color(.secondarySystemBackground),
                    in: Capsule()
                )
                .foregroundStyle(selected ? .white : .primary)
        }
    }
}

struct DetailRow: View {
    let icon:  String
    let label: String
    let value: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .foregroundStyle(.secondary)
                .frame(width: 20)
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.subheadline)
            }
        }
    }
}

// MARK: - Preview

#Preview {
    PlacesView()
}
