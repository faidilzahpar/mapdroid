import SwiftUI
import UIKit
import MapLibre
import CoreLocation

public struct MapTapInfo: Identifiable {
    public let id = UUID()
    public let title: String
    public let subtitle: String
    public let attributes: [(key: String, value: String)]
    public let coordinate: CLLocationCoordinate2D
}

public struct MapLibreView: UIViewRepresentable {
    public typealias UIViewType = MLNMapView

    public static let styleURL = URL(string: "https://faidilzahpar.github.io/mvt-server/style.json")!

    private static let mvtLayerIds: Set<String> = [
        "mvt-pois-circle",
        "mvt-places-circle",
        "mvt-buildings-fill",
        "mvt-roads-line",
        "mvt-boundaries-line",
        "mvt-water-fill",
        "mvt-water-line",
        "mvt-landuse-fill"
    ]

    let initialCenter: CLLocationCoordinate2D
    let initialZoom: Double
    let onMapReady: (MLNMapView) -> Void
    let onTapInfo: (MapTapInfo) -> Void

    public init(
        initialCenter: CLLocationCoordinate2D = CLLocationCoordinate2D(latitude: -6.861, longitude: 107.586),
        initialZoom: Double = 13.5,
        onMapReady: @escaping (MLNMapView) -> Void = { _ in },
        onTapInfo: @escaping (MapTapInfo) -> Void = { _ in }
    ) {
        self.initialCenter = initialCenter
        self.initialZoom = initialZoom
        self.onMapReady = onMapReady
        self.onTapInfo = onTapInfo
    }

    public func makeUIView(context: Context) -> MLNMapView {
        let mapView = MLNMapView(frame: .zero, styleURL: Self.styleURL)
        mapView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        mapView.setCenter(initialCenter, zoomLevel: initialZoom, animated: false)
        mapView.delegate = context.coordinator

        let tapGesture = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
        tapGesture.cancelsTouchesInView = false
        mapView.addGestureRecognizer(tapGesture)

        DispatchQueue.main.async {
            onMapReady(mapView)
        }

        return mapView
    }

    public func updateUIView(_ uiView: MLNMapView, context: Context) {
    }

    public func makeCoordinator() -> Coordinator {
        Coordinator(onTapInfo: onTapInfo)
    }

    public class Coordinator: NSObject, MLNMapViewDelegate {
        let onTapInfo: (MapTapInfo) -> Void

        init(onTapInfo: @escaping (MapTapInfo) -> Void) {
            self.onTapInfo = onTapInfo
        }

        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard gesture.state == .ended, let mapView = gesture.view as? MLNMapView else { return }
            let point = gesture.location(in: mapView)
            let coordinate = mapView.convert(point, toCoordinateFrom: mapView)

            // Use a 24pt hit box so thin vector lines and POI circles are easy to tap on touch screens.
            let tapRect = CGRect(x: point.x - 12, y: point.y - 12, width: 24, height: 24)
            let features = mapView.visibleFeatures(in: tapRect, styleLayerIdentifiers: MapLibreView.mvtLayerIds)

            if let feature = features.first {
                let rawAttrs = feature.attributes
                let name = (rawAttrs["name"] as? String)
                    ?? (rawAttrs["name:id"] as? String)
                    ?? (rawAttrs["kind"] as? String)
                    ?? "Fitur Vektor MVT"
                let kind = (rawAttrs["kind"] as? String) ?? "Vector Tile"

                let preferredKeys = ["name", "kind", "kind_detail", "height", "min_zoom"]
                var pairs: [(key: String, value: String)] = []
                for key in preferredKeys {
                    if let val = rawAttrs[key] {
                        let text = String(describing: val)
                        if !text.isEmpty {
                            pairs.append((key: key, value: text))
                        }
                    }
                }
                if pairs.isEmpty {
                    for (key, val) in rawAttrs.prefix(4) {
                        pairs.append((key: key, value: String(describing: val)))
                    }
                }

                let coordText = String(format: "%.5f, %.5f", coordinate.latitude, coordinate.longitude)
                onTapInfo(MapTapInfo(
                    title: name,
                    subtitle: "MVT (\(kind)) | \(coordText)",
                    attributes: pairs,
                    coordinate: coordinate
                ))
            } else {
                let coordText = String(format: "Lat %.5f, Lon %.5f", coordinate.latitude, coordinate.longitude)
                onTapInfo(MapTapInfo(
                    title: "Koordinat Peta",
                    subtitle: coordText,
                    attributes: [],
                    coordinate: coordinate
                ))
            }
        }

        public func mapView(_ mapView: MLNMapView, didFinishLoading style: MLNStyle) {
            print("MapLibre iOS PMTiles style loaded")
        }
    }
}
