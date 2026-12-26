package it.wojtaszek.mcwake;

import android.annotation.SuppressLint;
import android.app.AlarmManager;
import android.app.PendingIntent;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.os.Build;
import android.os.PowerManager;
import android.os.SystemClock;

import androidx.annotation.NonNull;

import java.util.concurrent.atomic.AtomicInteger;

import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;

/** Holds one partial wake lock, never without a timeout, and sets one alarm. */
public class McWakePlugin implements FlutterPlugin, MethodChannel.MethodCallHandler {
    private static final long LONGEST_MS = 3 * 60 * 1000;

    /** Awake after an alarm: time to ask the radio and to call "hold". */
    private static final long ALARM_AWAKE_MS = 15 * 1000;

    /**
     * Each engine has an alarm of its own: one that is just being closed must not
     * cancel that of the next.
     */
    private static final AtomicInteger INSTANCES = new AtomicInteger();

    private Context context;
    private MethodChannel channel;
    private PowerManager.WakeLock lock;

    /** A lock of its own: a second acquire would cut the first one's time. */
    private PowerManager.WakeLock alarmLock;
    private AlarmManager alarms;

    /** Set with the first alarm. */
    private PendingIntent alarm;

    /** Not in the manifest: with the process gone there is nobody to wake. */
    private final BroadcastReceiver receiver = new BroadcastReceiver() {
        @Override
        public void onReceive(Context c, Intent i) {
            try {
                alarmLock.acquire(ALARM_AWAKE_MS);
            } catch (SecurityException e) {
                // The app does not declare WAKE_LOCK.
            }
            channel.invokeMethod("alarm", null);
        }
    };

    @Override
    public void onAttachedToEngine(@NonNull FlutterPluginBinding binding) {
        context = binding.getApplicationContext();
        PowerManager power = (PowerManager) context.getSystemService(Context.POWER_SERVICE);
        lock = power.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "mcapp:answer");
        alarmLock = power.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "mcapp:alarm");
        // One release ends it, and a new acquire replaces the timeout.
        lock.setReferenceCounted(false);
        alarmLock.setReferenceCounted(false);
        alarms = (AlarmManager) context.getSystemService(Context.ALARM_SERVICE);
        channel = new MethodChannel(binding.getBinaryMessenger(), "it.wojtaszek/mc_wake");
        channel.setMethodCallHandler(this);
    }

    @Override
    public void onMethodCall(@NonNull MethodCall call, @NonNull MethodChannel.Result result) {
        long ms = call.arguments instanceof Number ? ((Number) call.arguments).longValue() : 0;
        switch (call.method) {
            case "hold":
                try {
                    if (ms > 0) {
                        lock.acquire(Math.min(ms, LONGEST_MS));
                    } else {
                        release(lock);
                    }
                    result.success(ms > 0);
                } catch (SecurityException e) {
                    // The app does not declare WAKE_LOCK.
                    result.success(false);
                }
                break;
            case "alarm":
                if (ms < 0) {
                    if (alarm != null) alarms.cancel(alarm);
                    result.success(false);
                } else {
                    result.success(setAlarm(ms));
                }
                break;
            default:
                result.notImplemented();
        }
    }

    /**
     * Replaces the alarm set before. Android 12 and later let an app without the
     * exact-alarm permission set exact ones only while it is exempt from battery
     * restrictions; the user may take that back at any time, so it is tried.
     */
    @SuppressLint({"MissingPermission", "ScheduleExactAlarm"})
    private boolean setAlarm(long ms) {
        if (alarm == null) register();
        long at = SystemClock.elapsedRealtime() + ms;
        try {
            alarms.setExactAndAllowWhileIdle(AlarmManager.ELAPSED_REALTIME_WAKEUP, at, alarm);
            return true;
        } catch (SecurityException e) {
            alarms.setAndAllowWhileIdle(AlarmManager.ELAPSED_REALTIME_WAKEUP, at, alarm);
            return false;
        }
    }

    @SuppressLint("UnspecifiedRegisterReceiverFlag")
    private void register() {
        String action = context.getPackageName() + ".MC_WAKE_ALARM." + INSTANCES.incrementAndGet();
        IntentFilter filter = new IntentFilter(action);
        if (Build.VERSION.SDK_INT >= 33) {
            context.registerReceiver(receiver, filter, Context.RECEIVER_NOT_EXPORTED);
        } else {
            context.registerReceiver(receiver, filter);
        }
        Intent intent = new Intent(action).setPackage(context.getPackageName())
                .addFlags(Intent.FLAG_RECEIVER_FOREGROUND);
        alarm = PendingIntent.getBroadcast(context, 0, intent,
                PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
    }

    private static void release(PowerManager.WakeLock l) {
        if (l.isHeld()) l.release();
    }

    /** The service ended: nothing waits for an answer any more. */
    @Override
    public void onDetachedFromEngine(@NonNull FlutterPluginBinding binding) {
        channel.setMethodCallHandler(null);
        if (alarm != null) {
            alarms.cancel(alarm);
            context.unregisterReceiver(receiver);
            alarm = null;
        }
        release(lock);
        release(alarmLock);
    }
}
