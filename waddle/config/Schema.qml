import Quickshell.Io

// Every setting and its default. The JSON file, the settings app, reset and import/export all follow this file.
JsonAdapter {
    property int version: 1

    property JsonObject appearance: JsonObject {
        property string mode: "light"            // dark | light
        property string source: "wallpaper"     // wallpaper | preset | custom
        property string preset: "rainy"
        property string accent: "#b79cf0"
        property real tint: 2.5
        property real opacity: 1
        property real cardOpacity: 0
        property bool blur: false
        property int blurSize: 8
        property int blurPasses: 2
        property int radius: 0
        property int gaps: 10
        property bool outline: true
        property real scale: 1.0
        property string fontUi: "JetBrainsMono Nerd Font"
        property string fontDisplay: "Bebas Neue"
        property string fontMono: "JetBrainsMono Nerd Font"
        property bool penguin: false
        property string tuxStyle: "classic"     // classic | line
        property bool schedule: false           // light by day, dark by night
        property string dayFrom: "07:30"
        property string nightFrom: "18:30"
        property var ownDark: ({})              // your own colours: { bg, card, accent, accent2, text, … }
        property var ownLight: ({})
    }
    // Everything customise mode makes. One style per surface or part, only with what differs; see Skin.qml
    property JsonObject skins: JsonObject {
        property var styles: ({"all": {"border": 0, "sheen": 1.2}, "bar/controls": {"border": 0, "opacity": 1, "sheen": 0}, "bar/tux": {"border": 1, "colors": {"accent": "#a8442a", "accent2": "#3d6b5e", "bg": "#f4eee0", "text": "#2d2a26"}, "opacity": 0.97, "pattern": "grain", "patternAmount": 0.25, "patternMove": false, "radius": 6, "sheen": 0}, "controls": {"entrance": "slide", "place": "right"}, "controls/sliders": {"corners": {"sliderThick": 7}}, "controls/tiles/bluetooth": {"corners": {"tile": 3}}, "controls/tiles/caffeine": {"corners": {"tile": 3}}, "controls/tiles/dark": {"corners": {"tile": 3}}, "controls/tiles/dnd": {"corners": {"tile": 3}}, "controls/tiles/mic": {"corners": {"tile": 3}}, "controls/tiles/night": {"corners": {"sliderThick": 11, "tile": 3}, "kinds": {"bigSlider": {"edge": 0}}}, "controls/tiles/power": {"corners": {"tile": 3}}, "controls/tiles/wifi": {"corners": {"tile": 3}}})
    }
    // What is on the panels and in which order
    property JsonObject parts: JsonObject {
        property var controls: ["me", "tiles", "shortcuts", "sliders", "music"]
        property var tiles: ["wifi", "bluetooth", "power", "dnd", "night", "dark", "caffeine", "mic"]
        property var shortcuts: ["dash", "lyrics", "focus", "game", "party", "draw", "ocr", "arcade"]
        property var head: ["customise", "shot", "settings", "lock", "session"]
        property var calendar: ["clock", "month", "plans"]
        property var media: ["song", "seek", "players"]
        property var session: ["lock", "suspend", "logout", "reboot", "shutdown"]
        property var dashHome: ["hello", "music", "weather", "todo", "system", "focus", "fun"]
        property var dashTabs: ["home", "notes", "time", "weather", "system", "usage", "trophies"]
        property var dashFun: ["lyrics", "arcade", "draw", "ocr", "saver", "party", "focus", "game", "looks", "widgets"]
        property var sizes: ({})                // "controls/clock": 0.5 is half the width
        property int tileColumns: 2
        property string tileStyle: "row"        // row | tall | icon
        property int tileHeight: 58
        property int gap: 12
        property int inset: 15
    }
    // One radius per kind of element. -1 follows appearance.radius, 999 is fully round.
    property JsonObject corners: JsonObject {
        property int bar: -1
        property int barItem: -1
        property int gauge: -1
        property int island: -1
        property int workspace: -1
        property int workspaceDot: -1
        property int special: -1
        property int battery: -1
        property int privacy: -1
        property int trayIcon: -1
        property int barArt: -1
        property int tooltip: -1
        property int dock: -1
        property int widget: -1
        property int dash: -1
        property int arcade: -1
        property int dockDot: -1
        property int dockMenu: -1
        property int panel: -1
        property int launcher: -1
        property int controls: -1
        property int notifications: -1
        property int calendar: -1
        property int media: -1
        property int wallpaper: -1
        property int keys: -1
        property int welcome: -1
        property int menu: -1
        property int button: -1
        property int iconButton: -1
        property int playButton: -1
        property int toggle: -1
        property int toggleKnob: -1
        property int slider: -1
        property int sliderKnob: -1
        property int sliderThick: -1
        property int segments: -1
        property int field: -1
        property int tile: -1
        property int tileArrow: -1
        property int card: -1
        property int row: -1
        property int scrollbar: -1
        property int chip: -1
        property int selection: -1
        property int glyph: -1
        property int emoji: -1
        property int letterIcon: -1
        property int keycap: -1
        property int day: -1
        property int popup: -1
        property int notifCard: -1
        property int notifPicture: -1
        property int osd: -1
        property int osdBar: -1
        property int albumArt: -1
        property int wallThumb: -1
        property int swatch: -1
        property int marks: -1
        property int window: 0
        property int workspaceTile: -1
        property int windowPreview: -1
        property int overviewSearch: -1
        property int sessionTile: -1
        property int shotBar: -1
        property int lockField: -1
        property int lockMedia: -1
        property int dialog: -1
        property int dialogIcon: -1
    }
    property JsonObject motion: JsonObject {
        property string level: "full"           // full | reduced | off
        property string style: "bouncy"         // bouncy | smooth | snappy | gentle
        property string entrance: "pop"         // pop | slide | unfold | fade
        property real speed: 1.0
        property bool stagger: true
    }
    property JsonObject bar: JsonObject {
        property string position: "top"         // top | bottom
        property string layout: "docked"       // islands | floating | docked
        property int height: 29
        property bool autohide: false
        property string screens: "all"          // all | first
        property var left: ["tux", "dash", "workspaces", "title"]
        property var center: ["clock", "media", "lyrics"]
        property var right: ["weather", "timer", "privacy", "tray", "resources", "layout", "network", "bluetooth", "volume", "battery", "notifications", "brightness", "controls"]
        property bool labels: false
        property bool tooltips: true
        property string workspaceStyle: "numbers" // dots | numbers | icons
        property int workspaceCount: 5
        property bool workspaceScroll: true
        property int titleWidth: 280
        property int mediaWidth: 180
        property bool batteryPercent: true
        property int resourceInterval: 4
        property bool resourceTemp: false
        property bool layoutAlways: false
    }
    // Hyprland's own windows
    property JsonObject windows: JsonObject {
        property string open: "jelly"           // jelly | glide | slide | zoom | fade | none | keep
        property string workspaces: "slidefade" // slide | slidevert | slidefade | fade | none | keep
        property real speed: 1
        property string border: "spin"          // solid | blend | spin
        property real spinTime: 8               // seconds for one turn
        property string shadow: "glow"          // off | soft | glow
        property bool dim: false
        property real dimAmount: 0.15
        property real seeThrough: 1             // the windows you are not using
    }
    // The living island in the middle of the bar
    property JsonObject island: JsonObject {
        property bool enabled: true
        property string style: "black"          // black | glass
        property bool hover: true
        property bool notifications: true
        property bool osd: true
        property bool charging: true
        property bool song: true
        property bool lyrics: true
        property bool bars: true
    }
    property JsonObject dock: JsonObject {
        property bool enabled: false
        property bool autohide: true
        property int iconSize: 44
        property bool magnify: true
        property real magnifyScale: 1.35
        property bool showRunning: true
        property bool launcherButton: true
        property string screens: "all"
        property string position: "auto"       // auto (opposite the bar) | top | bottom
        property int edgeGap: 10
        property int spacing: 6
        property bool dots: true
        property int hideDelay: 450
        property var pinned: ["kitty", "org.kde.dolphin", "firefox"]
    }
    property JsonObject launcher: JsonObject {
        property int width: 620
        property int maxResults: 40
        property int visibleRows: 7
        property bool frecency: true
        property bool descriptions: true
        property bool inlineCalc: true
        property string position: "center"      // center | bar
        property string terminal: "kitty"
        property string search: "https://duckduckgo.com/?q=%s"
        property string files: "~"              // where the "~" mode looks
        property bool clipboardHistory: true
        property int clipboardItems: 200
    }
    property JsonObject notifications: JsonObject {
        property string position: "top-right"   // top-left | top-center | top-right | bottom-left | bottom-center | bottom-right
        property int timeout: 6
        property int maxPopups: 4
        property int width: 380
        property bool group: true
        property bool progress: true
        property bool keepHistory: true
        property int historySize: 60
        property bool criticalStay: true
        property bool criticalBypass: true
        property bool hideInFullscreen: true
        property var muted: []
    }
    // Things that live on the desktop itself. x and y are 0 to 1 of the free space, so they fit any screen.
    property JsonObject widgets: JsonObject {
        property bool enabled: true
        property real opacity: 0.55
        property bool menu: true                // right-click menu on the empty desktop
        property var items: [{"s": 0, "t": "clock", "x": 0.05, "y": 0.16, "z": 1}, {"s": 0, "t": "music", "x": 0.055, "y": 0.531, "z": 1}, {"s": 0, "t": "lyrics", "x": 0.282, "y": 0.368, "z": 1}]
    }
    property JsonObject pet: JsonObject {
        property bool enabled: false
        property string where: "desktop"        // desktop | over (on top of windows)
        property int size: 78
        property bool talk: true
        property bool dance: true
        property real energy: 1.0
    }
    property JsonObject effects: JsonObject {
        property string sky: "off"             // off | auto | weather | rain | snow | stars | fireflies | petals | bubbles
        property real amount: 1.0
        property bool glow: true                // screen edges pulse with the music
        property bool roundScreen: false
        property int roundSize: 22
        property string hotTL: ""
        property string hotTR: ""
        property string hotBL: ""
        property string hotBR: ""
        property string saver: "tux"            // tux | warp | matrix | clock
        property int saverMinutes: 5
    }
    property JsonObject weather: JsonObject {
        property string city: ""                // empty: nothing is looked up
        property bool fahrenheit: false
    }
    property JsonObject lyrics: JsonObject {
        property bool online: false             // sends title and artist to lrclib.net
        property real offset: 0
        property int size: 26
    }
    property JsonObject timers: JsonObject {
        property int work: 25
        property int rest: 5
        property int longRest: 15
        property int rounds: 4
        property bool autoNext: true
        property bool focusMode: true
        property bool sound: true
    }
    property JsonObject extras: JsonObject {
        property bool screenTime: true
        property bool trophies: true
        property bool sounds: false
        property int soundVolume: 50
        property var radial: ["overview", "shot", "lyrics", "music", "dash", "arcade", "wallpaper", "session"]
        property var cities: ["America/New_York", "Europe/London", "Asia/Tokyo"]
    }
    property JsonObject osd: JsonObject {
        property bool enabled: true
        property string position: "bottom"      // top | bottom | left | right
        property real timeout: 1.6
        property bool volume: true
        property bool brightness: true
        property bool locks: true
        property bool layout: true
    }
    property JsonObject clock: JsonObject {
        property bool use24h: true
        property bool seconds: false
        property bool showDate: true
        property string dateFormat: "ddd d MMM"
        property int firstDay: 1                // 0 Sunday, 1 Monday, 6 Saturday
        property bool weekNumbers: true
    }
    property JsonObject audio: JsonObject {
        property int step: 5
        property bool overdrive: false
        property bool visualizer: true
    }
    property JsonObject wallpaper: JsonObject {
        property bool manage: true
        property string path: ""
        property string folder: "~/Pictures/Wallpapers"
        property string picker: "carousel"      // carousel | grid
        property string transition: "splash"    // splash | fade | slide | none
        property int duration: 900
        property var perScreen: ({})
        property int slideshow: 0               // minutes, 0 is off
        property bool parallax: true            // slides a little when you change workspace
        property bool drift: true               // slow zoom all the time
    }
    property JsonObject night: JsonObject {
        property int temperature: 4200
        property bool schedule: false
        property string from: "20:30"
        property string to: "07:00"
    }
    property JsonObject idle: JsonObject {
        property bool enabled: true
        property int lockMinutes: 10
        property int screenOffMinutes: 12
        property int suspendMinutes: 0
        property bool lockOnSleep: true
        property bool onlyOnBattery: false
    }
    property JsonObject lock: JsonObject {
        property string style: "poster"         // poster | centre | plain
        property string effect: "auto"          // auto | snow | rain | stars | off
        property bool showWeather: true
        property bool blur: true
        property bool showMedia: true
        property bool showBattery: true
        property bool showNotifications: true
        property string greeting: "Welcome back"
    }
    // The screen where you log in after switching on. login/sync copies this for the greeter to read.
    property JsonObject login: JsonObject {
        property string layout: "poster"        // poster | centre | side
        property string mode: "follow"          // follow | dark | light
        property string effect: "auto"          // auto (by season) | rain | snow | stars | off
        property bool intro: true               // the boot logo flies into place
        property bool cover: true               // only the clock until you press a key
        property bool drift: true               // the wallpaper moves slowly
        property bool parallax: true            // layers follow the pointer a little
        property bool shapes: true              // password dots in different shapes
        property int dim: 25
        property int blur: 60
        property string greeting: ""
        property bool showWifi: true
        property bool showBattery: true
        property bool showBrightness: true
        property bool showKeyboard: true
        property bool showPower: true
        property int screenOff: 5
        property string layouts: "us"
        property string avatar: ""
    }
    property JsonObject screenshot: JsonObject {
        property string folder: "~/Pictures/Screenshots"
        property bool copy: true
        property bool save: true
        property bool cursor: false
        property bool notify: true
        property string editor: "swappy -f"
    }
    property JsonObject system: JsonObject {
        property bool polkit: true
        property bool manageHyprland: true
        property bool hyprBorders: true
        property int hyprBorder: 2
        property bool keepWarm: false
        property bool confirmPower: true
        property int lowBattery: 15
        property string iconTheme: "Papirus-Dark"
        property string terminal: "follow"      // kitty colours: follow | dark | off
        property string colorHook: ""
    }
}
