---
name: unity-convention-check
description: This skill should be used when the user asks to "kiểm tra convention", "check code chuẩn chưa", "review C# style", "check trước khi commit", or right after writing/modifying any Unity C# script, to verify the code follows the project's mandatory logging and style conventions before it is committed.
version: 1.0.0
---

# Unity Convention Check

Kiểm tra code C#/Unity vừa viết hoặc sửa có tuân thủ đúng convention bắt buộc (định nghĩa trong global CLAUDE.md) hay chưa.

## Khi nào dùng
- Ngay sau khi viết/sửa 1 function hoặc class C# mới.
- Trước khi commit thay đổi Unity.
- Khi user yêu cầu "kiểm tra convention" / "check code chuẩn chưa".

## Checklist phải rà trên từng file đã thay đổi

1. **Naming & modifier**
   - Method/Class: PascalCase.
   - Private field: camelCase, tiền tố `_`.
   - Mọi field/method/property có Access Modifier tường minh (`private`, `public`, `protected`) — không để mặc định.
   - Biến cần chỉnh trong Inspector dùng `[SerializeField]` thay vì để `public`.

2. **Logging**
   - Không còn `Debug.Log` / `Debug.LogError` — phải thay bằng `AppLogger.Log` / `AppLogger.LogError`.
   - Mỗi function mới có `AppLogger.Log("[ClassName][MethodName] ...")` ở ngay đầu thân hàm.
   - Prefix log đúng format `[ClassName][MethodName]`.
   - File có dùng `AppLogger` phải có `using NHNEngine.Core;` ở đầu file.

3. **Error handling**
   - Tác vụ I/O hoặc Network phải bọc trong `try-catch`, lỗi log bằng `AppLogger.LogError`.

4. **Documentation**
   - Mọi method có `/// <summary>` tiếng Anh, kèm `<param>` và `<returns>` nếu có.
   - Mọi field/property có `/// <summary>` tiếng Anh mô tả mục đích.

## Quy trình thực hiện

1. Xác định danh sách file `.cs` vừa thay đổi (dùng `git diff --name-only` nếu là git repo, hoặc dựa vào các file vừa Edit/Write trong phiên).
2. Đọc từng file, rà theo checklist ở trên.
3. Báo cáo dạng danh sách: file:dòng — vi phạm gì.
4. Nếu có vi phạm, hỏi user có muốn tự động sửa không (không tự sửa khi chưa xác nhận, theo rule "Luôn xác nhận trước khi code").
5. Sau khi convention đã sạch, nhắc lại: liệt kê test case (happy path + edge case) cho các hàm mới, và hỏi user có muốn tạo Editor Tool/Inspector Button để test nhanh không.

## Lưu ý
- Không tự ý sửa code khi chưa được user xác nhận.
- Không thêm log/comment thừa vào những hàm không hề thay đổi trong lần commit này.
