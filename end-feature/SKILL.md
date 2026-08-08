---
name: end-feature
description: This skill should be used when the user asks to "/end-feature", "kết thúc feature", "tổng kết feature", "sumup feature", "hoàn thành feature", or wants to wrap up work on a Feature scaffolded by the `update-feature` skill — summarizing everything done into `Editor/ReadMe/<Name>.md`, running `unity-convention-check`, and running `/code-review` on the whole feature. Slash-command syntax is strict: `/end-feature [Name]`, e.g. `/end-feature [School]`.
version: 1.0.0
---

# End Feature Sumup (bombtank_rework)

Companion của skill `update-feature`. Dùng khi user muốn tổng kết lại một phiên làm việc (hoặc toàn bộ) cho một Feature dưới `Assets/Features/<Name>/` — viết báo cáo snapshot ra `Editor/ReadMe/<Name>.md`, chạy convention check và `/code-review` trên toàn bộ feature.

Đây là **báo cáo snapshot tại thời điểm gọi skill**, khác với `Editor/ReadMe/README.md` (doc sống, cập nhật checklist liên tục theo skill `update-feature`). Không xoá/thay README.md — chỉ đọc để lấy thông tin.

## Cú pháp gọi lệnh (bắt buộc khi dùng slash command)

Khi user gọi bằng slash command, CHỈ nhận đúng cú pháp: `/end-feature [Name]` — tên feature đặt trong dấu ngoặc vuông `[ ]`. Ví dụ đúng: `/end-feature [School]`.

- Nếu user gọi bằng câu tự nhiên (không gõ `/end-feature`, ví dụ "tổng kết feature Tournament") → không cần cú pháp `[ ]`, xác định tên theo ngữ cảnh như Bước 0 dưới.
- Nếu gọi bằng slash command nhưng SAI cú pháp (thiếu `[ ]`, thiếu tên trong `[ ]`, hoặc dư ký tự — ví dụ `/end-feature`, `/end-feature School`, `/end-feature (School)`) → KHÔNG tự đoán tên, KHÔNG tự sửa giúp. Trả lời đúng nguyên mẫu sau rồi dừng, không làm gì thêm:
  ```
  Sai cú pháp. Dùng: /end-feature [Name]
  Ví dụ: /end-feature [School]
  ```

## Bước 0 — Xác định feature

1. Nếu gọi qua slash command đúng cú pháp ở trên → `<Name>` = nội dung trong `[ ]`. Nếu gọi bằng câu tự nhiên → xác định `<Name>` từ ngữ cảnh hội thoại hoặc hỏi user nếu chưa rõ.
2. Kiểm tra `Assets/Features/<Name>/` có tồn tại không. Nếu không tồn tại → báo user, không tự bịa feature.
3. Đọc `Assets/Features/<Name>/Editor/ReadMe/README.md` nếu có — lấy phần "Trả lời Bước 0.4" và "Checklist tiến trình" làm nguồn tham chiếu (feature này scaffold bằng skill `update-feature` hay không, biết được scope: có network/config/UI gì).
   - Nếu README chưa có checklist (feature cũ, không qua `update-feature`) → vẫn tiếp tục, chỉ dựa vào Bước 1 (quét code thật) làm nguồn chính.

## Bước 1 — Thu thập thay đổi thực tế (nguồn sự thật là code, không phải checklist)

Checklist trong README.md có thể lỗi thời — luôn đối chiếu với code/asset thật trước khi viết báo cáo:

