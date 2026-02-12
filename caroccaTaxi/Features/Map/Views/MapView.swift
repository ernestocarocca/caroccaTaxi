import SwiftUI
import MapKit
import CoreLocation

struct MapView: View {

    // ===== Map State =====
    @State private var currentRegion =
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 59.33, longitude: 18.06),
            span: MKCoordinateSpan(latitudeDelta: 0.20, longitudeDelta: 0.20)
        )

    @State private var cameraPosition: MapCameraPosition =
        .region(
            MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: 59.33, longitude: 18.06),
                span: MKCoordinateSpan(latitudeDelta: 0.20, longitudeDelta: 0.20)
            )
        )

    @State private var selectedCoordinate: CLLocationCoordinate2D?
    @State private var address: String = ""

    // ===== Search =====
    @State private var searchText = ""
    @State private var completions: [MKLocalSearchCompletion] = []

    private let completer = MKLocalSearchCompleter()
    private let geocoder = CLGeocoder()

    var body: some View {

        ZStack {

            // ===== MAP =====
            MapReader { reader in
                Map(position: $cameraPosition) {

                    if let coord = selectedCoordinate {
                        Marker("Pickup", coordinate: coord)
                    }
                }
                .ignoresSafeArea()
                .onTapGesture { screenPoint in

                    if let coordinate = reader.convert(screenPoint, from: .local) {

                        selectedCoordinate = coordinate

                        currentRegion = MKCoordinateRegion(
                            center: coordinate,
                            span: MKCoordinateSpan(
                                latitudeDelta: 0.03,
                                longitudeDelta: 0.03
                            )
                        )

                        cameraPosition = .region(currentRegion)

                        fetchAddress(for: coordinate)
                    }
                }
            }

            // ===== PANEL =====
            VStack {
                Spacer()

                VStack(spacing: 10) {

                    TextField("Search destination", text: $searchText)
                        .padding(10)
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                        .onChange(of: searchText) { _ in
                            updateSuggestions()
                        }

                    // Suggestions List
                    ForEach(completions, id: \.self) { item in
                        Button {
                            selectCompletion(item)
                        } label: {
                            VStack(alignment: .leading) {
                                Text(item.title)
                                Text(item.subtitle)
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }

                    Divider()

                    if selectedCoordinate != nil {
                        Text(address.isEmpty ? "Looking up address..." : address)
                            .font(.caption)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(16)
                .padding()
            }
        }
    }

    // ===== Autocomplete =====
    private func updateSuggestions() {

        completer.region = currentRegion
        completer.queryFragment = searchText

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            completions = completer.results
        }
    }

    private func selectCompletion(_ completion: MKLocalSearchCompletion) {

        let request = MKLocalSearch.Request(completion: completion)
        let search = MKLocalSearch(request: request)

        search.start { response, _ in

            guard let item = response?.mapItems.first,
                  let coordinate = item.placemark.location?.coordinate
            else { return }

            selectedCoordinate = coordinate
            address = item.name ?? completion.title

            currentRegion = MKCoordinateRegion(
                center: coordinate,
                span: MKCoordinateSpan(latitudeDelta: 0.03, longitudeDelta: 0.03)
            )

            cameraPosition = .region(currentRegion)

            completions = []
            searchText = ""
        }
    }

    // ===== Reverse Geocode =====
    private func fetchAddress(for coordinate: CLLocationCoordinate2D) {

        let location = CLLocation(
            latitude: coordinate.latitude,
            longitude: coordinate.longitude
        )

        geocoder.reverseGeocodeLocation(location) { places, _ in
            guard let place = places?.first else { return }

            address =
                [
                    place.name,
                    place.locality,
                    place.country
                ]
                .compactMap { $0 }
                .joined(separator: ", ")
        }
    }
}

#Preview {
    MapView()
}

