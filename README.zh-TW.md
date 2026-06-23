# AltStore IPA Packager Skill

[English](README.md)

將已經 build 好的 iOS 真機 `.app` 目錄打包成 AltStore 可使用的 `.ipa` 檔案。

用 Vibe Coding 工具做出 iOS app 後，如果只是想留在自己的手機測試或自用，不一定需要購買 Apple Developer Program。AltStore 可以在免費帳號規則內透過 AltServer 定期 refresh；這個 skill 則把真機 `.app` build 產物包成可匯入 AltStore 的 `.ipa`。

## 這個 skill 做什麼

- 尋找或使用 `Debug-iphoneos/*.app` 真機 build 產物。
- 拒絕打包 `Debug-iphonesimulator/*.app`，避免把模擬器 build 產物做成無法安裝的 IPA。
- 建立正確的 IPA 結構：`Payload/YourApp.app`。
- 驗證 IPA 內含 `Payload/YourApp.app/Info.plist`。
- 協助說明如何把產出的 `.ipa` 檔案交給 AltStore / AltServer 使用。

## 什麼是 AltStore？

[AltStore](https://altstore.io/) 是一個 iOS / iPadOS 的 sideloading 工具，可以在不越獄的情況下，將 `.ipa` 安裝到 iPhone 或 iPad。對於只想把自己做的 app 留在手機上測試、自用、展示，卻不想購買 Apple Developer Program 的開發者來說，AltStore 提供了一條比手動處理簽名與安裝更順的路。

AltStore 的基本想法是：使用 Apple 個人開發憑證替 IPA 簽名，再透過電腦端的 AltServer 將 app 側載到 iOS 裝置。這件事熟悉 Xcode 和免費開發者帳號的人也能手動完成，但 AltStore 把安裝與後續 refresh 流程包成比較容易操作的工具。

一般本機安裝 IPA 的情境會用到 **AltStore Classic** 和 **AltServer**：

- **AltStore** 跑在 iPhone 或 iPad 上，用來安裝與管理 sideloaded apps。
- **AltServer** 跑在 Mac 或 Windows 電腦上，是 AltStore 的桌面端 companion app。
- 使用前需要先把 AltStore 安裝到 iPhone 或 iPad，之後才可以透過 AltStore 匯入這個 skill 產出的 `.ipa`。
- 安裝或 refresh app 時，iOS 裝置需要能連到執行 AltServer 的電腦；通常是接 USB，或在同一個 Wi-Fi 下使用無線 refresh。
- 使用免費 Apple ID 時，透過 AltStore 安裝的 app 通常有 7 天簽名期限。到期後 app 會無法啟動，需要透過 AltStore / AltServer refresh。
- 雖然 AltStore 可以嘗試背景 refresh，但實際使用時仍建議定期打開 AltStore，在 My Apps 裡確認 app 狀態，需要時手動 refresh。
- 免費開發者帳號也有啟用 app 數量與簽名次數限制；AltStore 可以協助管理，但不能取消 Apple 的限制。
- 只要 app 沒有被刪除，重新簽名或重新安裝後，app 內資料通常可以保留。

換句話說，AltStore 不是永久破解限制，也不是 App Store 發布流程；它比較像是讓個人開發者在 Apple 免費帳號規則內，持續把自己的 IPA 留在手機上的 sideload 工作流。

## 安裝

使用 `npx skills` 安裝：

```bash
npx skills add https://github.com/Yacolate0519-cmd/altstore-ipa-packager.git
```

從本機 checkout 安裝時，建議使用 `--copy`，避免安裝結果依賴原本的資料夾路徑：

```bash
npx skills add /path/to/altstore-ipa-packager --copy
```

安裝後請重啟對應的 agent，讓它重新載入 skills。

## 查看與移除

查看 Codex 全域 skills：

```bash
npx skills list -g -a codex
```

查看 Claude Code 全域 skills：

```bash
npx skills list -g -a claude-code
```

移除 skill：

```bash
npx skills remove altstore-ipa-packager --global -y
```

## 使用方式

在 iOS Xcode project 裡，先用實體 iPhone build 或 run 一次，確保有真機 build 產物：

```text
DerivedData/Build/Products/Debug-iphoneos/YourApp.app
```

然後對 agent 說：

```text
Use $altstore-ipa-packager to package this iOS project into an IPA on my Desktop.
```

也可以明確指定 `.app` 路徑：

```text
Use $altstore-ipa-packager to package ~/Library/Developer/Xcode/DerivedData/.../Build/Products/Debug-iphoneos/YourApp.app into ~/Desktop/YourApp.ipa.
```

## 手動執行腳本

也可以不透過 agent，直接執行 bundled script：

```bash
scripts/package-ipa.sh path/to/YourApp.app path/to/YourApp.ipa
```

範例：

```bash
scripts/package-ipa.sh \
  ~/Library/Developer/Xcode/DerivedData/MyApp/Build/Products/Debug-iphoneos/MyApp.app \
  ~/Desktop/MyApp.ipa
```

## 重要限制

- 這個 skill 不會執行 App Store archive export 或 TestFlight upload。
- 這個 skill 不會修正 signing、Team、Bundle Identifier 或 provisioning 問題。
- 這個 skill 需要已經存在的 **真機** `.app` build。
- 請不要使用 `Debug-iphonesimulator/*.app`，模擬器 build 不能當成 AltStore 用的真機 IPA。
- 產出的 `.ipa` 是交給 AltStore / AltServer sideload 使用，不等同於 App Store 發布流程。
