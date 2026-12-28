import SwiftUI
import CoreLocation
import MapLibre

struct ContentView: View {
    @State private var mapView: MLNMapView? = nil
    @State private var selectedInfo: MapTapInfo? = nil
    @State private var showResetToast: Bool = false

    private let sukasariCenter = CLLocationCoordinate2D(latitude: -6.861, longitude: 107.586)
    private let initialZoom: Double = 13.5

    private let panelDark = Color(red: 0.08, green: 0.10, blue: 0.11)
    private let tealAccent = Color(red: 0.35, green: 0.77, blue: 0.70)
    private let copperAccent = Color(red: 0.91, green: 0.57, blue: 0.32)

    var body: some View {
        ZStack {
            MapLibreView(
                initialCenter: sukasariCenter,
                initialZoom: initialZoom,
                onMapReady: { map in
                    self.mapView = map
                },
                onTapInfo: { info in
                    withAnimation(.easeInOut(duration: 0.2)) {
                        self.selectedInfo = info
                    }
                }
            )
            .ignoresSafeArea()

            if let info = selectedInfo {
                VStack {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(alignment: .top, spacing: 10) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(info.title)
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundColor(tealAccent)
                                Text(info.subtitle)
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(Color.white.opacity(0.75))
                            }

                            Spacer()

                            Button(action: {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    selectedInfo = nil
                                }
                            }) {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 20))
                                    .foregroundColor(Color.white.opacity(0.75))
                            }
                        }

                        if !info.attributes.isEmpty {
                            Divider()
                                .background(Color.white.opacity(0.16))

                            ForEach(Array(info.attributes.enumerated()), id: \.offset) { _, pair in
                                HStack {
                                    Text(pair.key)
                                        .font(.system(size: 12, weight: .regular))
                                        .foregroundColor(Color.white.opacity(0.68))
                                    Spacer()
                                    Text(pair.value)
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundColor(.white)
                                        .lineLimit(1)
                                }
                            }
                        }
                    }
                    .padding(14)
                    .background(panelDark.opacity(0.95))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.white.opacity(0.18), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.35), radius: 10, x: 0, y: 4)
                    .padding(.horizontal, 16)
                    .padding(.top, 52)

                    Spacer()
                }
                .transition(.move(edge: .top).combined(with: .opacity))
            }

            if showResetToast {
                VStack {
                    Spacer()
                    Text("Kembali ke Kecamatan Sukasari (PMTiles MVT)")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(panelDark.opacity(0.92))
                        .cornerRadius(16)
                        .padding(.bottom, 100)
                }
                .transition(.opacity)
            }

            VStack {
                Spacer()
                HStack {
                    Spacer()
                    VStack(spacing: 12) {
                        Button(action: {
                            mapView?.setCenter(sukasariCenter, zoomLevel: initialZoom, animated: true)
                            withAnimation {
                                showResetToast = true
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                withAnimation {
                                    showResetToast = false
                                }
                            }
                        }) {
                            Image(systemName: "location.fill")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(panelDark)
                                .frame(width: 46, height: 46)
                                .background(copperAccent)
                                .clipShape(Circle())
                                .shadow(color: Color.black.opacity(0.35), radius: 4, x: 0, y: 2)
                        }

                        Button(action: {
                            guard let map = mapView else { return }
                            map.setZoomLevel(map.zoomLevel + 1, animated: true)
                        }) {
                            Image(systemName: "plus")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.white)
                                .frame(width: 46, height: 46)
                                .background(panelDark)
                                .overlay(Circle().stroke(Color.white.opacity(0.22), lineWidth: 1))
                                .clipShape(Circle())
                                .shadow(color: Color.black.opacity(0.35), radius: 4, x: 0, y: 2)
                        }

                        Button(action: {
                            guard let map = mapView else { return }
                            map.setZoomLevel(map.zoomLevel - 1, animated: true)
                        }) {
                            Image(systemName: "minus")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.white)
                                .frame(width: 46, height: 46)
                                .background(panelDark)
                                .overlay(Circle().stroke(Color.white.opacity(0.22), lineWidth: 1))
                                .clipShape(Circle())
                                .shadow(color: Color.black.opacity(0.35), radius: 4, x: 0, y: 2)
                        }
                    }
                    .padding(.trailing, 16)
                    .padding(.bottom, 36)
                }
            }
        }
    }
}
