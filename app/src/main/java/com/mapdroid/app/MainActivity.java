package com.mapdroid.app;

import android.graphics.PointF;
import android.graphics.RectF;
import android.os.Bundle;
import android.widget.Toast;
import androidx.annotation.NonNull;
import androidx.appcompat.app.AppCompatActivity;
import com.google.android.material.floatingactionbutton.FloatingActionButton;
import java.util.List;
import java.util.Locale;
import org.maplibre.android.MapLibre;
import org.maplibre.android.camera.CameraPosition;
import org.maplibre.android.camera.CameraUpdateFactory;
import org.maplibre.android.geometry.LatLng;
import org.maplibre.android.maps.MapLibreMap;
import org.maplibre.android.maps.MapView;
import org.maplibre.android.maps.OnMapReadyCallback;
import org.maplibre.android.maps.Style;
import org.maplibre.geojson.Feature;

public class MainActivity extends AppCompatActivity implements OnMapReadyCallback {

    private MapView mapView;
    private MapLibreMap maplibreMap;

    private static final String STYLE_URL = "https://faidilzahpar.github.io/mvt-server/style.json";
    private static final LatLng SUKASARI_CENTER = new LatLng(-6.861, 107.586);
    private static final double INITIAL_ZOOM = 13.5;

    private static final String[] MVT_LAYERS = new String[] {
            "mvt-pois-circle",
            "mvt-places-circle",
            "mvt-buildings-fill",
            "mvt-roads-line",
            "mvt-boundaries-line",
            "mvt-water-fill",
            "mvt-water-line",
            "mvt-landuse-fill"
    };

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        MapLibre.getInstance(this);
        setContentView(R.layout.activity_main);

        mapView = findViewById(R.id.mapView);
        mapView.onCreate(savedInstanceState);
        mapView.getMapAsync(this);

        FloatingActionButton fabZoomIn = findViewById(R.id.fabZoomIn);
        FloatingActionButton fabZoomOut = findViewById(R.id.fabZoomOut);
        FloatingActionButton fabReset = findViewById(R.id.fabReset);

        fabZoomIn.setOnClickListener(v -> {
            if (maplibreMap != null) {
                maplibreMap.animateCamera(CameraUpdateFactory.zoomIn());
            }
        });

        fabZoomOut.setOnClickListener(v -> {
            if (maplibreMap != null) {
                maplibreMap.animateCamera(CameraUpdateFactory.zoomOut());
            }
        });

        fabReset.setOnClickListener(v -> {
            if (maplibreMap != null) {
                CameraPosition position = new CameraPosition.Builder()
                        .target(SUKASARI_CENTER)
                        .zoom(INITIAL_ZOOM)
                        .build();
                maplibreMap.animateCamera(CameraUpdateFactory.newCameraPosition(position));
                Toast.makeText(this, "Kembali ke Kecamatan Sukasari (PMTiles MVT)", Toast.LENGTH_SHORT).show();
            }
        });
    }

    @Override
    public void onMapReady(@NonNull MapLibreMap map) {
        this.maplibreMap = map;
        map.setStyle(STYLE_URL, new Style.OnStyleLoaded() {
            @Override
            public void onStyleLoaded(@NonNull Style style) {
                CameraPosition initialPosition = new CameraPosition.Builder()
                        .target(SUKASARI_CENTER)
                        .zoom(INITIAL_ZOOM)
                        .build();
                map.setCameraPosition(initialPosition);

                map.addOnMapClickListener(point -> {
                    PointF screenPoint = map.getProjection().toScreenLocation(point);
                    RectF hitBox = new RectF(
                            screenPoint.x - 24f,
                            screenPoint.y - 24f,
                            screenPoint.x + 24f,
                            screenPoint.y + 24f
                    );
                    List<Feature> features = map.queryRenderedFeatures(hitBox, MVT_LAYERS);

                    if (!features.isEmpty()) {
                        Feature top = features.get(0);
                        String name = safeStringProperty(top, "name");
                        if (name == null) name = safeStringProperty(top, "name:id");
                        String kind = safeStringProperty(top, "kind");

                        String label;
                        if (name != null && kind != null) {
                            label = String.format(Locale.US, "%s (%s)", name, kind);
                        } else if (name != null) {
                            label = name;
                        } else if (kind != null) {
                            label = String.format(Locale.US, "Fitur MVT: %s", kind);
                        } else {
                            label = String.format(Locale.US, "Fitur MVT (%.5f, %.5f)", point.getLatitude(), point.getLongitude());
                        }
                        Toast.makeText(MainActivity.this, label, Toast.LENGTH_SHORT).show();
                    } else {
                        Toast.makeText(
                                MainActivity.this,
                                String.format(Locale.US, "Koordinat: Lat %.5f, Lon %.5f", point.getLatitude(), point.getLongitude()),
                                Toast.LENGTH_SHORT
                        ).show();
                    }
                    return true;
                });
            }
        });
    }

    private String safeStringProperty(Feature feature, String key) {
        try {
            if (feature.hasProperty(key)) {
                String value = feature.getStringProperty(key);
                if (value != null && !value.trim().isEmpty()) {
                    return value.trim();
                }
            }
        } catch (Exception ignored) {
            // Skip non-string property values cleanly.
        }
        return null;
    }

    @Override
    protected void onStart() {
        super.onStart();
        mapView.onStart();
    }

    @Override
    protected void onResume() {
        super.onResume();
        mapView.onResume();
    }

    @Override
    protected void onPause() {
        super.onPause();
        mapView.onPause();
    }

    @Override
    protected void onStop() {
        super.onStop();
        mapView.onStop();
    }

    @Override
    protected void onSaveInstanceState(@NonNull Bundle outState) {
        super.onSaveInstanceState(outState);
        mapView.onSaveInstanceState(outState);
    }

    @Override
    public void onLowMemory() {
        super.onLowMemory();
        mapView.onLowMemory();
    }

    @Override
    protected void onDestroy() {
        super.onDestroy();
        mapView.onDestroy();
    }
}
