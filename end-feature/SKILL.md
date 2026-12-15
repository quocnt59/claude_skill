---
name: end-feature
description: This skill should be used when the user asks to "/end-feature", "kết thúc feature", "tổng kết feature", "sumup feature", "hoàn thành feature", or wants to wrap up work on a Feature scaffolded by the `update-feature` skill — summarizing everything done into mục "Tổng kết" của `Editor/README.md`, running `unity-convention-check`, and running `/code-review` on the whole feature. Slash-command syntax is strict: `/end-feature [Name]`, e.g. `/end-feature [School]`.
version: 1.1.0
---

# End Feature Sumup (bombtank_rework)

Companion của `update-feature`. Tổng kết 1 phiên (hoặc toàn bộ) làm việc cho Feature dưới `Assets/Features/<Name>/` — viết snapshot vào mục **"Tổng kết"** trong `Editor/README.md` (file duy nhất, không tạo file mới), chạy convention check và `/code-review` toàn feature.

**Vị trí trong mô hình Spec-Driven (Specify→Clarify→Plan→Checklist→Tasks→Analyze→Test→Implement→Converge, xem `update-feature`):** skill này là bản **Converge (bước 9) mở rộng** — `update-feature` tự chạy Converge ngắn ở Bước 3.6 mỗi lần gọi (so code vs Docs, lặp lại Bước 2 nếu thiếu); `end-feature` là Converge **sâu hơn + tường minh hơn**, gọi tay khi muốn chốt hẳn 1 giai đoạn: ngoài so code-vs-docs (Bước 1-2 dưới) còn chạy thêm `unity-convention-check` (Bước 3) và `/code-review` toàn feature (Bước 4) — 2 việc Bước 3.6 của `update-feature` không làm.

"Tổng kết" là **snapshot tại thời điểm gọi** — ghi đè mỗi lần. Các mục khác (Checklist, Mô tả feature, Changelog, Danh sách function, Bugs) là doc sống do `update-feature` quản lý — skill này chỉ đọc, không sửa (trừ Bước 5, sync lại checklist lỗi thời).

## Cú pháp gọi lệnh (bắt buộc khi dùng slash command)

Khi user gọi bằng slash command, CHỈ nhận đúng cú pháp: `/end-feature [Name]` — tên feature đặt trong dấu ngoặc vuông `[ ]`. Ví dụ đúng: `/end-feature [School]`.

- Nếu user gọi bằng câu tự nhiên (không gõ `/end-feature`, ví dụ "tổng kết feature Tournament") → không cần cú pháp `[ ]`, xác định tên theo ngữ cảnh như Bước 0 dưới.
- Nếu gọi bằng slash command nhưng SAI cú pháp (thiếu `[ ]`, thiếu tên trong `[ ]`, hoặc dư ký tự — ví dụ `/end-feature`, `/end-feature School`, `/end-feature (School)`) → KHÔNG tự đoán tên, KHÔNG tự sửa giúp. Trả lời đúng nguyên mẫu sau rồi dừng, không làm gì thêm:
  ```
  Sai cú pháp. Dùng: /end-feature [Name]
  Ví dụ: /end-feature [School]
  ```

## Bước 0 — Xác định feature

1. Xác định `<Name>` (từ `[ ]` hoặc ngữ cảnh, hỏi nếu chưa rõ).
2. Kiểm tra `Assets/Features/<Name>/` tồn tại — không tự bịa feature.
3. Đọc `Editor/README.md` nếu có — lấy "Trả lời Bước 0.4" + "Checklist tiến trình" làm tham chiếu scope.
   - Còn folder cũ `Editor/ReadMe/` (chưa qua `update-feature` migrate) → đọc tạm file trong đó, không tự migrate — báo user, gợi ý chạy `update-feature` migrate trước.
   - README chưa có checklist (feature cũ) → vẫn tiếp tục, dựa vào Bước 1 (quét code thật) làm nguồn chính.

## Bước 1 — Thu thập thay đổi thực tế (nguồn sự thật là code, không phải checklist)

Checklist có thể lỗi thời — luôn đối chiếu code/asset thật trước khi viết báo cáo:

1. Liệt kê file dưới `Assets/Features/<Name>/` (`Prefabs/`, `SO/`, `Scripts/`, `Scripts/UI/`, `Sprites/`, `Editor/~Docs/`, `Editor/~Fake/`, `Editor/README.md`, `Editor/Generate<Name>UI.cs` nếu có).
2. `git status`/`git diff --stat` cho file wiring NGOÀI folder feature (do `update-feature` 2b.3/3 sửa):
   - `DesignManager.cs`, `ConstantDesign.cs`, `APIManager.cs`, `UIManager.Window.cs`, `MainMenuController.cs`
   - `UIConstants.cs` (chỉ đọc `UIConstantKey.<NAME>` đã tồn tại chưa, không sửa — generated).
3. Có `git log` → lấy commit liên quan (path filter `Assets/Features/<Name>/`) biết mốc thời gian, không bắt buộc — chưa commit thì dùng working tree diff.
4. Đối chiếu "API Spec" trong `Editor/README.md` với Postman collection chung (`Assets/Features/Backend/postman/VNBoomTank.postman_collection.json`, lọc theo feature) — endpoint nào đã implement thật, endpoint BE có mà client chưa dùng.
5. Kiểm tra 2 phần tự động hoá ở `update-feature` (3.1/3.2):
   - `SO/<Name>ConfigSO.asset` tồn tại chưa, `.asset.meta` đã sinh chưa (chưa có = user chưa refresh Unity).
   - `Editor/Generate<Name>UI.cs` và `Prefabs/Window_<Name>.prefab` đã tạo chưa (đã chạy MenuItem).

