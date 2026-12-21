var THRESHOLDS = [20, 10, 5];
var RESET_HYSTERESIS = 3;

function createState() {
    return {
        notified: {},
        lastDischarging: false
    };
}

function normalizePercent(raw) {
    if (typeof raw !== "number" || !isFinite(raw)) return -1;
    var pct = raw <= 1.0 && raw > 0 ? raw * 100 : raw;
    return Math.max(0, Math.min(100, Math.round(pct)));
}

function evaluate(state, percentage, discharging) {
    var next = {
        notified: Object.assign({}, state && state.notified ? state.notified : {}),
        lastDischarging: !!discharging
    };

    var pct = normalizePercent(percentage);
    if (pct < 0) return { state: next, alert: null };

    if (!discharging) {
        // Reset thresholds that have been charged past with hysteresis so unplugging after recharge notifies cleanly.
        for (var i = 0; i < THRESHOLDS.length; i++) {
            var th = THRESHOLDS[i];
            if (pct >= th + RESET_HYSTERESIS) {
                delete next.notified[th];
            }
        }
        return { state: next, alert: null };
    }

    // Also clear any threshold well above current reading only if battery recovered (e.g. hot-swapped secondary battery).
    for (var j = 0; j < THRESHOLDS.length; j++) {
        var t = THRESHOLDS[j];
        if (pct >= t + RESET_HYSTERESIS) {
            delete next.notified[t];
        }
    }

    // Find the lowest (most severe) threshold currently crossed.
    var severeCrossed = null;
    for (var k = 0; k < THRESHOLDS.length; k++) {
        var level = THRESHOLDS[k];
        if (pct <= level) {
            severeCrossed = level;
        }
    }

    if (severeCrossed === null) {
        return { state: next, alert: null };
    }

    // Mark all higher crossed thresholds as consumed so skipping 25% -> 8% emits only the 10% alert.
    var alreadyNotified = !!next.notified[severeCrossed];
    for (var m = 0; m < THRESHOLDS.length; m++) {
        if (THRESHOLDS[m] >= severeCrossed) {
            next.notified[THRESHOLDS[m]] = true;
        }
    }

    if (alreadyNotified) {
        return { state: next, alert: null };
    }

    if (severeCrossed <= 5) {
        return {
            state: next,
            alert: {
                level: 5,
                severity: "critical",
                critical: true,
                summary: "Critical Battery (" + pct + "%)",
                body: "Plug in your charger immediately to avoid losing unsaved work."
            }
        };
    }

    if (severeCrossed <= 10) {
        return {
            state: next,
            alert: {
                level: 10,
                severity: "warning",
                critical: false,
                summary: "Very Low Battery (" + pct + "%)",
                body: "Battery is running very low. Connect a charger soon."
            }
        };
    }

    return {
        state: next,
        alert: {
            level: 20,
            severity: "warning",
            critical: false,
            summary: "Low Battery (" + pct + "%)",
            body: "Battery level is below 20%."
        }
    };
}
