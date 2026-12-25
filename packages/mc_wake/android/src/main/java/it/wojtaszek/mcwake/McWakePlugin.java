package it.wojtaszek.mcwake;

import android.content.Context;
import android.os.PowerManager;

import androidx.annotation.NonNull;

import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;

/** Holds one partial wake lock, never without a timeout. */
public class McWakePlugin implements FlutterPlugin, MethodChannel.MethodCallHandler {
    private static final long LONGEST_MS = 3 * 60 * 1000;

    private MethodChannel channel;
    private PowerManager.WakeLock lock;

    @Override
    public void onAttachedToEngine(@NonNull FlutterPluginBinding binding) {
        PowerManager power = (PowerManager) binding.getApplicationContext().getSystemService(Context.POWER_SERVICE);
        lock = power.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "mcapp:answer");
        // One release ends it, and a new acquire replaces the timeout.
        lock.setReferenceCounted(false);
        channel = new MethodChannel(binding.getBinaryMessenger(), "it.wojtaszek/mc_wake");
        channel.setMethodCallHandler(this);
    }

    @Override
    public void onMethodCall(@NonNull MethodCall call, @NonNull MethodChannel.Result result) {
        if (!call.method.equals("hold")) {
            result.notImplemented();
            return;
        }
        long ms = call.arguments instanceof Number ? ((Number) call.arguments).longValue() : 0;
        try {
            if (ms > 0) {
                lock.acquire(Math.min(ms, LONGEST_MS));
            } else {
                release();
            }
            result.success(ms > 0);
        } catch (SecurityException e) {
            // The app does not declare WAKE_LOCK.
            result.success(false);
        }
    }

    private void release() {
        if (lock.isHeld()) lock.release();
    }

    /** The service ended: nothing waits for an answer any more. */
    @Override
    public void onDetachedFromEngine(@NonNull FlutterPluginBinding binding) {
        channel.setMethodCallHandler(null);
        release();
    }
}
