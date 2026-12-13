import SwiftUI
import MapKit

// Carte des detections : un petit cercle rouge par detection
// (MapCircle plutot que des Marker, conseille par l'enonce quand il y a beaucoup de points)
struct CarteFeux: View {
    let detections: [Detection]
    let latitude: Double
    let longitude: Double
    let rayonKm: Double
    var hauteur = 300.0

    var body: some View {
        let centre = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)

        Map(initialPosition: .region(MKCoordinateRegion(center: centre,
                                                        latitudinalMeters: rayonKm * 2500,
                                                        longitudinalMeters: rayonKm * 2500))) {
            Marker("Lieu", systemImage: "mappin", coordinate: centre)
                .tint(.blue)

            ForEach(detections) { detection in
                MapCircle(center: CLLocationCoordinate2D(latitude: detection.latitude,
                                                         longitude: detection.longitude),
                          radius: 400)
                    .foregroundStyle(.red.opacity(0.6))
            }
        }
        .frame(height: hauteur)
        .clipShape(.rect(cornerRadius: 12))
    }
}
