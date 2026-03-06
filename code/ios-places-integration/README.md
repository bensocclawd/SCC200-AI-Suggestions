# iOS Places Integration

SwiftUI integration for the Lancashire places API into the TrainApp iOS client.

## Files

| File | Drop into | Description |
|------|-----------|-------------|
| `PlaceModels.swift`    | `TrainApp/Models/`   | Decodable models for all places API responses |
| `PlacesService.swift`  | `TrainApp/App/`      | Extends `DBSccAPIClient` with places endpoints |
| `PlacesViewModel.swift`| `TrainApp/App/`      | `ObservableObject` ViewModel driving the UI |
| `PlacesView.swift`     | `TrainApp/App/`      | Full SwiftUI view with map, list, search, filters |

## How to add to the app

**1. Drop the 4 files into the Xcode project**

**2. Add a Places tab to `ContentView.swift`:**
```swift
TabView {
    // ... existing tabs ...
    PlacesView()
        .tabItem {
            Label("Places", systemImage: "mappin.and.ellipse")
        }
}
```

**3. Add MapKit to your target** (if not already present):
Xcode → Target → Signing & Capabilities → + Capability → Maps

That's it.

## What the UI includes

- **Near Station tab** — places within adjustable radius of Lancaster station, sorted by distance
- **Search tab** — keyword search (exact matches)
- **Ask AI tab** — semantic search (understands meaning)
- **Category chips** — filter by Restaurants / Cafés / Pubs / Hotels / Attractions
- **Place detail view** — address, map, hours, phone (tap to call), website (tap to open), wheelchair access
- **Radius slider** — adjust search radius from 0.5–10 km

## Example queries (Ask AI tab)

- `romantic dinner for two`
- `family day out with kids`
- `cheap lunch near the station`
- `traditional British pub`
- `things to do outdoors`
- `budget hotel`
- `coffee and cake`
