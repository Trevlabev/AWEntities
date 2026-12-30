# Install AWEntities: IRREGULAR on Steam Deck

1. Press Steam → Power → Switch to Desktop.
2. Open the AWEntities website in Desktop Mode and download the x86_64 `.flatpak` package. If the download is in your Downloads folder, open that folder in Dolphin.
3. Open the Flatpak package with Discover and choose Install. Select a per-user installation if Discover offers an installation location; do not disable SteamOS read-only mode, run sudo or change system files. Discover may install the supported Freedesktop 25.08 runtime from Flathub on first install; reserve at least 3 GB of free space for installation and downloads.
4. Launch **AWEntities: IRREGULAR** from KDE's Games applications menu. To play in Gaming Mode, open Steam in Desktop Mode, choose Games → Add a Non-Steam Game to My Library, then select AWEntities: IRREGULAR. Return to Gaming Mode.
5. Steam Deck controls are automatically selected on detected Steam Deck hardware, and can be overridden in game settings. For launchers not exposing the hardware, `--steam-deck` explicitly enables the preset. Existing custom control bindings are retained.

The package contains the native game; no Proton required. Installer requires no terminal and doesn't alter system partitions. On first game launch it copies an existing standard native Godot save directory into Flatpak-specific user data only if the latter does not yet exist. Existing native save files remain untouched. If you later switch back to the legacy native package, newer Flatpak saves aren't automatically synced to it; back up your saved cases before moving between editions. The installed game may also be removed through Discover; do not select a data removal option if you intend to preserve saves.

If Discover refuses to open a local bundle, the command-line fallback (not required on supported Discover installations) is `flatpak install --user ~/Downloads/AWEntities-IRREGULAR-0.116.1-x86_64.flatpak`. Use `flatpak run com.greenkappalabs.AWEntities` to start the installed game.

The package is a Linux/Steam Deck-targeted alpha; Steam Deck hardware qualification has not yet been directly performed.
