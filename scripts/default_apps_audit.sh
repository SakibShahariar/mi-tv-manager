for p in com.amazon.amazonvideo.livingroom com.google.android.play.games com.google.android.videos com.xiaomi.mimusic2 com.mitv.gallery com.mitv.videoplayer com.xiaomi.mitv.mediaexplorer com.google.android.youtube.tvmusic com.xiaomi.statistic com.netflix.ninja com.mstar.netflixobserver org.chromium.webview_shell com.android.htmlviewer com.xm.webcontent com.xiaomi.floatingframe com.google.android.feedback com.google.android.tv.bugreportsender com.xiaomo.tv.milegal mitv.dream com.android.dreams.basic android.autoinstalls.config.xiaomi.amelie com.mediatek.twoworlds.test.fapi com.google.android.speech.pumpkin com.mitv.tvhome.michannel; do
    path=$(pm path $p)
    if [ -z "$path" ]; then
        echo "--- $p NOT INSTALLED"
    else
        apk=$(echo $path | sed 's/package://' | head -n 1)
        echo "--- $p pid=$(pidof $p)"
        ls -lh "$apk" 2>&1
        dumpsys package $p 2>/dev/null | grep -m1 "versionCode="
    fi
done
