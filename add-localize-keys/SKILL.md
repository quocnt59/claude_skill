---
name: add-localize-keys
description: Use when the user asks to "thêm key localize", "kiểm tra hardcode string", "add to string table", or wants to replace hardcoded UI strings with AppLocalize keys in a Unity C# file. Works on any Table in Assets/Localization/StringTables/. Slash-command: `/add-localize-keys [TableName] [file_or_folder]`, hoặc `/add-localize-keys [git]` để tự quét theo thay đổi git hiện tại.
version: 1.4.0
---

# Add Localize Keys (bombtank_rework)

Tìm hardcoded string trong file `.cs`, kiểm tra xem đã có trong String Table chưa, thêm key mới vào Shared Data + **toàn bộ locale file đang có của Table đó** (tự phát hiện danh sách locale, không hardcode `_en`/`_vi`/`_fil`), update `LocalizeKey.cs`, và sửa source file dùng `AppLocalize`.

## Cú pháp slash command

`/add-localize-keys [TableName] [file_or_folder]`

- `TableName`: tên bảng (PascalCase), ví dụ `Guild`, `School`, `Core`.
- `file_or_folder`: đường dẫn file `.cs` hoặc folder cần scan. Có thể bỏ qua nếu đã rõ từ ngữ cảnh hội thoại.

**Chế độ git**: `/add-localize-keys git` hoặc `/add-localize-keys [TableName] git` — khi `file_or_folder` là literal `git` (không phân biệt hoa/thường), bỏ qua việc truyền path cụ thể và tự xác định scope từ git working tree (xem Bước 0, Chế độ B). `TableName` ở chế độ này là **optional fallback**, không bắt buộc.

Nếu gọi bằng câu tự nhiên, xác định `TableName` và target từ ngữ cảnh; hỏi nếu chưa rõ.

## Bước 0 — Xác định scope

Có 2 chế độ, rẽ nhánh theo `target`:

### Chế độ A — file/folder cụ thể (mặc định)

1. Lấy `TableName` và `target` (file/folder) từ args hoặc ngữ cảnh.
2. Kiểm tra `Assets/Localization/StringTables/<TableName> Shared Data.asset` tồn tại. Nếu không → báo user, dừng.
3. **Phát hiện danh sách locale của Table này** (không hardcode tên/số lượng locale):
   ```bash
   ls "Assets/Localization/StringTables/" | grep "^<TableName>_.*\.asset$" | sed -E 's/^<TableName>_(.*)\.asset$/\1/'
   ```
   Kết quả là danh sách locale code thực tế đang có (ví dụ `en fil tr vi`) — dùng danh sách này cho toàn bộ Bước 2 và Bước 4, **không giả định cố định `en`/`vi`/`fil`**.
4. **Kiểm tra thiếu locale so với project**: lấy canonical locale set của cả project bằng:
   ```bash
   ls "Assets/Localization/StringTables/" | grep -E "_.*\.asset$" | sed -E 's/^.*_(.*)\.asset$/\1/' | sort -u
   ```
   So sánh với danh sách locale của `<TableName>` ở bước 3:
   - Nếu `<TableName>` **thiếu 1+ locale** so với canonical set (ví dụ project có `en/fil/tr/vi` nhưng Table này chỉ có `en/vi`) → đây là trường hợp **missing StringTable/ngôn ngữ**. Báo rõ cho user locale nào thiếu file, hỏi: tạo file locale mới (rập khuôn cấu trúc từ 1 file locale đã có của cùng Table, để trống nội dung) trước khi thêm key, hay bỏ qua locale đó cho lần chạy này.
   - Nếu canonical set project không đồng nhất giữa các Table (một số Table có nhiều/ít locale khác nhau) → báo cho user sự khác biệt, hỏi dùng set nào làm chuẩn cho Table đang xử lý.
5. Xác định `GetStringXxx` method tương ứng trong `AppLocalize.cs`:
   - `Guild` → `GetStringGuild(key)`
   - `General` / `Core` → `GetStringGeneral(key)` hoặc `GetString(key)`
   - Ngược lại → `GetString(key, LocalizeKey.Table.TABLE_NAME)` hoặc dùng `GetStringFormat` nếu có placeholder `{0}`.
