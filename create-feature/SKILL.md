---
name: create-feature
description: This skill should be used when the user asks to "/create-feature", "tạo folder feature", "tạo khung feature", "scaffold folder cho feature", or wants ONLY the placeholder folder structure created under Assets/Features/<Name>/ — no scope questions, no Plan Mode, no code. Slash-command syntax is strict: `/create-feature [Name]`, e.g. `/create-feature [School]`. Companion of `update-feature` (which does the real scaffolding/code afterward).
version: 1.1.0
---

# Create Feature Placeholder (bombtank_rework)

Tạo bộ khung **folder placeholder rỗng** cho 1 Feature mới dưới `bombtank_rework/Assets/Features/<Name>/`, rồi **dừng lại ngay** — KHÔNG hỏi scope (network/config/UI/unlock), KHÔNG vào Plan Mode, KHÔNG viết bất kỳ file `.cs` nào. Đây là bản rút gọn của `update-feature` (dùng khi user chỉ muốn có sẵn folder để tự làm tay, hoặc để chạy `update-feature` sau ở 1 session khác).

**Vị trí trong mô hình Spec-Driven (Specify→Clarify→Plan→Checklist→Tasks→Analyze→Test→Implement→Converge, xem `update-feature`):** skill này nằm **TRƯỚC bước 1 Specify**, chỉ dựng chỗ đứng (folder rỗng) — không thuộc 9 bước nào cả, không có gate Checklist/Analyze. Toàn bộ 9 bước (kể cả 0.6 Checklist/1.5 Analyze/3.6 Converge) chạy trong `update-feature`, gọi sau khi `create-feature` xong.

## Cú pháp gọi lệnh (bắt buộc khi dùng slash command)

Khi user gọi bằng slash command, CHỈ nhận đúng cú pháp: `/create-feature [Name]` — tên feature đặt trong dấu ngoặc vuông `[ ]`. Ví dụ đúng: `/create-feature [School]`.

- Nếu user gọi bằng câu tự nhiên (không gõ `/create-feature`, ví dụ "tạo folder feature Tournament") → không cần cú pháp `[ ]`, xác định tên theo ngữ cảnh như Bước 1 dưới.
- Nếu gọi bằng slash command nhưng SAI cú pháp (thiếu `[ ]`, thiếu tên trong `[ ]`, hoặc dư ký tự — ví dụ `/create-feature`, `/create-feature School`, `/create-feature (School)`) → KHÔNG tự đoán tên, KHÔNG tự sửa giúp. Trả lời đúng nguyên mẫu sau rồi dừng, không làm gì thêm:
  ```
  Sai cú pháp. Dùng: /create-feature [Name]
  Ví dụ: /create-feature [School]
  ```

## Bước 1 — Xác định tên feature

1. Nếu gọi qua slash command đúng cú pháp ở trên → `<Name>` = nội dung trong `[ ]`. Nếu gọi bằng câu tự nhiên → xác định `<Name>` (PascalCase, ví dụ `Tournament`) từ ngữ cảnh hội thoại; hỏi user nếu chưa rõ — đây là câu hỏi DUY NHẤT skill này được hỏi.
2. Kiểm tra `Assets/Features/<Name>/` đã tồn tại chưa:
   - Nếu **đã tồn tại** → báo cho user cấu trúc hiện có (liệt kê nhanh), KHÔNG ghi đè/tạo lại gì, gợi ý dùng skill `update-feature` để tiếp tục. Dừng ở đây.
   - Nếu **chưa tồn tại** → sang Bước 2.

## Bước 2 — Tạo cấu trúc folder placeholder

**CHỈ tạo folder không phụ thuộc scope** — KHÔNG tạo `Prefabs/`, `SO/`, `Scripts/`, `Scripts/UI/`, `Sprites/` ở đây (các folder này gắn với scope thật — network/config/UI — chưa xác nhận thì không nên có, tránh rác nếu feature cuối cùng không cần; `update-feature` sẽ tự tạo đúng phần cần ở Bước 1 sau khi scope rõ):

```
Assets/Features/<Name>/
  Editor/
    ~Docs/
    ~Fake/
    README.md
```

- Mỗi folder rỗng (`Editor/~Docs/`, `Editor/~Fake/`) đặt kèm 1 file `.gitkeep` trống — git không track được folder rỗng, không có `.gitkeep` thì folder sẽ biến mất khỏi git status/commit tiếp theo.
- `Editor/README.md` — file duy nhất chứa toàn bộ doc sống của feature (không có folder `ReadMe/` riêng, không tách file `API_SPEC.md`/`CONFIG_SCHEMA.md`/`REPORT.md`). Ở bước này CHỈ viết placeholder tối thiểu, KHÔNG tự bịa checklist/scope/mục "API Spec"/"Config Schema"/"Report" (các mục đó gắn với scope thật, để `update-feature` tự bổ sung đúng lúc ở Bước 0.1/Bước 1):
  ```markdown
  # <Name>

  Chưa xác định scope (network/config/UI/unlock...). Folder này mới được tạo placeholder bằng skill `create-feature`.

  Chạy skill `update-feature` để tiếp tục: hỏi scope, đọc docs, Plan Mode, viết code.
  ```

## Bước 3 — Dừng lại

Báo cho user: đã tạo xong placeholder tại `Assets/Features/<Name>/`, danh sách folder đã tạo. KHÔNG tự động chạy tiếp `update-feature` hay bất kỳ bước nào khác — nếu user muốn tiếp tục, họ sẽ tự gọi `update-feature` ở lượt sau (có thể là session khác).

## Quy tắc chung
- Không hỏi bất kỳ câu nào ngoài tên feature ở Bước 1 — không hỏi network/config/UI/unlock/Postman, đó thuộc phạm vi `update-feature`.
- Không vào Plan Mode, không viết file `.cs`, không sửa file nào ngoài `Assets/Features/<Name>/` (không đụng `DesignManager.cs`, `APIManager.cs`, `ConstantDesign.cs`...).
- Không ghi đè feature đã tồn tại — nếu `Assets/Features/<Name>/` đã có, chỉ báo cáo và dừng, không tạo lại.
- Không tự đặt tên feature khác PascalCase hoặc suy đoán tên nếu user chưa nói rõ.
