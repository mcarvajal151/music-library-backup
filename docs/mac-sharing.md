# Sharing the library with a Mac (optional)

The backup scripts work on their own. This guide is for people who also want a second computer (for example a MacBook) to use the same library over the home network.

## Set up sharing

On the Windows PC:

1. Settings, Network and internet: make sure your home network is set to Private.
2. Settings, Network and internet, Advanced network settings, Advanced sharing settings: turn on Network discovery and File and printer sharing for the Private profile.
3. Recommended: create a dedicated account for the Mac. Settings, Accounts, Other users, Add account, "I don't have this person's sign-in information", "Add a user without a Microsoft account". Name it `musicshare` and give it a password. (You can instead use your own Windows sign-in, but a separate account keeps your main password off the Mac.)
4. Right-click the library folder, Properties, Sharing tab, Advanced Sharing. Tick "Share this folder", name it `MusicLibrary`, click Permissions, remove "Everyone", add `musicshare`, and tick Full Control.
5. On the Security tab of the same folder, give `musicshare` Modify permission.
6. Find the PC's name and address: open Command Prompt and type `hostname`, then `ipconfig` (note the IPv4 address, such as 192.168.1.20).
7. In your router settings, reserve that IP address for the PC so it never changes (look for "DHCP reservation").
8. Settings, System, Power: set sleep to Never while plugged in, otherwise the share disappears when the PC sleeps.

On the MacBook:

1. In Finder press Cmd+K (Go, Connect to Server). Type `smb://192.168.1.20/MusicLibrary` (use your PC's address or name) and click Connect.
2. Choose Registered User, enter `musicshare` and its password, and tick "Remember this password in my keychain".
3. The library appears under Locations as `MusicLibrary` (path `/Volumes/MusicLibrary`).
4. To reconnect automatically after restarts: System Settings, General, Login Items, click +, and add the mounted `MusicLibrary` share.
5. Stop macOS from scattering `.DS_Store` files into the library. In Terminal run once: `defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true`, then log out and in.
6. In Ableton Live: Settings, Library, Places, add `/Volumes/MusicLibrary`. In your DJ software, add the same folder.
7. For studio sessions, use a wired connection (USB-C to Ethernet adapter). Wi-Fi works for browsing and light use but can stutter on big projects.

Important: keep Ableton project files and DJ software databases on the Mac's own disk. Only the music and sample library lives on the share. Do not open the share from outside your home (no port forwarding).

Path tip: the same song is `D:\MusicLibrary\...` on Windows and `/Volumes/MusicLibrary/...` on the Mac. Use Ableton's "Collect All and Save" and your DJ software's relocate/missing-files tool the first time a project or crate opens on the other computer.