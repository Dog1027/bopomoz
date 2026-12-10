# bopomoz

用 Rime 做的大千排列注音輸入法，用起來接近 Windows 的注音。

## 特色

- **注音槽**：每個字分成聲母、介音、韻母、聲調四格
  - 同一格再按會直接換掉：按了 ㄉ 再按 ㄅ，會變成 ㄅ
  - 按的順序不用管，會自動排好：先按 ㄢ 再按 ㄉ，會變成 ㄉㄢ
  - 字打完後再按聲調鍵，會改掉前一個字的聲調
  - 不存在的讀音打不進去：按了 ㄅ 再按 ㄩ，ㄩ 不會出現
- 要按聲調才會出字（一聲按空白），不能只打聲母來找詞
- 打字時直接顯示注音
- 候選字橫排：←→ 選字、↑↓ 換頁、空白送出
- BackSpace 刪掉整個字，Shift+BackSpace 刪掉一個注音
- 按左或右 Shift 切換中英文，Caps Lock 只切換大小寫
- 注音用不到的按鍵直接打出中文標點（例如 Shift+`,` 打出「，」），按 `\` 會列出常用的全形符號，按 `` ` `` 會列出注音符號

## 需要的東西

- Rime，而且要有 Lua 功能（librime-lua）
- ibus-rime 或 fcitx5-rime
- `rime_deployer` 指令（裝 Rime 時通常會一起裝），`tools/gen_zhuyin_valid.sh` 會用到

這裡已經附上 `default.yaml`，系統沒有裝 Rime 內建的設定檔（`rime-data`）也能用。

## 安裝

1. 把這個 repo clone 到 Rime 的設定資料夾：

   ```sh
   # ibus-rime
   git clone <repo 網址> ~/.config/ibus/rime
   # fcitx5-rime 則是 ~/.local/share/fcitx5/rime
   ```

2. 準備字詞檔，放進 `dicts/`（檔名不用改）：
   - 字詞檔（`*.dict.yaml`，可以有好幾個）
   - 字詞頻率檔（`*.txt`）

   字詞檔的讀音要用拼音加聲調數字，例如 `你	ni3`，輕聲寫 5。

3. 建立 `bopomoz.dict.yaml`：

   ```sh
   cp bopomoz.dict.yaml.example bopomoz.dict.yaml
   ```

   打開 `bopomoz.dict.yaml`，把 `vocabulary`、`import_tables` 改成你放進 `dicts/` 的檔名（寫成 `dicts/檔名`，不用加副檔名）。

4. 執行 `tools/gen_zhuyin_valid.sh`，整理出所有存在的讀音，給注音槽檢查用。

5. 重新部署 Rime（ibus-rime 選單裡的「部署」，或重新啟動輸入法）。

## 檔案

| 檔案 | 用途 |
|---|---|
| `bopomoz.schema.yaml` | 輸入法本身：按鍵、標點、候選字 |
| `bopomoz.dict.yaml.example` | `bopomoz.dict.yaml` 的範本 |
| `default.yaml` | Rime 的共用設定：要用哪些輸入法、切換選單、中英切換 |
| `ibus_rime.yaml` | 候選字視窗的外觀 |
| `lua/zhuyin_slot.lua` | 注音槽 |
| `lua/zhuyin_valid.lua` | 所有存在的讀音（由工具產生，不用手動改） |
| `tools/gen_zhuyin_valid.sh` | 產生 `lua/zhuyin_valid.lua` |

`dicts/`、`bopomoz.dict.yaml`、部署時產生的 `build/`，和記錄你選字習慣的 `*.userdb/`，都不會放進 git。

## 換字詞檔

換掉 `dicts/` 裡的檔案後，執行 `tools/gen_zhuyin_valid.sh`，再重新部署。

## 加自己的詞

寫在 `bopomoz.dict.yaml` 最後的 `...` 下面，一行一個，格式是「詞、Tab、拼音」：

```
自訂詞	zi4 ding4 ci2
```