## Bước 2 — Viết mục "Tổng kết" trong `Editor/README.md`

Thêm (hoặc ghi đè nếu đã tồn tại — không tạo file mới, không nhân bản mục) mục **"Tổng kết"** vào cuối `Assets/Features/<Name>/Editor/README.md`, theo cấu trúc. Riêng "Convention check"/"Code review": đọc lại danh sách cũ trong "Tổng kết" hiện có trước khi ghi đè — finding cũ đã fix thì sửa tại chỗ `[Open]` → `[<ngày fix>] [Fixed]` (đổi cả ngày); finding mới thêm dòng `[<ngày hôm nay>] [Open]`.

```markdown
## Tổng kết
<Ghi ngày snapshot, ví dụ "(cập nhật <YYYY-MM-DD>)">

### Trạng thái
<Done toàn bộ / Đang dở — còn N mục Pending, xem chi tiết dưới>

### Đã implement
#### Service & Logic
- `Scripts/<Name>Service.cs` — <mô tả ngắn các method chính>

#### Config (nếu có)
- `Scripts/<Name>ConfigSO.cs` — mapping JSON `Designs/ServerConstant/<name>_config.json`
- `SO/<Name>ConfigSO.asset`: tồn tại/`.asset.meta` đã sinh/gán `DesignManager` chưa (đối chiếu 3.1)
- Wiring `DesignManager.cs`: field `<name>Config`, `DesignsList`, switch `SyncDesign`, unlock `<Name>Enable`

#### UI (nếu có)
- `Window_<Name>.cs`, `Generate<Name>UI.cs`, `Prefabs/Window_<Name>.prefab` (đã chạy MenuItem/tinh chỉnh mockup chưa), `UIConstantKey.<NAME>`, wrapper `Show<Name>()`

#### API layer (nếu có)
- `APIClient.<Name>.cs`: danh sách endpoint đã implement (liệt kê const URL)
- `<Name>APIService.cs`, `<Name>Response.cs`
- Đăng ký `APIManager.cs`

#### Startup wiring
- `MainMenuController.FirstGetAPI()`: đã gọi `<Name>Service.Instance.InitService()` chưa

### Còn thiếu / Pending
<Liệt kê từ "Checklist tiến trình" phía trên trong README.md các mục còn [ ], kèm lý do nếu biết (ví dụ "chờ BE trả key trong GetConstants()")>

### Convention check
<"Sạch — không có vi phạm" nếu không có finding, hoặc liệt kê từng dòng>
- [<YYYY-MM-DD>] [Open] <vi phạm> — <file/dòng>
- [<YYYY-MM-DD>] [Fixed] <vi phạm đã fix> (ngày = ngày fix)

### Code review
<Mức effort đã chạy ở Bước 4. "Sạch" nếu không có finding, hoặc liệt kê từng dòng>
- [<YYYY-MM-DD>] [Open] <finding> — <file/dòng>
- [<YYYY-MM-DD>] [Fixed] <finding đã fix> (ngày = ngày fix)

### Ghi chú khác
<Rủi ro đã biết, ví dụ const tạm trong ConstantDesign.cs sẽ bị BuildDesignConstant() ghi đè, endpoint Postman có nhưng chưa dùng...>
```

Điền nội dung dựa trên dữ liệu THẬT thu thập ở Bước 1 — không suy đoán, không tự khai đã Done nếu chưa xác minh trong code.

## Bước 3 — Chạy `unity-convention-check`

1. Gọi skill trên file `.cs` đã đổi (feature + wiring Bước 1.2 nếu có sửa).
2. Cập nhật mục "Convention check" trong "Tổng kết" theo format `[<ngày>] [Open]`/`[<ngày fix>] [Fixed]` (xem cách xử lý finding cũ ở Bước 2) — "sạch" nếu không có finding.
3. KHÔNG tự sửa vi phạm khi chưa được user xác nhận — chỉ báo cáo, hỏi user.

## Bước 4 — Chạy `/code-review` toàn bộ feature

1. Gọi `code-review` phạm vi toàn bộ file feature (Scripts/SO/UI) + wiring Bước 1.2 nếu có sửa, không chỉ diff lần gọi gần nhất.
2. Effort: `medium` (feature nhỏ) / `high` (network/UI phức tạp).
3. Cập nhật mục "Code review" trong "Tổng kết" theo format `[<ngày>] [Open]`/`[<ngày fix>] [Fixed]` — "sạch" nếu không có finding.
4. KHÔNG tự `--fix` khi chưa được user xác nhận — chỉ báo cáo, hỏi user.

## Bước 5 — Đồng bộ lại README.md

Checklist lỗi thời (Done chưa tick, hoặc ngược lại) → cập nhật `[x]`/`[ ]` đúng thực tế — README.md là nguồn `update-feature` resume, phải giữ chính xác.

## Quy tắc chung
- Skill tổng kết/báo cáo — KHÔNG tự sửa code để "hoàn thiện" Pending. Muốn làm tiếp → dùng `update-feature`.
- Nguồn sự thật là code thật, không phải checklist cũ — lệch nhau thì tin code thật, sửa lại README (Bước 5).
- KHÔNG tạo file mới — chỉ `Editor/README.md`. Mỗi lần gọi, ghi đè mục "Tổng kết" (không nhân bản) — xác nhận user trước khi ghi đè nếu "Tổng kết" cũ có phần user viết tay.
