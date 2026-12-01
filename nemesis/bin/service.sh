#!/system/bin/sh
# NEMESIS background service for Comfort & Startup standalone mode (uid=system).
# Exits immediately with zero overhead when HMG-API manages hmgapi-comfort.
DIR=${0%/*}/..
[ -f "$DIR/standalone/enabled" ] || exit 0
if [ -x "${ROOT:-}/system/bin/hmgapid" ] && [ -d "${ROOT:-}/data/hmgapi/mods/hmgapi-comfort" ]; then
    exit 0
fi
APK=$DIR/app/Comfort.apk
[ -f "$APK" ] || exit 0

if [ -z "$BOOTCLASSPATH" ] && [ -f /init.environ.rc ]; then
    while read _k _n _v; do
        if [ "$_k" = "export" ] && [ "$_n" = "BOOTCLASSPATH" ] && [ -n "$_v" ]; then
            export BOOTCLASSPATH="$_v"
            break
        fi
    done < /init.environ.rc
fi

export CLASSPATH="$APK"
export ANDROID_ROOT=/system
export ANDROID_DATA=/data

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
    /system/bin/app_process /system/bin --nice-name=comfort.welcome \
        dev.lemoyne.comfort.WelcomeDaemon </dev/null >/dev/null 2>&1 &
    child=$!
    wait "$child"
    child=
    [ -f "$DIR/standalone/enabled" ] || exit 0
    sleep 3
done
exit 0
