---
name: unity-localization
description: This skill should be used when the user asks to "localize", "dịch game", "thêm ngôn ngữ", "translate string", "thêm bản dịch", "tìm hardcoded string", "kiểm tra localization table", or discusses adding/translating/validating multi-language text in a Unity project.
version: 1.3.0
---

# Unity Localization

Hỗ trợ 3 việc chính liên quan localization trong Unity: (1) tìm & thay hardcoded string, (2) dịch nội dung sang ngôn ngữ khác, (3) validate bảng dịch giữa các ngôn ngữ.

## Bước 0 — Xác định hệ thống đang dùng (luôn làm trước)

Trước khi làm bất kỳ việc gì, xác định project đang dùng backend localization nào:
- `Packages/manifest.json` có `com.unity.localization` → **Unity Localization Package** (String Table Collection, `.asset` dạng String Table).
- Có asset/script tên `I2Languages`, `LanguageSourceData` → **I2 Localization**.
- Có file `.csv`/`.json` dạng key-value theo ngôn ngữ (vd `en.json`, `vi.json`, `Localization.csv`) → **Custom CSV/JSON**.
- Nếu không tìm thấy gì → hỏi user muốn dùng hệ thống nào trước khi tạo mới, không tự chọn hộ.

## A. Tìm & thay hardcoded string

1. Quét các file `.cs` và scene/prefab UI (Text, TMP_Text) đang thay đổi hoặc theo yêu cầu user để tìm string hiển thị cho người chơi bị viết cứng (loại trừ log, tag, path, tên biến).
2. Với mỗi string tìm được, đề xuất 1 key theo convention `Screen_Context_Label` (PascalCase, snake giữa các phần bằng `_`), ví dụ `MainMenu_Button_Play`.
3. Liệt kê danh sách: `file:dòng — string gốc — key đề xuất`, hỏi user xác nhận trước khi:
   - Thay code/UI dùng key thay vì string cứng (qua API tương ứng: `LocalizedString` của Unity Localization, `LocalizationManager.GetTranslation` của I2, hoặc hàm get-string custom).
   - Thêm key mới vào bảng dịch nguồn (thường là tiếng Anh hoặc tiếng Việt — hỏi ngôn ngữ gốc nếu chưa rõ).

## B. Dịch nội dung sang ngôn ngữ khác

1. Xác định ngôn ngữ nguồn và ngôn ngữ đích (hỏi nếu chưa nêu rõ).
2. Tự dịch trực tiếp (không gọi API ngoài) — giữ nguyên **mọi placeholder** không dịch: `{0}`, `{playerName}`, `%s`, `\n`, tag rich text (`<color>`, `<b>`...).
3. Giữ văn phong phù hợp game (ngắn gọn, tự nhiên, đúng ngữ cảnh UI — không dịch máy móc từng chữ).
4. Với mỗi key dịch, hiển thị bảng đối chiếu `key — gốc — bản dịch` để user duyệt trước khi ghi vào file.
5. Nếu bảng dịch là String Table `.asset` (Unity Localization dạng binary/YAML phức tạp), ưu tiên thao tác qua CSV export/import nếu project có, hoặc hỏi cách user muốn áp dụng thay vì tự sửa asset nhị phân.

## C. Validate bảng dịch giữa các ngôn ngữ

Kiểm tra và báo cáo:
1. **Thiếu key**: key có ở ngôn ngữ này nhưng thiếu ở ngôn ngữ khác.
2. **Key thừa**: key không còn được code/UI nào tham chiếu tới.
3. **Placeholder không khớp**: vd bản gốc có `{0} điểm` nhưng bản dịch thiếu `{0}`.
4. **Chuỗi rỗng**: value bị để trống nhưng key đã tồn tại.

Báo cáo dạng danh sách theo từng loại lỗi, không tự sửa khi chưa xác nhận.

## D. Báo cáo lỗi — format bắt buộc

Khi phát hiện bất kỳ lỗi YAML/format/tag nào, PHẢI ghi rõ **5 trường** này:
```
{Table}_{lang}.asset | {key} | id={m_Id} | line {số_dòng} | {mô tả lỗi ngắn}
```
Ví dụ:
```
Guild_fil.asset | guild_mission_info | id=4096217598685184 | line 42 | doubled content after m_Localized
Item_fil.asset  | active_dou_car_btn | id=140503808771874816 | line 580 | <s>:3 vs </s>:0
```
Không báo lỗi chung chung — phải chỉ đúng key và dòng.

## E. Bug thường gặp — Unity Localization String Table (.asset) hiện `\uXXXX` thô ngoài UI

Triệu chứng: UI hiển thị nguyên văn escape thô kiểu `Đến trường` thay vì chữ có dấu thật "Đến trường" (chỉ xảy ra với ngôn ngữ có dấu — tiếng Việt, không xảy ra với tiếng Anh/Filipino toàn ASCII).

