# iphone-install

```
  ___  _   _ ___ _  _  ___  ___   _   _  _   _ ___ _    _    ___ ___
 |_ _|| \ | | _ \ \| |/ _ \| _ \ | \ | || | | |_ _| |  | |  | __| _ \
  | | |  \| |  _/ .` | (_) |   / |  \| || |_| || || |__| |__| _||   /
  |___||_|\_|_| |_|\_|\___/|_|_\ |_|\__| \___/|___|____|____|___|_|_\
```

USB接続した iPhone に `.ipa` / `.app` をインストールし、**端末側で正しくインストールされたか検証する** CLI ツールです。

`pip install` で `iphone-install` コマンドとして利用できます。

## 特徴

- **パスを指定するだけ** — `.ipa` と `.app` ディレクトリの両方に対応（`.app` は自動で一時 `.ipa` にパッケージング）
- **インストール前の事前チェック**
  - ファイル存在・サイズ・ZIP整合性
  - バンドルID / 名前 / バージョン
  - 最小iOSバージョン
  - CPUアーキテクチャ（Mach-O の fat/thin ヘッダを実パース）
  - 対応端末ファミリ（iPhone / iPad）
  - 署名の有無（`_CodeSignature` + `embedded.mobileprovision`）
  - FairPlay 暗号化 IPA の検出
  - プロビジョニングプロファイル解析（Team・有効期限・登録端末UDID）
- **未署名 IPA を Apple ID で自動署名してインストール**
  - 初回だけ Apple ID ログイン（2段階認証対応）
  - 証明書・デバイス登録・App ID・プロファイル取得 → 署名 → インストールまで自動
  - 署名エラーで失敗した場合も自動で再署名に切り替え
- **端末の互換性チェック** — iOSバージョン、端末ファミリ、UDIDがプロファイルに登録済みか
- **インストール後に端末で検証** — 端末のアプリ一覧を再取得してバンドルID・バージョン一致を確認
- **`--launch`** — インストール後に端末上で起動（iOS 17+ は DVT トンネル必要）
- 色付きステップ表示・スピナー・確認プロンプト

## 必要環境

- Windows（macOS / Linux でも動作します）
- Python 3.9+
- Apple Mobile Device Support（iTunes または Microsoft Store の「Apple デバイス」）
  - `Apple Mobile Device Service` が実行中であること
- USB ケーブルで接続・ロック解除・端末側で「このコンピュータを信頼」をタップ
- インストール先 iPhone: iOS 16 以降は 設定 → プライバシーとセキュリティ → デベロッパモード を ON
- 未署名 IPA の自動署名を使うには Apple ID（無料アカウントでOK）

## インストール

```powershell
git clone https://github.com/<your-account>/iphone-installer.git
cd iphone-installer
python -m pip install -e .
```

または依存だけ入れてスクリプト実行:

```powershell
python -m pip install -r requirements.txt
python main.py App.ipa
```

`install.bat` に `.ipa` をドラッグ＆ドロップしてもOK（`pymobiledevice3` が入っている Python を自動選択します）。

## 使い方

```powershell
# 引数なし → カレントフォルダの .ipa / .app を番号メニューから選択
iphone-install

# パス指定でインストール
iphone-install "C:\path\to\App.ipa"

# 確認だけ（解析・端末検出・互換性チェックまで）
iphone-install "C:\path\to\App.ipa" --check

# 確認プロンプトをスキップ
iphone-install "C:\path\to\App.ipa" --yes

# インストール後に起動も試す
iphone-install "C:\path\to\App.ipa" --launch

# 接続中の端末一覧
iphone-install --list

# 削除
iphone-install "C:\path\to\App.ipa" --uninstall

