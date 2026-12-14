# dmgbuild evaluates settings relative to app/ (see package-dmg.sh).
format = "UDZO"
filesystem = "HFS+"
files = ["dist/ScrollTune.app"]
symlinks = {"Applications": "/Applications"}
icon = "dist/ScrollTune.app/Contents/Resources/ScrollTune.icns"
background = ".build/installer/install.png"
window_rect = ((150, 140), (680, 440))
default_view = "icon-view"
icon_locations = {"ScrollTune.app": (170, 214), "Applications": (510, 214)}
icon_size = 112
text_size = 14
show_status_bar = False
show_tab_view = False
show_toolbar = False
show_pathbar = False
show_sidebar = False
arrange_by = None
