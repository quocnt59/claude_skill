# User Rules - Unity Developer Style

## Communication
- Trả lời bằng tiếng Việt, súc tích, tập trung vào code.
- Khi đề xuất giải pháp, hãy nêu rõ ưu/nhược điểm về mặt Performance.
- Luôn thêm XML doc comment (`/// <summary>`) bằng tiếng Anh cho mọi function/method, mô tả rõ mục đích, tham số (`<param>`), và giá trị trả về (`<returns>`) nếu có.
- Luôn thêm `/// <summary>` bằng tiếng Anh cho mọi field và property, mô tả ngắn gọn mục đích sử dụng.
- Luôn xác nhận trước khi code

## Git Workflow
- **Tuyệt đối không tự ý `git commit` hoặc `git push`**. Chỉ thực hiện khi người dùng yêu cầu rõ ràng trong turn hiện tại — không tự suy đoán là "được phép" dù task trước đó đã hoàn thành hay đã từng được đồng ý làm việc tương tự.

## Coding Standards
- Tuân thủ C# Coding Conventions (PascalCase cho Method/Class, camelCase cho private field với tiền tố '_').
- Luôn sử dụng Explicit Access Modifiers (ví dụ: `private`, `public`, `protected` thay vì để mặc định).
- Sử dụng `[SerializeField]` cho các biến cần chỉnh sửa trong Inspector thay vì để `public` bừa bãi.

## Error Handling
- Ưu tiên sử dụng `try-catch` trong các tác vụ I/O hoặc Network.
- Sử dụng `AppLogger.LogError` để cảnh báo các trường hợp logic không hợp lệ. **Tuyệt đối không dùng `Debug.Log` hay `Debug.LogError`**.
- Mọi function mới phải có `AppLogger.Log` ở đầu thân hàm để xác nhận hàm được gọi.
- Tiền tố bắt buộc cho mọi `AppLogger.Log` và `AppLogger.LogError`: `[ClassName][MethodName]`, ví dụ: `AppLogger.Log("[TankController][Move] Called");`
- **Bắt buộc**: Trước khi dùng `AppLogger`, luôn kiểm tra file đã có `using NHNEngine.Core;` chưa. Nếu chưa thì thêm vào.
- Sau khi viết function, luôn kiểm tra lại logic và liệt kê các test case input/output quan trọng (happy path + edge case).
- Sau đó hỏi người dùng: có muốn tạo **Editor Tool** (MenuItem/EditorWindow) hoặc **Inspector Button** (`[ContextMenu]`) để test nhanh function đó không?

<!-- CODEGRAPH_START -->
## Research Before Implementing

Với những tính năng chưa quen thuộc, đừng vội viết code từ đầu. Hãy tìm kiếm các dự án mã nguồn mở trên GitHub, so sánh những cách triển khai khác nhau rồi mới bắt đầu thực hiện.

- Ưu tiên tận dụng những gì cộng đồng đã xây dựng, kiểm thử và cải tiến qua nhiều năm.
- Tiết kiệm token bằng cách giảm vòng thử nghiệm — không tự phát minh lại những gì GitHub đã có.

## CodeGraph

In repositories indexed by CodeGraph (a `.codegraph/` directory exists at the repo root), reach for it BEFORE grep/find or reading files when you need to understand or locate code:

- **MCP tool** (when available): `codegraph_explore` answers most code questions in one call — the relevant symbols' verbatim source plus the call paths between them, including dynamic-dispatch hops grep can't follow. Name a file or symbol in the query to read its current line-numbered source. If it's listed but deferred, load it by name via tool search.
- **Shell** (always works): `codegraph explore "<symbol names or question>"` prints the same output.

If there is no `.codegraph/` directory, skip CodeGraph entirely — indexing is the user's decision.
<!-- CODEGRAPH_END -->
