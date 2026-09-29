# Update QA Checklist

Cập nhật interactive QA checklist artifact cho BoomX: Origins.  
Artifact URL cố định: `https://claude.ai/artifact/SSfp2BfjKDGa8efhvLon2L`

---

## Cú pháp

```
/update-check-list [hành động] [target]
```

**Hành động phổ biến:**
- `/update-check-list add <FeatureName>` — thêm feature mới với test cases
- `/update-check-list remove <FeatureName hoặc GroupName>` — xóa feature/group
- `/update-check-list update <FeatureName>` — cập nhật test cases của feature
- `/update-check-list sync` — đọc doc mới nhất và sync test cases còn thiếu

---

## Quy trình bắt buộc

### Bước 0 — Đọc artifact hiện tại

```
Artifact(action="read", url="https://claude.ai/artifact/SSfp2BfjKDGa8efhvLon2L")
```

Đọc toàn bộ HTML, xác định DATA array hiện tại trước khi làm bất cứ thay đổi nào.

### Bước 1 — Xác định thay đổi cần làm

Dựa vào hành động của user:

| Hành động | Nguồn tham khảo |
|-----------|----------------|
| Thêm feature mới | Đọc file docs tại `bombtank_rework/docs/Features/<Name>.md` hoặc `Assets/Features/<Name>/` |
| Cập nhật test cases | Đọc doc + code hiện tại, tìm bug/pending/missing trong comments |
| Xóa group/feature | Chỉ xóa khỏi DATA array + filter button tương ứng |
| Sync toàn bộ | Scan `Assets/Features/` để tìm feature chưa có trong checklist |

### Bước 2 — Xác nhận trước khi implement

Liệt kê các thay đổi sẽ làm (thêm/xóa/sửa test case nào), hỏi user xác nhận trước khi ghi file.

### Bước 3 — Viết HTML

Scratchpad path:  
```
/private/tmp/claude-501/-Users-quocanh-Projects-vn-bombtank-client/<session-id>/scratchpad/qa_checklist.html
```

Nếu không có scratchpad cũ → dùng `Artifact(action="read")` lấy full HTML, ghi vào file mới ở scratchpad session hiện tại.

Áp dụng thay đổi theo đúng DATA structure (xem phần dưới).

### Bước 4 — Publish

```
Artifact(action="publish", file_path="<path>/qa_checklist.html", url="https://claude.ai/artifact/SSfp2BfjKDGa8efhvLon2L")
```

---

## Cấu trúc DATA array

```javascript
const DATA = [
  {
    group: "UI Features",          // tên group hiển thị
    groupId: "ui",                 // id dùng cho filter button
    features: [
      {
        name: "FeatureName",       // tên feature
        unlock: "Lv12",            // điều kiện unlock
        tests: [
          {
            id: "feat-1",          // id unique, format: <prefix>-<số>
            vi: "Label tiếng Việt",
            en: "Label in English",
            note: "Technical note (always English — function names, API paths, bug refs)"
          },
          // ...
        ]
      }
    ]
  }
];
```

### Groups hiện có

| groupId | Tên hiển thị | Mục đích |
|---------|-------------|----------|
| `ui` | UI Features | Các feature có window/popup riêng |
| `logic` | Logic & Battle | Battle mechanics, stats, combat systems |
| `effects` | Effects & Benefits | Skill effects, buff/debuff, VIP/card benefits |

### Quy tắc đặt id test case

- Prefix lấy từ tên feature (viết tắt): `ach`, `bp`, `vip`, `guild`, `tour`, `fw`, `lw`, `pearl`, `gse`, `peff`, `dc`, `vb`...
- Prefix mới cho feature mới: 2–4 chữ cái viết thường, unique trong toàn bộ DATA
- Số thứ tự liên tục từ 1, không được trùng trong cùng feature
- Format: `<prefix>-<n>` ví dụ `ach-1`, `peff-24`

### Quy tắc viết label

- **`vi`**: tiếng Việt, mô tả hành động test (động từ đầu câu hoặc Subject + động từ)
- **`en`**: dịch tương đương, natural English, không dịch máy từng chữ
- **`note`**: LUÔN tiếng Anh — tên hàm, API path, bug status `[Bug Fixed]`/`[Bug Open]`/`[Pending]`/`[Missing]`
- Với bug/pending: bắt đầu label bằng `[Bug Open]`, `[Pending]`, `[Missing]`, `[⚠️ Sai cơ chế]`, `[⬜ Chưa code]`

### Filter button — khi thêm group mới

Thêm button vào `.filters` div trong HTML:
```html
<button class="filter-btn" data-group="<groupId>" onclick="filterGroup(this)">Group Name</button>
```

---

## Cấu trúc HTML quan trọng

### Language toggle (VI/EN)

```html
<button class="lang-btn active" id="btn-vi" onclick="setLang('vi')">VI</button>
<button class="lang-btn" id="btn-en" onclick="setLang('en')">EN</button>
```

`setLang()` swap `.label-text` content dựa trên `t.vi` / `t.en` từ DATA.  
Label node phải có class `label-text`:
```html
<span class="label-text">${currentLang === 'en' ? t.en : t.vi}</span>
```

### localStorage keys

| Key | Value | Mô tả |
|-----|-------|-------|
| `boomx_qa` | JSON object `{id: status}` | Trạng thái PASS/FAIL/SKIP/untested cho từng test |
| `boomx_theme` | `'light'` hoặc `''` | Theme preference |
| `boomx_lang` | `'vi'` hoặc `'en'` | Language preference |

**KHÔNG được xóa** localStorage keys — state của QA team được lưu ở đây.

---

## Ví dụ — Thêm feature mới

```javascript
// Thêm vào group "ui" features array:
{
  name: "PetSystem",
  unlock: "Lv20",
  tests: [
    {id:"pet-1", vi:"Window_Pet mở được từ menu icon", en:"Window_Pet opens from menu icon",
     note:"ShowPet() → UIConstantKey.PET"},
    {id:"pet-2", vi:"Trang bị pet: stat bonus áp đúng vào combat", en:"Equip pet: stat bonus applied correctly to combat"},
    {id:"pet-3", vi:"[Pending] Pet skill extra slots theo VIP level", en:"[Pending] Pet skill extra slots by VIP level",
     note:"VipPrivileges.pet_skill_extra_slots"}
  ]
}
```

---

## Ví dụ — Xóa group

1. Xóa object `{group: "...", groupId: "xxx", features: [...]}` khỏi DATA array
2. Xóa filter button `<button ... data-group="xxx" ...>`
3. Không xóa localStorage — entries của group cũ không gây hại

---

## Nguồn tham khảo để viết test cases

| Nguồn | Loại thông tin |
|-------|---------------|
| `bombtank_rework/docs/Features/<Name>.md` | Checklist, bug list, pending items |
| `Assets/Features/<Name>/Scripts/` | Implementation status, TODOs trong code |
| `Assets/Features/<Name>/Editor/` | Editor tools, admin tools |
| `Assets/Features/Backend/postman/` | API endpoints, request/response format |
| `Docs/Features/TriggerSkillEffect.md` | Battle trigger effects status |

**Không đọc BE repo** (`/Users/quocanh/Projects/vnboomtank_cfl_workers`) để tìm test case — chỉ dùng client-side docs.

---

## Sau khi hoàn thành

- Báo số test case đã thêm/xóa/sửa
- Nếu thêm feature mới: hỏi user có muốn thêm feature khác không
- Không sync skill này sang repo khác (skill này chỉ update artifact, không phải code)
