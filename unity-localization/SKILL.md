---
name: unity-localization
description: This skill should be used when the user asks to "localize", "dịch game", "thêm ngôn ngữ", "translate string", "thêm bản dịch", "tìm hardcoded string", "kiểm tra localization table", or discusses adding/translating/validating multi-language text in a Unity project.
version: 1.2.0
---

# Unity Localization

Hỗ trợ 3 việc chính liên quan localization trong Unity: (1) tìm & thay hardcoded string, (2) dịch nội dung sang ngôn ngữ khác, (3) validate bảng dịch giữa các ngôn ngữ.

## Bước 0 — Xác định hệ thống đang dùng (luôn làm trước)

Trước khi làm bất kỳ việc gì, xác định project đang dùng backend localization nào:
- `Packages/manifest.json` có `com.unity.localization` → **Unity Localization Package** (String Table Collection, `.asset` dạng String Table).
- Có asset/script tên `I2Languages`, `LanguageSourceData` → **I2 Localization**.
- Có file `.csv`/`.json` dạng key-value theo ngôn ngữ (vd `en.json`, `vi.json`, `Localization.csv`) → **Custom CSV/JSON**.
- Nếu không tìm thấy gì → hỏi user muốn dùng hệ thống nào trước khi tạo mới, không tự chọn hộ.

Sau khi xác định hệ thống, **luôn tự phát hiện danh sách ngôn ngữ thực tế đang có** — không hardcode `en`/`vi`/`fil` hay bất kỳ set cố định nào, vì mỗi project/table có thể khác nhau:
- **Unity Localization Package**: liệt kê locale từ tên file `Assets/Localization/StringTables/<Table>_<locale>.asset`:
  ```bash
  ls "Assets/Localization/StringTables/" | grep -E "_.*\.asset$" | sed -E 's/^.*_(.*)\.asset$/\1/' | sort -u
  ```
- **I2 Localization**: đọc danh sách cột ngôn ngữ trong `LanguageSourceData` (asset hoặc Google Sheet liên kết).
- **Custom CSV/JSON**: liệt kê file theo pattern `<lang>.json`/`<lang>.csv` trong folder localization.

Nếu đang xử lý nhiều Table/Source, so sánh danh sách ngôn ngữ giữa chúng để lập **canonical set** (ngôn ngữ có mặt ở hầu hết Table/Source) — dùng làm baseline cho Bước C bên dưới.

## A. Tìm & thay hardcoded string

**Nếu project có `AppLocalize.cs` + `LocalizeKey.cs` (pattern bombtank_rework):** gọi thẳng skill `add-localize-keys` (slash command `/add-localize-keys [TableName] [file_or_folder]`) để xử lý toàn bộ việc này — skill đó tự quét hardcoded string, sinh key, thêm vào 4 file string table (Shared Data + en + vi + fil), update `LocalizeKey.cs`, và sửa source dùng `AppLocalize`. Không lặp lại thao tác tay ở các bước 1-3 dưới đây.

**Trường hợp khác** (I2 Localization, Custom CSV/JSON, hoặc Unity Localization Package không đi qua `AppLocalize`):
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
0. **Thiếu cả bảng ngôn ngữ (missing StringTable/file)**: so danh sách ngôn ngữ thực tế của Table/Source đang xét (phát hiện ở Bước 0) với canonical set của project — nếu Table này thiếu hẳn 1+ ngôn ngữ (ví dụ project có `en/fil/tr/vi` nhưng Table chỉ có `en/vi`), đây là lỗi **nghiêm trọng hơn** "thiếu key" (thiếu cả file/cột, không chỉ vài entry) — báo riêng, không lẫn với mục 1, và hỏi user có tạo file/cột ngôn ngữ thiếu (rập khuôn từ 1 ngôn ngữ đã có, để trống nội dung) trước khi làm tiếp không.
1. **Thiếu key**: key có ở ngôn ngữ này nhưng thiếu ở ngôn ngữ khác (trong các ngôn ngữ Table đã có file/cột).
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

### F5. Shared Data YAML bị nested sai khi insert nhiều key cùng lúc

**Triệu chứng:** CodeGraph báo `Parser Failure at line XXX: Unexpected sequence indicator`. Entry thứ 2 bị indent 4 spaces thay vì 2, tạo thành child của entry thứ 1; `m_Metadata:` root bị duplicate.

Ví dụ bị lỗi:
```yaml
  - m_Id: 145529058374967309
    m_Key: dou_car_activate_msg
    m_Metadata:
      m_Items: []
    - m_Id: 145529058374967310   ← indent sai (4 spaces)
    m_Key: dou_car_buy_msg
    m_Metadata:
      m_Items: []
    m_Metadata:                  ← duplicate
    m_Items: []
```

**Nguyên nhân:** Dùng `content.replace(anchor, block + anchor, 1)` (chỉ replace lần đầu). Sau lần insert đầu, `block` kết thúc bằng `\n  ` (2 spaces). Khi cộng với `anchor = "  m_Metadata:"`, ra `\n    m_Metadata:` (4 spaces). Lần insert thứ 2 match đúng anchor nhưng đặt sai vị trí relative to entry 1.

**Cách fix đúng — dùng anchor độc nhất:**

```python
# ĐÚNG: với Shared Data, dùng anchor cuối file là m_KeyGenerator (chỉ xuất hiện 1 lần)
def add_shared_data_key(filepath, mid, key):
    content = open(filepath, encoding='utf-8').read()
    block = f'  - m_Id: {mid}\n    m_Key: {key}\n    m_Metadata:\n      m_Items: []\n'
    # Anchor xuất hiện đúng 1 lần → không bị multi-replace
    anchor = '  m_KeyGenerator:'
    if anchor not in content:
        print('WARN: m_KeyGenerator not found')
        return False
    import re
    new_content = re.sub(re.escape(anchor), lambda m: block + m.group(0), content, count=1)
    open(filepath, 'w', encoding='utf-8').write(new_content)
    return True
```

> **⚠️ KHÔNG dùng `m_Metadata:` hay `m_Items:` làm anchor** — chúng xuất hiện trong mỗi entry. Luôn dùng `m_KeyGenerator:` cho Shared Data, `references:` cho locale files.

**Sau khi fix thủ công:** đọc lại vùng bị lỗi để confirm indent đúng trước khi tiếp tục.

## Quy tắc chung
- Luôn xác nhận với user trước khi ghi/sửa file (theo rule global).
- Nếu cần viết code C# hỗ trợ (vd LocalizationManager, key generator), tuân đúng convention: PascalCase/camelCase `_field`, access modifier tường minh, `AppLogger.Log`/`AppLogger.LogError` với prefix `[ClassName][MethodName]`, XML doc `/// <summary>` tiếng Anh, `using NHNEngine.Core;`.
- Không tự bịa ngôn ngữ đích hoặc key convention nếu project đã có convention riêng — ưu tiên pattern có sẵn trong bảng dịch hiện tại.
- **Không hardcode danh sách ngôn ngữ** ở bất kỳ bước nào — luôn tự phát hiện từ file/cột thực tế (theo Bước 0). Nếu phát hiện Table/Source thiếu hẳn 1 ngôn ngữ so với phần còn lại của project, phải báo rõ và hỏi user trước khi tiếp tục, không tự bỏ qua trong im lặng.
