---
name: add-localize-keys
description: Use when the user asks to "thêm key localize", "kiểm tra hardcode string", "add to string table", or wants to replace hardcoded UI strings with AppLocalize keys in a Unity C# file. Works on any Table in Assets/Localization/StringTables/. Slash-command: `/add-localize-keys [TableName] [file_or_folder]`.
version: 1.0.0
---

# Add Localize Keys (bombtank_rework)

Tìm hardcoded string trong file `.cs`, kiểm tra xem đã có trong String Table chưa, thêm key mới vào cả 4 file (Shared Data + _en + _vi + _fil), update `LocalizeKey.cs`, và sửa source file dùng `AppLocalize`.

## Cú pháp slash command

`/add-localize-keys [TableName] [file_or_folder]`

- `TableName`: tên bảng (PascalCase), ví dụ `Guild`, `School`, `Core`.
- `file_or_folder`: đường dẫn file `.cs` hoặc folder cần scan. Có thể bỏ qua nếu đã rõ từ ngữ cảnh hội thoại.

Nếu gọi bằng câu tự nhiên, xác định `TableName` và target từ ngữ cảnh; hỏi nếu chưa rõ.

## Bước 0 — Xác định scope

1. Lấy `TableName` và `target` (file/folder) từ args hoặc ngữ cảnh.
2. Kiểm tra `Assets/Localization/StringTables/<TableName> Shared Data.asset` tồn tại. Nếu không → báo user, dừng.
3. Xác định `GetStringXxx` method tương ứng trong `AppLocalize.cs`:
   - `Guild` → `GetStringGuild(key)`
   - `General` / `Core` → `GetStringGeneral(key)` hoặc `GetString(key)`
   - Ngược lại → `GetString(key, LocalizeKey.Table.TABLE_NAME)` hoặc dùng `GetStringFormat` nếu có placeholder `{0}`.
4. Xác định const namespace trong `LocalizeKey.cs` — tìm `//Table: <TableName>` để locate vị trí thêm.

## Bước 1 — Scan hardcoded strings

Đọc file(s) target. Tìm mọi **string literal hiển thị cho người chơi** bị viết cứng trong code C#:
- Regex: `textXxx\.text\s*=\s*"[^"]+"\|"[^"]+\.NFormat\(\)\|string\.Format\("[^"]+`
- Loại trừ: log prefix `[ClassName][MethodName]`, tag HTML Unity (`<color=...>`, `<b>`...), path/URL, empty string `""`, debug string.

Với mỗi string tìm được, đề xuất key theo convention `snake_case`, prefix theo context (ví dụ `donate_`, `guild_`).

**Quy tắc đặt tên key — ngắn gọn, tối đa 4 từ:**
- Tối đa **4 từ** phân cách bằng `_`, ví dụ: `lw_extra_spin`, `bs_fusion_fail`, `guild_leave_confirm`.
- Dùng **viết tắt** nếu context đã rõ từ prefix hoặc Table name: `lw_` = lucky_wheel, `bs_` = blacksmith, `auc_` = auction.
- Không lặp context thừa: nếu prefix đã là `guild_` thì không cần `guild_upgrade_guild_level` → dùng `guild_upgrade_level`.
- Không encode toàn bộ nội dung string vào tên key: `lucky_wheel_extra_spin_confirm` (quá dài) → `lw_extra_spin`.
- Key phải đủ rõ khi đọc riêng lẻ — tránh quá generic như `title`, `msg`, `text` mà không có prefix.

Liệt kê kết quả: `file:dòng — string gốc — key đề xuất`. Hỏi user xác nhận trước khi sang Bước 2.

## Bước 2 — Kiểm tra key đã tồn tại chưa

Với mỗi key đề xuất:
1. Grep `LocalizeKey.cs` — nếu đã có `public const string <key>` → skip (không thêm trùng).
2. Grep `<TableName> Shared Data.asset` — nếu đã có `m_Key: <key>` → skip.
3. Grep `<TableName>_en.asset` — nếu đã có ID tương ứng + localized value → skip.

Báo cáo: key nào đã có, key nào cần thêm mới.

## Bước 3 — Sinh ID mới

