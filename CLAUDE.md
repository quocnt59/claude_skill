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