6. Xác định const namespace trong `LocalizeKey.cs` — tìm `//Table: <TableName>` để locate vị trí thêm.
7. Chạy tiếp Bước 1 với `target` này, dùng đúng 1 `TableName` + danh sách locale đã phát hiện ở bước 3.

### Chế độ B — `git` (tự phát hiện scope + table theo từng file)

Dùng khi target là `git`. Quét **toàn bộ working tree** (không chỉ diff), mở rộng sang **file liên quan cùng feature dù không đổi trong git**, và **tự suy đoán TableName riêng cho từng file/feature** — khác hẳn Chế độ A (1 TableName cố định cho cả target).

1. **Lấy danh sách file .cs thay đổi**: chạy `git status --porcelain=v1` tại repo root (`/Users/quocanh/Projects/vn_bombtank_client`, Unity project ở subfolder `bombtank_rework/`). Lấy toàn bộ path có đuôi `.cs`, bao gồm cả staged, unstaged **và untracked** (bỏ qua các file đã bị xoá — status `D`).
   - Nếu danh sách rỗng → báo user "không có thay đổi .cs nào trong git", dừng.
2. **Mở rộng sang file liên quan**: với mỗi file thay đổi, xác định **feature root**:
   - Nếu path khớp `Assets/Features/<Name>/...` → feature root = `Assets/Features/<Name>/`. Gom **toàn bộ file `.cs`** dưới feature root này vào scope quét (kể cả file không đổi trong git) — vì Service/UI/Config trong cùng feature thường phải đồng bộ string.
   - Nếu path không thuộc `Assets/Features/` (script chung/shared) → chỉ scan đúng file đó, không mở rộng.
   - Dedupe: nhiều file thay đổi cùng 1 feature root chỉ mở rộng 1 lần.
3. **Suy đoán TableName cho từng feature root/file**:
   - Feature root `Assets/Features/<Name>/` → candidate `TableName = <Name>`. Kiểm tra `Assets/Localization/StringTables/<Name> Shared Data.asset` tồn tại — nếu có, dùng luôn.
   - Nếu không tồn tại đúng tên, thử match gần đúng (case-insensitive, alias thường gặp) trong `Assets/Localization/StringTables/*.asset`.
   - Nếu vẫn không suy ra được (file shared, hoặc feature mới chưa có String Table):
     - Nếu user có truyền `TableName` ở lệnh gốc → dùng làm fallback.
     - Nếu không → hỏi user table nào áp dụng cho nhóm file đó, liệt kê rõ danh sách file đang chờ xác nhận.
4. **Group kết quả** theo `TableName` đã xác định: mỗi group = 1 `TableName` + danh sách file (đã gồm cả file mở rộng). Báo cho user bảng tổng hợp: `TableName — danh sách file — nguồn (thay đổi trong git / mở rộng theo feature)` trước khi quét string.
5. Với mỗi group, chạy lại 3–6 của Chế độ A (phát hiện locale, kiểm tra thiếu locale, xác định `GetStringXxx`, const namespace) rồi tiếp tục Bước 1–7 **riêng cho từng group**, không trộn key giữa các Table khác nhau.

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
3. Với **mỗi locale** đã phát hiện ở Bước 0 (không chỉ `_en`): grep `<TableName>_<locale>.asset` xem đã có ID tương ứng + localized value chưa.
   - Nếu key đã có ở Shared Data/LocalizeKey.cs nhưng **thiếu ở 1+ locale file** (ví dụ có `_en`/`_vi` nhưng thiếu `_tr`) → đây là case **key tồn tại nhưng thiếu bản dịch một ngôn ngữ**, không skip toàn bộ — báo riêng và chỉ bổ sung entry cho (các) locale còn thiếu ở Bước 4, giữ nguyên ID đã có.

Báo cáo: key nào đã đủ ở tất cả locale (skip), key nào thiếu bản dịch ở locale nào, key nào cần thêm mới hoàn toàn.

## Bước 3 — Sinh ID mới

