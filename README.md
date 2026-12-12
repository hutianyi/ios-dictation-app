# Simple Dictation (简单默) for iPhone and iPad

Turn a pasted list of Chinese or English words into a spoken spelling or dictation exercise. The SwiftUI app reads one item at a time with on-device system voices and gives the learner time to write it down.

[Source release](https://github.com/hutianyi/ios-dictation-app/releases/latest) · [中文说明与语音排查](#中文说明与语音排查)

## Start a session

1. Paste a word list. Spaces, newlines, commas, and semicolons separate items.
2. Start dictation. The app selects a Chinese or English system voice for each item and reads it twice.
3. Use the repeat and next controls as needed. Settings control automatic repeat, automatic advance, and speech rate.

The app keeps the screen awake during a session, plays even in silent mode, and adjusts the countdown for elapsed time when reopened. The **清空** button clears the previous list. Words and settings stay on the device. The project has no third-party dependencies or network service.

## Build and install from source

Use a Mac with Xcode and an iPhone or iPad running **iOS or iPadOS 16.0+**. The release supplies source code for a local build.

1. Add your Apple account in **Xcode → Settings → Accounts** and open [默写小程序.xcodeproj](默写小程序.xcodeproj/).
2. Select the **默写小程序** target. In **Signing & Capabilities**, enable automatic signing, choose your **Personal Team**, and change the bundle identifier to one you own.
3. Connect and unlock the phone or tablet, trust the Mac, and enable Developer Mode if prompted. Select the device in Xcode and press **Run**.

Personal Team builds require periodic re-signing. Follow Xcode's prompts if the development build expires. The installed app appears as **简单默**. The source lives in [默写小程序](默写小程序/), with [unit tests](默写小程序Tests/) and [UI tests](默写小程序UITests/).

## Related projects

- [Mac Dictation Helper](https://github.com/hutianyi/mac-dictation-helper) is a separate desktop app for spoken dictation with keyboard controls.
- [Simple Learn](https://github.com/hutianyi/simple-learn) includes an integrated iPad version of 简单默. Its word splitting and timing rules differ.

## 中文说明与语音排查

粘贴中文或英文词表后，简单默会逐词朗读，可重复和自动切词。旧版 iPadOS 如果能朗读英文却读不出中文，可在「设置 → 通用 → 语言与地区」把「简体中文」移到首选语言首位，再重新打开 App。

## License

No open-source license has been granted for this standalone repository. All rights are reserved. Contact the author for permission to modify, redistribute, or use the code commercially.