# 署名済みでも強制的に Apple ID で再署名
iphone-install "C:\path\to\App.ipa" --resign --apple-id you@example.com
```

引数なしで起動するとパスを聞かれます。`install.bat` に `.ipa` をドラッグ＆ドロップでもOK。

## 未署名 IPA の自動署名（Apple ID）

未署名の IPA（`No code signature found` / `ApplicationVerificationFailed` になるもの）や
`embedded.mobileprovision` が無い IPA は、**無料の Apple ID だけで自動署名してインストール**します。

流れ:

1. アプリを解析すると「署名: 未署名 / 要再署名 (Apple ID で自動署名)」と表示される
2. 初回のみ Apple ID のメールアドレス・パスワード・2段階認証コードを対話入力
   （ログイン状態は `%LOCALAPPDATA%\iPASide\session` にキャッシュされ、次回からは不要）
3. 自動で実行:
   - Apple に署名証明書を要求
   - この iPhone を開発者アカウントに登録
   - アプリの App ID とプロビジョニングプロファイルを作成
   - IPA を署名して USB でインストール
4. 端末側のアプリ一覧を再取得してバンドルID・バージョン一致を検証

補足:

- 必要な追加パッケージ（`Anisette` / `srp` / `zstandard` 等）は初回に自動で `pip install` します
- パスワードは子プロセスの環境変数（`IPASIDE_APPLE_PASSWORD`）経由でのみ渡し、ディスクや引数には残しません
- **無料 Apple ID の注意点**:
  - 署名の有効期限は **7日**（切れたら同じコマンドで再実行すれば再署名・再インストール）
  - インストールできるアプリは同時に **3個まで**
  - App Store の本物のバンドルIDは無料アカウントでは登録できないため、自動で
    `<元のID>.<TeamID>` に変更されます（画面にも表示されます）
- インストール後の初回起動は **設定 → 一般 → VPNとデバイス管理 → デベロッパーを信頼**
- iOS 16 以降は **設定 → プライバシーとセキュリティ → デベロッパモード** を ON
- App Store から取得したままの **FairPlay 暗号化 IPA** は署名できません（復号済みの IPA が必要です）
- 複数 Apple ID を切り替えたい場合は `--apple-id` で指定（未ログインならそのままログインします）
- 非対話実行用の環境変数: `IPASIDE_APPLE_PASSWORD` / `IPASIDE_2FA_CODE` / `IPHONE_INSTALL_APPLE_ID`

署名部分は OSS の [iPASide Engine](https://github.com/pwnapplehat/iPASide) v1.2.18（MIT）を
`iphone_install/_vendor/ipaside_engine/` に同梱して利用しています（ライセンス: `_vendor/IPASIDE_LICENSE.txt`）。

## 返り値

| コード | 意味 |
|---|---|
| 0 | 成功（インストール＋検証OK / 一覧取得OK） |
| 1 | 確認プロンプトで中止 |
| 2 | ファイルが無い・解析エラー（FairPlay 暗号化含む） |
| 3 | 端末が見つからない・接続失敗 |
| 4 | 互換性 NG（iOS バージョン / 端末ファミリ） |
| 5 | インストール失敗 |
| 6 | 端末側の検証に失敗（バンドルIDが見つからない等） |
| 7 | 署名の準備失敗（Apple ID ログイン / 依存導入） |

## 構成

```
iphone-installer/
├── main.py
├── install.bat
├── pyproject.toml
├── requirements.txt
└── iphone_install/
    ├── cli.py           # インストールパイプライン・引数
    ├── menu.py          # 番号メニュー
    ├── device.py        # pymobiledevice3 ラッパー
    ├── ipa.py           # IPA解析・Mach-O・プロファイル
    ├── signing.py       # Apple ID 自動署名（iPASide engine をサブプロセスで駆動）
    ├── ui.py            # 色・スピナー・プロンプト
    └── _vendor/
        └── ipaside_engine/   # 同梱エンジン (MIT) + IPASIDE_LICENSE.txt / NOTICE.txt
```

## トラブルシューティング

| 症状 | 対処 |
|---|---|
| `No iPhone detected` / iPhone が見つからない | データケーブルか確認 / ロック解除 / 「信頼」/ Apple ドライバ導入 |
| 「信頼」が出ない | 設定 > 一般 > 転送またはiPhoneをリセット > リセット > 位置情報とプライバシーをリセット |
| `No code signature found` / `ApplicationVerificationFailed` | 自動署名に切り替わります。初回の Apple ID ログイン（2FA）を完了する |
| `not signed in` / ログインできない | `--apple-id` で指定して再実行。2FA コードは再送されないので必要なら再実行 |
| インストール失敗（iOS 16+） | 設定 > プライバシーとセキュリティ > デベロッパモード を ON |
| 端末に見つからない | 再起動 or 再インストール。署名・プロファイルを `--check` で確認 |
| アプリが開けない（信頼されていないデベロッパー） | 設定 > 一般 > VPNとデバイス管理 > デベロッパーを信頼 |
| FairPlay 暗号化の IPA と判定される | 復号済みの IPA を使用してください（App Store の暗号化済み IPA は不可） |
| `--launch` が動作しない | iOS 17+ は管理者権限の別ウィンドウで `pymobiledevice3 remote tunneld` を起動 |

## メモ

- 未署名 IPA は自動で Apple ID 署名されます。有効期限は無料アカウントで7日。
- 署名済み IPA はそのままインストールを試し、署名エラー時は自動で再署名に切り替わります。
- インストール直後にアプリが見えない場合は iPhone を再起動すると反映されることがあります。