Nguyên nhân: String Table `.asset` là file YAML. Dòng `m_Localized: "..."` (có bọc `"`) thì YAML tự decode `\uXXXX`/`\xXX` thành Unicode thật. Nhưng nếu dòng **không có dấu ngoặc kép** (`m_Localized: Đến...`), YAML coi đó là plain scalar → giữ nguyên literal text, không decode. Bug này hay xảy ra với entry mới thêm qua tool export JSON → String Table (tool ghi giá trị không bọc quote).

Cách check nhanh (không tự sửa khi chưa xác nhận):
```
grep -rnE '^\s*m_Localized: \\u[0-9A-Fa-f]{4}' Assets/Localization/StringTables/
```
Nếu có kết quả → các dòng đó bị thiếu quote.

Cách fix: bọc `"..."` quanh giá trị `m_Localized` bị thiếu quote, giữ nguyên các escape `\uXXXX`/`\xXX` bên trong (không decode tay, không đổi nội dung). Ví dụ:
```yaml
# Sai
m_Localized: Đến trường
# Đúng
m_Localized: "Đến trường"
```

## F. Bug thường gặp — YAML corruption trong String Table `.asset` (vi/fil)

### F1. Doubled content (junk text sau `m_Localized`)

**Triệu chứng:** Unity hiển thị trống hoặc sai nội dung cho tất cả entry phía sau entry bị lỗi.

**Nguyên nhân:** Khi patch entry bằng regex chỉ replace dòng `m_Localized:` đầu (pattern `[^\n]*\n`) mà entry cũ có nhiều dòng, các dòng còn lại thành YAML garbage trước `m_Metadata:`.

**Phát hiện (True Corruption vs Valid YAML Fold):**
```python
val_part = localized_line.split('m_Localized:')[1].strip()

# TRUE CORRUPTION (cần fix):
# val_part kết thúc bằng '"' → value đã đóng trên dòng 1, junk là remnant
# val_part == "'" → single-quoted bắt đầu bằng newline thật (unwanted leading newline)
if val_part.endswith('"') or val_part == "'":
    is_corrupt = True
else:
    # YAML FOLD hợp lệ — closing quote trên dòng tiếp, Unity parse được → bỏ qua
    is_corrupt = False
```

**Fix — BẮT BUỘC dùng `fix_entry_block` với callable replacer:**
```python
def fix_entry_block(filepath, mid, yaml_val):
    content = open(filepath, encoding='utf-8').read()
    pattern = re.compile(
        rf'(  - m_Id: {mid}\n)(.*?)(?=\n  - m_Id:|\n  references:)',
        re.DOTALL  # match toàn bộ block kể cả newlines
    )
    clean_body = f'    m_Localized: {yaml_val}\n    m_Metadata:\n      m_Items: []'
    def replacer(m):          # callable — KHÔNG dùng string vì re.sub xử lý \n trong string
        return m.group(1) + clean_body
    new_content, count = pattern.subn(replacer, content)
    open(filepath, 'w', encoding='utf-8').write(new_content)
```
> **Tại sao callable?** Nếu dùng string replacement (`rf'\1 {yaml_val}'`), `re.sub` convert `\n` trong `yaml_val` thành newline thật → re-corrupt file.

### F2. YAML multiline trong double-quoted string (vi/fil)

**Quy tắc BẮT BUỘC:** Value có xuống dòng phải viết trên **một dòng duy nhất** với `\n` escape:
```yaml
# ĐÚNG ✓
m_Localized: "Dòng 1\nDòng 2\nDòng 3"

# SAI ✗ — actual newlines trong double-quoted → Unity parse sai, mất entries phía sau
m_Localized: "Dòng 1
Dòng 2"
```
Khi build Python string để ghi vào YAML:
```python
yaml_val = '"' + value.replace('\n', '\\n') + '"'  # \\n trong Python = \n literal trong file
```

### F3. Blank line trong `m_TableData`

**Triệu chứng:** Unity dừng parse tại dòng trống, tất cả entry phía sau không load được.

**Phát hiện:**
```python
in_table = False
for i, line in enumerate(lines, 1):
    if 'm_TableData:' in line: in_table = True
    if in_table and 'references:' in line: in_table = False
    if in_table and line.strip() == '':
        print(f'Blank line at {i}')  # → xóa dòng này
```

### F4. Rich text tag bị corrupt qua Unity Localization Editor UI

**Triệu chứng:** Entry có tags như `<s><s><s>` không có `</s>`, hoặc vi/fil mất nội dung text sau khi GD edit.

**Nguyên nhân:** Unity Localization Editor UI hiển thị **rendered text**, không hiện raw tags. Khi GD cố xóa tag rác, họ select nhầm range và:
- Thêm tag thừa (vd `</size>` nhân đôi)
- Xóa luôn nội dung text phía trước tag rác

