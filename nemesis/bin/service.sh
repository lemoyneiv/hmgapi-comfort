#!/system/bin/sh
# NEMESIS background service for Comfort & Startup standalone mode (uid=root).
# Exits immediately with zero overhead when HMG-API manages hmgapi-comfort.
umask 022
DIR=$(cd "${0%/*}/.." && pwd)
[ -f "$DIR/standalone/enabled" ] || exit 0
if [ -x "${ROOT:-}/system/bin/hmgapid" ] && [ -d "${ROOT:-}/data/hmgapi/mods/hmgapi-comfort" ]; then
    exit 0
fi
APK=$DIR/app/Comfort.apk
[ -f "$APK" ] || exit 0

if [ -z "$BOOTCLASSPATH" ] && [ -f "${ROOT:-}/init.environ.rc" ]; then
    while read _k _n _v; do
        if [ "$_k" = "export" ] && [ "$_n" = "BOOTCLASSPATH" ] && [ -n "$_v" ]; then
            export BOOTCLASSPATH="$_v"
            break
        fi
    done < "${ROOT:-}/init.environ.rc"
fi

RUN_DIR=$DIR/run
mkdir -p "$RUN_DIR/dalvik-cache" "$DIR/state"
chmod 0700 "$RUN_DIR" "$RUN_DIR/dalvik-cache"
chmod 0755 "$DIR/state"

export CLASSPATH="$APK"
export ANDROID_ROOT=${ANDROID_ROOT:-/system}
export ANDROID_DATA="$RUN_DIR"
APP_PROCESS=${COMFORT_APP_PROCESS:-/system/bin/app_process}

child=
stop_child() {
    [ -n "$child" ] && kill "$child" >/dev/null 2>&1
    exit 0
}
trap stop_child TERM INT HUP

while [ -f "$DIR/standalone/enabled" ]; do
    if [ -x "${ROOT:-}/system/bin/hmgapid" ] && [ -d "${ROOT:-}/data/hmgapi/mods/hmgapi-comfort" ]; then
        exit 0
    fi
    "$APP_PROCESS" /system/bin --nice-name=comfort.welcome \
        dev.lemoyne.comfort.WelcomeDaemon </dev/null &
    child=$!
    wait "$child"
    child=
    [ -f "$DIR/standalone/enabled" ] || exit 0
    sleep 3
done
exit 0