Với mỗi key cần thêm, sinh ID duy nhất:
1. Tìm ID lớn nhất hiện có trong `<TableName> Shared Data.asset` bằng:
   ```bash
   grep "m_Id:" "Assets/Localization/StringTables/<TableName> Shared Data.asset" | awk -F': ' '{print $2}' | sort -n | tail -1
   ```
2. Dùng pattern `XXXXX00000000000N` (thêm padding zero giữa last-ID prefix và counter N=1,2,3...) — tương tự cách `17000000000000001`–`17000000000000010` và `27210000000000001`–`27210000000000003` đã dùng trong bảng Guild.
3. Increment N cho mỗi key mới trong cùng lần chạy.

## Bước 4 — Thêm vào Shared Data + toàn bộ locale file

Với mỗi key + ID mới (hoặc key đã có nhưng thiếu locale, theo Bước 2):

### 4a. `<TableName> Shared Data.asset`
Chỉ làm 1 lần cho key mới hoàn toàn (bỏ qua nếu key đã có sẵn ở đây). Entry mới phải nằm trong sequence `m_TableData` — **trước** block table-level `m_Metadata:` nếu có, hoặc trước `m_KeyGenerator:` nếu không:
```yaml
  - m_Id: <ID>
    m_Key: <key>
    m_Metadata:
      m_Items: []
```

> **⚠️ Shared Data có 2 cấu trúc — xử lý khác nhau:**
>
> **Cấu trúc A — bình thường** (entries list → `m_KeyGenerator:` trực tiếp):
> ```yaml
>   - m_Id: NNNN        # last entry
>     m_Metadata:
>       m_Items: []
>   m_KeyGenerator:     # insert trước đây
> ```
>
> **Cấu trúc B — có table-level `m_Metadata:`** (entries list → `m_Metadata:` TABLE-LEVEL → `m_KeyGenerator:`):
> ```yaml
>   - m_Id: NNNN        # last entry
>     m_Metadata:
>       m_Items: []
>   m_Metadata:         # TABLE-LEVEL (2-space, không thuộc entry nào)
>     m_Items: []
>   m_KeyGenerator:
> ```
> Entry mới PHẢI nằm trước block `m_Metadata:` TABLE-LEVEL này — KHÔNG phải sau nó — vì sequence item (`  - m_Id:`) không được xuất hiện sau mapping key cùng level, gây `Parser Failure: Unexpected sequence indicator`.
>
> **KHÔNG dùng `m_Metadata:` hay `m_Items:` đơn độc làm anchor** — chúng xuất hiện trong mọi entry và gây nested sai indent.

Python pattern chuẩn (xử lý cả 2 cấu trúc):
```python
def add_shared_data_key(filepath, mid, key):
    content = open(filepath, encoding='utf-8').read()
    block = f'  - m_Id: {mid}\n    m_Key: {key}\n    m_Metadata:\n      m_Items: []\n'
    # Cấu trúc B: có table-level m_Metadata (2-space) trước m_KeyGenerator
    # → phải insert trước block đó để entry mới vẫn trong sequence
    table_meta_anchor = '  m_Metadata:\n    m_Items: []\n  m_KeyGenerator:'
    if table_meta_anchor in content:
        new_content = content.replace(table_meta_anchor, block + table_meta_anchor, 1)
    else:
        # Cấu trúc A: m_KeyGenerator trực tiếp sau entries list
        new_content = re.sub(re.escape('  m_KeyGenerator:'), lambda m: block + m.group(0), content, count=1)
    open(filepath, 'w', encoding='utf-8').write(new_content)
```

### 4b. Với mỗi locale đã phát hiện ở Bước 0 (`<TableName>_<locale>.asset`)

