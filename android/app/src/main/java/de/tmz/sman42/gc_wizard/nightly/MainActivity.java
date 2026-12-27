package de.tmz.sman42.gc_wizard.nightly;

import androidx.annotation.NonNull;

import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodChannel;

public class MainActivity extends FlutterActivity {
    // same name as in lib/tools/coords/map_view/logic/mock_location.dart
    private static final String MOCK_LOCATION_CHANNEL = "gc_wizard/mock_location";

    private MockLocationHandler mockLocationHandler;

    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);

        mockLocationHandler = new MockLocationHandler(getApplicationContext());
        new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), MOCK_LOCATION_CHANNEL)
                .setMethodCallHandler(mockLocationHandler);
    }

    @Override
    public void cleanUpFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        if (mockLocationHandler != null) {
            mockLocationHandler.stop();
            mockLocationHandler = null;
        }
        super.cleanUpFlutterEngine(flutterEngine);
    }
}