1. Liệt kê toàn bộ file dưới `Assets/Features/<Name>/` (`Prefabs/`, `SO/`, `Scripts/`, `Scripts/UI/`, `Sprites/`, `Editor/~Docs/`, `Editor/~Fake/`, `Editor/ReadMe/`, `Editor/Generate<Name>UI.cs` nếu có).
2. Chạy `git status`/`git diff --stat` cho các file wiring nằm NGOÀI folder feature nhưng liên quan (do skill `update-feature` bước 2b.3/3 có sửa các file này):
   - `Assets/Scripts/Controller/DesignManager.cs`
   - `Assets/Scripts/Generated/ConstantDesign.cs`
   - `Assets/Scripts/Networks/API/APIManager.cs`
   - `Assets/Scripts/UI/UIManager.Window.cs`
   - `Assets/Engine/Scripts/Core/AppLocalize.cs`
   - `Assets/Scripts/Controller/MainMenuController.cs`
   - `Assets/Scripts/Generated/UIConstants.cs`, `Assets/Scripts/Generated/LocalizeKey.cs` (chỉ đọc để biết `UIConstantKey.<NAME>`/`LocalizeKey.Table.<NAME>` đã tồn tại chưa, không sửa — file generated thật).
3. Nếu có `git log`, lấy luôn danh sách commit liên quan (theo path filter `Assets/Features/<Name>/`) để biết mốc thời gian, nhưng KHÔNG bắt buộc — nếu chưa commit gì thì dựa vào working tree diff.
4. Đối chiếu với `Editor/ReadMe/API_SPEC.md` (nếu có Postman collection ở `Editor/~Docs/<Name>.postman_collection.json`) — endpoint nào đã implement thật trong `APIClient.<Name>.cs`, endpoint nào BE có nhưng client chưa dùng.
5. Kiểm tra riêng 2 phần Claude tự động hoá ở `update-feature` (Bước 3.1/3.2):
   - `SO/<Name>ConfigSO.asset` đã tồn tại chưa, và nếu có thì `.asset.meta` đã được Unity sinh chưa (báo hiệu user đã mở Unity refresh sau khi Claude viết asset) — chưa có `.meta` nghĩa là user chưa refresh Unity.
   - `Editor/Generate<Name>UI.cs` đã tồn tại chưa, và `Prefabs/Window_<Name>.prefab` đã được tạo (đã chạy MenuItem) hay chưa.

## Bước 2 — Viết `Editor/ReadMe/<Name>.md`

Tạo (hoặc cập nhật nếu đã tồn tại — không tạo trùng file) `Assets/Features/<Name>/Editor/ReadMe/<Name>.md` với cấu trúc:

```markdown
# <Name> — Tổng kết

## Tổng quan
<Lấy từ README.md: mục đích, scope>

## Trạng thái
<Done toàn bộ / Đang dở — còn N mục Pending, xem chi tiết dưới>

## Đã implement
### Service & Logic
- `Scripts/<Name>Service.cs` — <mô tả ngắn các method chính>

### Config (nếu có)
- `Scripts/<Name>ConfigSO.cs` — mapping JSON `Designs/ServerConstant/<name>_config.json`
- `SO/<Name>ConfigSO.asset`: đã tồn tại chưa, Unity đã refresh sinh `.asset.meta` chưa, đã gán vào `DesignManager` chưa (đối chiếu Bước 3.1 của `update-feature`)
- Wiring `DesignManager.cs`: field `<name>Config`, `DesignsList`, switch `SyncDesign`, unlock property `<Name>Enable`

### UI (nếu có)
- `Scripts/UI/Window_<Name>.cs`, `Editor/Generate<Name>UI.cs` (đã có chưa), `Prefabs/Window_<Name>.prefab` (đã chạy MenuItem sinh prefab chưa, đã tinh chỉnh tay theo mockup ở `Editor/~Fake/` chưa), `UIConstantKey.<NAME>` (đã sinh: có/chưa), wrapper `UIManager.Window.cs.Show<Name>()`

### API layer (nếu có)
- `APIClient.<Name>.cs`: danh sách endpoint đã implement (liệt kê const URL)
- `<Name>APIService.cs`, `<Name>Response.cs`
- Đăng ký `APIManager.cs`

### Localization (nếu có)
- Table `<NAME>` — locale đã có: <_vi/_en/_fil...>
- `AppLocalize.GetString<Name>()`: đã thêm chưa

### Startup wiring
- `MainMenuController.FirstGetAPI()`: đã gọi `<Name>Service.Instance.InitService()` chưa

## Còn thiếu / Pending
<Liệt kê từ checklist README.md các mục còn [ ], kèm lý do nếu biết (ví dụ "chờ BE trả key trong GetConstants()")>

## Convention check
<Kết quả chạy unity-convention-check ở Bước 3 — điền sau khi chạy>

## Code review
<Kết quả chạy /code-review ở Bước 4 — danh sách finding (nếu có) kèm mức effort đã chạy, hoặc "sạch">

## Ghi chú khác
<Rủi ro đã biết, ví dụ const tạm trong ConstantDesign.cs sẽ bị BuildDesignConstant() ghi đè, endpoint Postman có nhưng chưa dùng...>
```

