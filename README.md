# soliton-relay-releases

Downloads of Soliton Weighbridge Relay, the app for truck weighbridge stations by
Soliton. It reads the weight indicator, records tickets and prints weighment slips.
This repository holds releases only, no source code.

[Download the newest version](https://github.com/shivekkhurana/soliton-relay-releases/releases/latest)

## Install on Windows

Needs 64-bit Windows 10 or later.

1. Download the file that ends in `windows-amd64.zip`.
2. Right-click it, choose **Extract All**, and pick a folder of your own, such as
   Documents. Do not run the app from inside the zip, or from Program Files: it
   could not update itself there.
3. Open `soliton-weighbridge-relay.exe`. If Windows says that it protected your PC,
   check the file as described below, then choose **More info** and **Run anyway**.

## Install on a Mac

Needs macOS 11 or later, Intel or Apple silicon.

1. Download the file that ends in `macos-universal.zip` and open it.
2. Move **Soliton Weighbridge Relay** to the Applications folder. It cannot update
   itself from the Downloads folder.
3. Open it. macOS does not know the developer, so the first time it asks you to
   allow the app in System Settings › Privacy & Security.

## Updates

The app looks for new versions here by itself. When there is one, the bottom bar
says so, and **Settings › About** has the Update button. Close all open tickets
first. Tickets and settings stay. If a new version does not start, the old one comes
back by itself.

Versions up to 0.0.22 do not update themselves: install a newer one by hand once.

## Check a download

Every release lists the SHA-256 of its files. Compare it with your download:

    certutil -hashfile soliton-weighbridge-relay-X.Y.Z-windows-amd64.zip SHA256
    shasum -a 256 soliton-weighbridge-relay-X.Y.Z-macos-universal.zip

`release.json` holds the same numbers with a signature. The app accepts an update
only when that signature, the version, the platform, the size and the SHA-256 all match.
