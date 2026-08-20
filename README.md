# DJI Osmo Action 3 local streaming on Ubuntu

DJI Mimoを使わず、Action 3からUbuntu PC上のMediaMTXへRTMP配信し、
WebRTCで低遅延表示するための再現用セットアップです。

```text
Action 3 -> Wi-Fi Hotspot -> RTMP -> MediaMTX -> WebRTC -> browser
```

Ubuntu 22.04 + Osmo Action 3で実機確認しています。今回の実測では
RockSteady ON/OFFとも約2秒の遅延でした。VLCでRTMPを直接開くと受信キューが
蓄積し、約4〜5秒まで遅延したため、表示にはWebRTCを推奨します。

## 前提

- Bluetooth/BLE central対応アダプタ
- AP mode対応Wi-Fiアダプタ
- NetworkManager (`nmcli`)
- 有線LANなど、Hotspotへの切替中も利用できる別の管理経路を推奨
- `curl`, `git`, `tar`, `sha256sum`
- GUI表示にはChrome/Chromium等のWebRTC対応ブラウザ

足りないUbuntuパッケージがある場合は次を実行します。

```bash
sudo apt update
sudo apt install -y bluez network-manager curl git ca-certificates xz-utils
```

## セットアップ

```bash
cp .env.example .env
editor .env
./scripts/check-host.sh
./scripts/install-tools.sh
./scripts/setup-hotspot.sh
```

`.env` のWi-Fiパスワードは8〜63文字にしてください。`.env` はGit管理されません。
`setup-hotspot.sh` は `OsmoRobot` という専用プロファイルのみを作成・更新します。
他のNetworkManagerプロファイルは削除しません。ただし、Wi-Fiインターフェースが
1個の場合、Hotspot有効化時にそのインターフェースの既存Wi-Fi接続は切り替わります。

## 配信手順

ターミナル1でMediaMTXを起動します。

```bash
./scripts/run-mediamtx.sh
```

ターミナル2でAction 3をスキャンします。カメラの電源を入れてください。

```bash
./scripts/scan-camera.sh
```

表示されたBLEアドレスを `.env` の `OSMO_DEVICE` に設定し、配信を開始します。

```bash
./scripts/start-stream.sh
```

初回接続時にカメラ本体へ承認画面が出た場合は、本体で承認します。
MediaMTXに以下が出ればpublish成功です。

```text
stream is available and online, 2 tracks (H264, MPEG-4 Audio)
is publishing to path 'live/action3'
```

ブラウザで次を開きます。

```bash
./scripts/open-player.sh
```

URLは `http://127.0.0.1:8889/live/action3` です。MediaMTXのWebRTC変換では、
Action 3のAAC音声は互換性上スキップされます。映像はそのままH.264です。

## 設定値とURL

- Hotspot: `.env` の `OSMO_SSID`
- PC Hotspot IP: `10.42.0.1/24`（既定値）
- カメラ送信先: `rtmp://10.42.0.1/live/action3`
- PC内RTMP再生: `rtmp://127.0.0.1/live/action3`（診断用。表示はWebRTC推奨）
- WebRTC再生: `http://127.0.0.1:8889/live/action3`
- 映像: 1080p / 30 fps / 6000 kbps / RockSteady ON（既定値）

RockSteadyをOFFにして比較する場合:

```bash
OSMO_STEADY=0 ./scripts/start-stream.sh
```

## 停止とネットワーク復旧

`start-stream.sh` と `run-mediamtx.sh` は各ターミナルで `Ctrl-C` して停止します。
Hotspotを停止するには:

```bash
./scripts/stop-hotspot.sh
```

元のWi-Fiへ戻す場合は、保存済み接続名を指定します。

```bash
nmcli connection up "元の接続名"
```

Hotspotプロファイル自体を削除したい場合だけ、明示的に次を実行してください。

```bash
nmcli connection delete OsmoRobot
```

## 実機検証結果（2026-08-20）

- カメラ: `OsmoAction3-CD3D2C`
- BLE検出: 成功（RSSI -38 dBm）
- RTMP publisher: `10.42.0.235` から接続成功
- video: H.264, 1920x1080, 約30 fps
- audio: AAC, 48 kHz, stereo
- 実効demux bitrate: 約6.4 Mb/s
- 破損・不連続: 12秒計測で0
- 連続配信: 8分以上、切断なし
- RockSteady: ON動作を目視確認
- 遅延: VLC/RTMP 約4〜5秒、Chrome/WebRTC 約2秒
- RockSteady OFF時もWebRTC遅延は約2秒で、補正は主要因ではなかった

約2秒は主にカメラ側のRTMPエンコード／送出バッファ由来と推定されます。

## 固定バージョン

- osmo-live commit: `77f4901acb14b76446e341d01f84a8c9c78c1116`
- Go: `1.25.6`
- MediaMTX: `1.20.1`

`install-tools.sh` はGoとMediaMTXのSHA-256を検証してから展開します。
