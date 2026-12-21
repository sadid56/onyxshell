function computeEffectiveDnd(manualDnd, fullscreenDnd, gamingModeDnd) {
    return !!(manualDnd || fullscreenDnd || gamingModeDnd);
}

function computeEffectiveIdleInhibit(manualCaffeine, gamingModeInhibit) {
    return !!(manualCaffeine || gamingModeInhibit);
}

function shouldRestorePowerProfile(ownedByGaming, previousProfile, currentProfile) {
    if (!ownedByGaming || !previousProfile) return false;
    // Only restore if the system is still in the performance profile that Gaming Mode requested.
    return currentProfile === "performance" && previousProfile !== "performance";
}

function shouldShowNotificationToast(effectiveDnd, isCritical) {
    if (isCritical) return true;
    return !effectiveDnd;
}