**Cách check tag balance:**
```python
def check_tags(val):
    raw = val.strip('"').strip("'").replace('\\n', '\n')
    issues = []
    for tag in ['<b>', '<i>', '<u>', '<s>']:
        close = tag.replace('<', '</')
        if raw.count(tag) != raw.count(close):
            issues.append(f'{tag}:{raw.count(tag)} vs {close}:{raw.count(close)}')
    if len(re.findall(r'<color=', raw)) != raw.count('</color>'):
        issues.append('<color> mismatch')
    # Bỏ qua YAML fold values (first line không kết thúc bằng quote)
    return issues
```

> **Lưu ý:** Với YAML fold (value wrap nhiều dòng), chỉ dòng đầu được load → checker có thể miss tag ở dòng tiếp. Skip check nếu `val` bắt đầu bằng `"` hoặc `'` nhưng không kết thúc bằng quote tương ứng.

**Cách fix:** Edit trực tiếp file `.asset` bằng script, **không** dùng Unity Editor UI để sửa entry có rich text phức tạp.

### F5. Sequence indicator error khi thêm entry vào Shared Data

**Triệu chứng:** `Parser Failure at line N: Unexpected sequence indicator` khi Unity load String Table sau khi thêm key mới vào Shared Data asset.

**Nguyên nhân:** Một số Shared Data file có block table-level `m_Metadata:` (2-space indent, **không** thuộc entry nào) nằm **giữa** entries list và `m_KeyGenerator:`. Script insert trước `m_KeyGenerator:` → entry mới bị đặt SAU block `m_Metadata:` thay vì trong sequence → sequence item (`  - m_Id:`) xuất hiện sau mapping key cùng level → YAML parser fail.

**Cấu trúc an toàn (cấu trúc A):**
```yaml
  - m_Id: NNNN
    m_Metadata:
      m_Items: []
  m_KeyGenerator:        # ← entry mới insert trước đây — OK
```

**Cấu trúc dễ lỗi (cấu trúc B):**
```yaml
  - m_Id: NNNN
    m_Metadata:
      m_Items: []
  m_Metadata:            # ← TABLE-LEVEL (2-space) — phải insert TRƯỚC đây
    m_Items: []
  m_KeyGenerator:        # ← insert trước đây thì SAI → entry nằm sau m_Metadata
```

**Cách phát hiện nhanh:** Kiểm tra file có pattern `\n  m_Metadata:\n    m_Items: \[\]\n  m_KeyGenerator:` không.

**Fix:** Dùng Python pattern 2-case (xem add-localize-keys Bước 4a) — ưu tiên insert trước block `  m_Metadata:\n    m_Items: []\n  m_KeyGenerator:` nếu có, fallback sang `m_KeyGenerator:` nếu không.

**Fix nhanh khi file đã bị corrupt:** Di chuyển các entry bị sai vị trí lên trước `  m_Metadata:` (table-level):
```python
# Repair: move misplaced entries before table-level m_Metadata block
# Tìm và swap thủ công trong file .asset — entries phải nằm trong sequence
```

### F6. `[` ở đầu value gây `Expect ':' between key and value`

**Triệu chứng:** `Parser Failure at line N: Expect ':' between key and value within mapping` khi Unity load String Table sau khi thêm key mới.

**Nguyên nhân:** YAML coi `[` là bắt đầu **flow sequence**. Nếu `m_Localized: [SomeText] rest...` không có dấu `"`, parser xử lý `[SomeText]` thành sequence rồi expect `:` nhưng gặp text thường → fail.

Ví dụ bị lỗi:
```yaml
m_Localized: [Provisional] Spin Plate item - placeholder pending GD.
```

**Fix:**
```yaml
m_Localized: "[Provisional] Spin Plate item - placeholder pending GD."
```

**Phòng tránh (Python):** Hàm `needs_quote()` phải có `[` và `]` trong danh sách special chars — không chỉ `{`, `}`:
```python
specials = ['{', '}', '[', ']', ':', '#', '&', '*', '!', '|', '>', "'", '"', '%', '@', '`']
return any(c in text for c in specials) or text.startswith('-') or text.startswith('?')
```

Cũng cần check `!` ở đầu (YAML tag indicator) và `-` ở đầu (block sequence indicator) — đều cần quote.

## Quy tắc chung
- Luôn xác nhận với user trước khi ghi/sửa file (theo rule global).
- Nếu cần viết code C# hỗ trợ (vd LocalizationManager, key generator), tuân đúng convention: PascalCase/camelCase `_field`, access modifier tường minh, `AppLogger.Log`/`AppLogger.LogError` với prefix `[ClassName][MethodName]`, XML doc `/// <summary>` tiếng Anh, `using NHNEngine.Core;`.
- Không tự bịa ngôn ngữ đích hoặc key convention nếu project đã có convention riêng — ưu tiên pattern có sẵn trong bảng dịch hiện tại.
