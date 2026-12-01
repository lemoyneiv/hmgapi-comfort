#!/system/bin/sh
# NEMESIS preinstall check for Comfort & Startup (adaptive: HMG-API or standalone NEMESIS).
[ -f mod/id ] && [ -f mod/package.zip ] && [ -f app/Comfort.apk ] || {
    echo "Comfort: incomplete package (missing mod/package.zip or app/Comfort.apk)"
    exit 1
}
exit 0