Thêm trước `references:` cuối file, dùng cùng `<ID>` như Shared Data:
```yaml
  - m_Id: <ID>
    m_Localized: <translated_text>
    m_Metadata:
      m_Items: []
```
- Nếu string có placeholder `{N}`, bọc trong `"..."`: `m_Localized: "Remain: {0}"`
- Nếu có `\n` hoặc `<color=...>`, viết thẳng không bọc quote (trừ khi cũng cần escape ký tự đặc biệt của locale đó).
- **Lưu ý YAML chung**: value có dấu đặc biệt, có `{`, `[`, `\n` → phải bọc `"..."`. Plain scalar chỉ dùng cho ASCII thuần, không bắt đầu bằng `[`, `{`, `!`, `-`, `?`.
- **`[` — YAML flow sequence indicator**: nếu value bắt đầu bằng `[` (ví dụ `[Provisional] Some text.`), YAML parse thành sequence rồi expect `:` → `Parser Failure: Expect ':' between key and value`. **Bắt buộc bọc `"..."`**. Hàm `needs_quote()` trong Python script phải có `[` và `]` trong danh sách special chars:
  ```python
  specials = ['{', '}', '[', ']', ':', '#', '&', '*', '!', '|', '>', "'", '"', '%', '@', '`']
  return any(c in text for c in specials) or text.startswith('-') or text.startswith('?')
  ```

**Style dịch theo locale hiện có trong project** (áp dụng đúng bảng dưới nếu locale khớp; nếu gặp locale khác/mới chưa có trong bảng, dịch tự nhiên theo đúng ngôn ngữ đó, giữ style ngắn gọn game UI, giữ nguyên placeholder/tag, hỏi user nếu string game-specific không chắc nghĩa):

| Locale | Ví dụ style |
|---|---|
| `en` | Ngắn gọn, đúng thuật ngữ game UI tiếng Anh. "Unlimited", "Remain: {0}". |
| `vi` | Game-hoá ngắn gọn: "Unlimited" → "Không giới hạn", "Limited" → "Đã hết lượt", "Remain: {0}" → "Còn lại: {0}". Bọc `"..."` khi có dấu tiếng Việt. |
| `fil` | Filipino/Tagalog, ngắn gọn: "Unlimited" → "Walang limitasyon", "Limited" → "Limitado na", "Remain: {0}" → "Natitira: {0}". |
| `tr` | Turkish, ngắn gọn: "Unlimited" → "Sınırsız", "Limited" → "Sınır doldu", "Remain: {0}" → "Kalan: {0}". Ký tự Thổ Nhĩ Kỳ đặc biệt (ı, ş, ğ, ö, ü, ç) bọc `"..."` — project hiện dùng escape `\xHH` cho các ký tự này (ví dụ `"Hızlı Katıl"`), giữ đúng convention sẵn có trong file, không tự đổi encoding cách khác. |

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
2. Mỗi `LocalizeKey.Key.<key>` mới (hoặc vừa bổ sung locale thiếu) đều có entry trong Shared Data + **toàn bộ locale file đã phát hiện ở Bước 0** cho Table đó — không thiếu locale nào.
3. IDs khớp giữa Shared Data và tất cả locale file (cùng `<TableName>`, cùng `<key>` → cùng `m_Id` ở mọi file).
4. Không có duplicate `m_Key` trong Shared Data.
5. Số lượng locale file của `<TableName>` vẫn khớp với canonical set đã xác định ở Bước 0 (không tự xoá/bỏ sót file locale nào trong quá trình sửa).

## Quy tắc chung

- Không tự bịa nội dung dịch nếu không biết context — hỏi user nếu string game-specific (tên kỹ năng, tên vật phẩm...).
- Không ghi đè key đã tồn tại, dù giá trị khác — báo conflict và hỏi user.
- Không sửa `UIConstants.cs` hay các file Generated khác ngoài `LocalizeKey.cs`.
- Sau khi sửa, nhắc user **refresh Unity** (Ctrl+R) để String Table được reimport.
- Chế độ `git`: chỉ dùng `git status`/`git diff` (read-only) để xác định scope, không tự `git add`/`commit`/`checkout` gì. Luôn hiển thị rõ file nào lấy trực tiếp từ git và file nào được mở rộng theo feature trước khi sửa.
- **Không hardcode danh sách locale** (`en`/`vi`/`fil`/...) ở bất kỳ bước nào — luôn tự phát hiện từ file thực tế trong `Assets/Localization/StringTables/` theo Bước 0. Nếu phát hiện Table thiếu locale so với phần còn lại của project, phải báo rõ và hỏi user trước khi tiếp tục, không tự bỏ qua trong im lặng.