Điền nội dung dựa trên dữ liệu THẬT thu thập ở Bước 1 — không suy đoán, không tự khai đã Done nếu chưa xác minh trong code.

## Bước 3 — Chạy `unity-convention-check`

1. Gọi skill `unity-convention-check` trên toàn bộ file `.cs` đã thay đổi liên quan tới feature (trong `Assets/Features/<Name>/` và các file wiring ở Bước 1.2 nếu có sửa).
2. Copy kết quả (danh sách vi phạm hoặc "sạch") vào mục "Convention check" trong `<Name>.md`.
3. Theo rule của `unity-convention-check`: KHÔNG tự sửa vi phạm khi chưa được user xác nhận — chỉ báo cáo trong doc và hỏi user có muốn sửa không.

## Bước 4 — Chạy `/code-review` toàn bộ feature

1. Gọi skill `code-review` với phạm vi toàn bộ file thuộc feature — file trong `Assets/Features/<Name>/` (Scripts/SO/UI) và các file wiring ở Bước 1.2 nếu có sửa (`DesignManager.cs`, `APIManager.cs`, `UIManager.Window.cs`, `AppLocalize.cs`, `MainMenuController.cs`), không chỉ diff của lần gọi gần nhất — feature có thể đã commit qua nhiều session trước.
2. Mức effort: `medium` cho feature nhỏ (chỉ Service/Config), `high` nếu có network/UI phức tạp — tuỳ độ lớn feature.
3. Copy danh sách finding (hoặc "sạch") vào mục "Code review" trong `<Name>.md`.
4. Theo rule của `code-review`: KHÔNG tự `--fix` khi chưa được user xác nhận — chỉ báo cáo trong doc và hỏi user có muốn sửa finding nào không.

## Bước 5 — Đồng bộ lại README.md

Nếu trong lúc thu thập ở Bước 1 phát hiện checklist trong `Editor/ReadMe/README.md` bị lỗi thời (mục đã Done nhưng chưa tick, hoặc ngược lại), cập nhật lại `[x]`/`[ ]` cho đúng thực tế — README.md là nguồn mà skill `update-feature` dùng để resume ở lần gọi sau, phải giữ chính xác.

## Quy tắc chung
- Đây là skill tổng kết/báo cáo — KHÔNG tự sửa code để "hoàn thiện" các mục Pending. Nếu muốn làm tiếp phần thiếu, dùng lại skill `update-feature`.
- Nguồn sự thật luôn là code thật (git diff, file tồn tại hay không), không phải checklist cũ trong README.md — nếu hai bên lệch nhau, tin code thật và sửa lại README.md (Bước 5).
- Không tạo `<Name>.md` trùng lặp cho mỗi lần gọi — cập nhật (ghi đè có kiểm soát) file cũ nếu đã tồn tại, xác nhận với user trước khi ghi đè nếu nội dung cũ có phần user tự viết thêm tay (không phải do skill sinh ra).