Với mỗi key cần thêm, sinh ID duy nhất:
1. Tìm ID lớn nhất hiện có trong `<TableName> Shared Data.asset` bằng:
   ```bash
   grep "m_Id:" "Assets/Localization/StringTables/<TableName> Shared Data.asset" | awk -F': ' '{print $2}' | sort -n | tail -1
   ```
2. Dùng pattern `XXXXX00000000000N` (thêm padding zero giữa last-ID prefix và counter N=1,2,3...) — tương tự cách `17000000000000001`–`17000000000000010` và `27210000000000001`–`27210000000000003` đã dùng trong bảng Guild.
3. Increment N cho mỗi key mới trong cùng lần chạy.

## Bước 4 — Thêm vào 4 file string table

Với mỗi key + ID mới:

### 4a. `<TableName> Shared Data.asset`
Thêm trước dòng `m_Metadata:` cuối file (sau entry cuối cùng):
```yaml
  - m_Id: <ID>
    m_Key: <key>
    m_Metadata:
      m_Items: []
```

### 4b. `<TableName>_en.asset`
Thêm trước `references:` cuối file:
```yaml
  - m_Id: <ID>
    m_Localized: <en_text>
    m_Metadata:
      m_Items: []
```
- Nếu string có placeholder `{N}`, bọc trong `"..."`: `m_Localized: "Remain: {0}"`
- Nếu có `\n` hoặc `<color=...>`, viết thẳng không bọc quote.

### 4c. `<TableName>_vi.asset`
Giống 4b nhưng dịch sang tiếng Việt. Dịch theo style game-hóa ngắn gọn:
- "Unlimited" → "Không giới hạn"
- "Limited" → "Đã hết lượt"
- "Remain: {0}" → "Còn lại: {0}"
- Giữ nguyên placeholder `{0}`, tag rich text.
- Bọc `"..."` nếu text có dấu tiếng Việt (tránh YAML parse lỗi `\uXXXX` thô).

### 4d. `<TableName>_fil.asset`
Giống 4b nhưng dịch sang Filipino/Tagalog. Style ngắn gọn, game UI:
- "Unlimited" → "Walang limitasyon"
- "Limited" → "Limitado na"
- "Remain: {0}" → "Natitira: {0}"
- Giữ nguyên placeholder, tag.

**Lưu ý YAML**: value có dấu đặc biệt, có `{`, có `\n` → phải bọc `"..."`. Plain scalar chỉ dùng cho ASCII thuần.

## Bước 5 — Thêm vào `LocalizeKey.cs`

File: `Assets/Scripts/Generated/LocalizeKey.cs`

Tìm vị trí `//Table: <TableName>` gần nhất với các key liên quan, thêm ngay sau block đó:
```csharp
public const string <key> = "<key>";//Table: <TableName>
```
Giữ đúng indent (file dùng tab `\t`, thường 3–4 level).

## Bước 6 — Update source file

Sửa file(s) target, thay từng hardcoded string bằng AppLocalize call:

| Case | Call |
|------|------|
| String đơn giản, bảng Guild | `AppLocalize.Instance.GetStringGuild(LocalizeKey.Key.<key>)` |
| String đơn giản, bảng khác | `AppLocalize.Instance.GetString(LocalizeKey.Key.<key>, LocalizeKey.Table.<TABLE>)` |
| String có `{0}` param | `AppLocalize.Instance.GetStringFormat(LocalizeKey.Key.<key>, LocalizeKey.Table.<TABLE>, arg0)` |

Đảm bảo `using Features.Localization;` có trong file.

## Bước 7 — Verify

1. Grep lại file target — không còn string literal hiển thị cần dịch.
2. Mỗi `LocalizeKey.Key.<key>` mới đều có entry trong Shared Data + 3 locale files.
3. IDs khớp giữa Shared Data và 3 locale files.
4. Không có duplicate `m_Key` trong Shared Data.

## Quy tắc chung

- Không tự bịa nội dung dịch nếu không biết context — hỏi user nếu string game-specific (tên kỹ năng, tên vật phẩm...).
- Không ghi đè key đã tồn tại, dù giá trị khác — báo conflict và hỏi user.
- Không sửa `UIConstants.cs` hay các file Generated khác ngoài `LocalizeKey.cs`.
- Sau khi sửa, nhắc user **refresh Unity** (Ctrl+R) để String Table được reimport.
