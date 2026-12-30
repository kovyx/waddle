pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Weather from open-meteo.com. Nothing is asked until you type a city.
Singleton {
    id: root
    readonly property var o: Config.o.weather
    readonly property bool on: o.city.trim() !== ""
    property bool loading: false
    property string error: ""
    property var data: null
    property string place: ""
    readonly property var now: data?.current ?? null
    readonly property bool ready: on && !!now
    readonly property string unit: o.fahrenheit ? "°F" : "°C"
    function deg(v: real): string { return Math.round(o.fahrenheit ? v * 9 / 5 + 32 : v) + "°"; }
    readonly property string temp: ready ? deg(now.temperature_2m) : "--"
    readonly property string icon: ready ? iconFor(now.weather_code, now.is_day) : "cloud_off"
    readonly property string text: ready ? textFor(now.weather_code) : on ? error || "Looking it up" : "No city yet"
    // what the desktop effect shows for it
    readonly property string sky: { const c = now?.weather_code ?? 0; return !ready ? "off" : c >= 71 && c <= 77 || c === 85 || c === 86 ? "snow" : c >= 51 ? "rain" : now.is_day ? "off" : "stars"; }
    readonly property var days: { const d = data?.daily; return d ? d.time.map((t, i) => ({ date: new Date(t + "T12:00"), code: d.weather_code[i], hi: d.temperature_2m_max[i], lo: d.temperature_2m_min[i], rain: d.precipitation_probability_max[i] ?? 0, up: d.sunrise[i], down: d.sunset[i] })) : []; }
    readonly property var hours: {
        const h = data?.hourly; if (!h) return [];
        const from = Math.max(0, h.time.findIndex(t => t >= (now?.time ?? "").slice(0, 13)));
        return h.time.slice(from, from + 24).map((t, i) => ({ at: t.slice(11, 16), temp: h.temperature_2m[from + i], rain: h.precipitation_probability[from + i] ?? 0, code: h.weather_code[from + i], day: h.is_day[from + i] }));
    }
    function iconFor(c: int, day: int): string { return c === 0 ? (day ? "clear_day" : "bedtime") : c <= 2 ? (day ? "partly_cloudy_day" : "partly_cloudy_night") : c === 3 ? "cloud" : c <= 48 ? "foggy" : c <= 57 ? "rainy_light" : c <= 67 ? "rainy" : c <= 77 ? "weather_snowy" : c <= 82 ? "rainy_heavy" : c <= 86 ? "snowing_heavy" : "thunderstorm"; }
    function textFor(c: int): string { return c === 0 ? "Clear" : c <= 2 ? "Some clouds" : c === 3 ? "Cloudy" : c <= 48 ? "Foggy" : c <= 57 ? "Drizzle" : c <= 67 ? "Rain" : c <= 77 ? "Snow" : c <= 82 ? "Showers" : c <= 86 ? "Snow showers" : "Thunderstorm"; }

    function get(url: string, ok: var): void {
        const x = new XMLHttpRequest();
        x.onreadystatechange = () => {
            if (x.readyState !== XMLHttpRequest.DONE) return;
            loading = false;
            let j = null; try { j = JSON.parse(x.responseText); } catch (e) {}
            if (x.status === 200 && j) { error = ""; ok(j); } else error = "No answer from the weather service";
        };
        loading = true; x.open("GET", url); x.send();
    }
    function refresh(): void {
        const city = o.city.trim();
        if (!city) return;
        get("https://geocoding-api.open-meteo.com/v1/search?count=1&name=" + encodeURIComponent(city), g => {
            const p = g.results?.[0];
            if (!p) { error = "No place called " + city; return; }
            get(`https://api.open-meteo.com/v1/forecast?latitude=${p.latitude}&longitude=${p.longitude}&timezone=auto&forecast_days=7&current=temperature_2m,apparent_temperature,relative_humidity_2m,wind_speed_10m,weather_code,is_day&hourly=temperature_2m,precipitation_probability,weather_code,is_day&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max,sunrise,sunset`, d => { data = d; place = p.name; });
        });
    }
    readonly property string city: o.city
    onCityChanged: { data = null; error = ""; later.restart(); }
    Timer { id: later; interval: 900; onTriggered: root.refresh() }
    Timer { interval: 30 * 60000; repeat: true; running: root.on; triggeredOnStart: true; onTriggered: root.refresh() }
}
