package de.tmz.sman42.gc_wizard.nightly;

import android.content.Context;
import android.location.Location;
import android.location.LocationManager;
import android.os.Handler;
import android.os.Looper;
import android.os.SystemClock;

import androidx.annotation.NonNull;

import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;

/** Replaces the GPS location of the device by a mock location until it is stopped. */
class MockLocationHandler implements MethodChannel.MethodCallHandler {
    private static final String PROVIDER = LocationManager.GPS_PROVIDER;
    private static final long UPDATE_INTERVAL_MS = 1000;
    private static final int POWER_LOW = 1;
    private static final int ACCURACY_FINE = 1;

    private final LocationManager locationManager;
    private final Handler handler = new Handler(Looper.getMainLooper());
    private final Runnable repeatedUpdate = new Runnable() {
        @Override
        public void run() {
            try {
                sendLocation();
                handler.postDelayed(this, UPDATE_INTERVAL_MS);
            } catch (SecurityException | IllegalArgumentException e) {
                // e.g. the app was deselected as mock location app in the meantime
                stop();
            }
        }
    };

    private boolean isActive = false;
    private double latitude;
    private double longitude;
    private double altitude;

    MockLocationHandler(Context context) {
        locationManager = (LocationManager) context.getSystemService(Context.LOCATION_SERVICE);
    }

    @Override
    public void onMethodCall(@NonNull MethodCall call, @NonNull MethodChannel.Result result) {
        switch (call.method) {
            case "start":
                start(call, result);
                break;
            case "stop":
                stop();
                result.success(null);
                break;
            default:
                result.notImplemented();
        }
    }

    private void start(MethodCall call, MethodChannel.Result result) {
        final Double newLatitude = call.argument("latitude");
        final Double newLongitude = call.argument("longitude");
        final Double newAltitude = call.argument("altitude");
        if (newLatitude == null || newLongitude == null) {
            result.error("invalid_location", "Latitude or longitude is missing", null);
            return;
        }

        latitude = newLatitude;
        longitude = newLongitude;
        altitude = newAltitude == null ? 0.0 : newAltitude;

        try {
            if (!isActive) addProvider();
            sendLocation();
        } catch (SecurityException e) {
            stop();
            result.error("not_allowed", e.getMessage(), null);
            return;
        } catch (IllegalArgumentException e) {
            stop();
            result.error("failed", e.getMessage(), null);
            return;
        }

        handler.removeCallbacks(repeatedUpdate);
        handler.postDelayed(repeatedUpdate, UPDATE_INTERVAL_MS);
        result.success(null);
    }

    /** Ends the updates and gives the real GPS back to the device. */
    void stop() {
        handler.removeCallbacks(repeatedUpdate);
        if (isActive) removeProvider();
        isActive = false;
    }

    private void addProvider() {
        removeProvider(); // a remaining one, e.g. after a crash
        locationManager.addTestProvider(
                PROVIDER, false, false, false, false, true, true, true, POWER_LOW, ACCURACY_FINE);
        isActive = true;
        locationManager.setTestProviderEnabled(PROVIDER, true);
    }

    private void removeProvider() {
        try {
            locationManager.removeTestProvider(PROVIDER);
        } catch (SecurityException | IllegalArgumentException e) {
            // not allowed (anymore) or there is no test provider, so there is nothing to remove
        }
    }

    private void sendLocation() {
        final Location location = new Location(PROVIDER);
        location.setLatitude(latitude);
        location.setLongitude(longitude);
        location.setAltitude(altitude);
        location.setAccuracy(5f);
        location.setTime(System.currentTimeMillis());
        location.setElapsedRealtimeNanos(SystemClock.elapsedRealtimeNanos());
        locationManager.setTestProviderLocation(PROVIDER, location);
    }
}
