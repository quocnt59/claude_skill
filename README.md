# claude_skill

Kho chứa các Claude Code skill dùng cho project Unity `vn_bombtank_client` (bombtank_rework).

## Cấu trúc

Repo đã được flatten — không còn group-folder (`BoomXSkill/`, `Global/`), mọi skill nằm ngang hàng ở root, mỗi skill là 1 folder chứa `SKILL.md`.

| Skill | Slash-command | Mô tả ngắn |
|---|---|---|
| `create-feature` | `/create-feature [Name]` | Tạo placeholder folder rỗng cho Feature mới dưới `Assets/Features/<Name>/`, không code, không hỏi scope. |
| `update-feature` | `/update-feature [Name]` | Dựng/khôi tục khung Feature đầy đủ (Service + Config SO + UI Window + API + Docs), duy trì `REPORT.md` sống. |
| `end-feature` | `/end-feature [Name]` | Tổng kết một Feature: viết snapshot vào `Editor/ReadMe/<Name>.md`, chạy `unity-convention-check` + `/code-review`. |
| `worktree` | `/worktree` | Tạo/dọn git worktree (kèm copy `Library/` cache) để làm feature/fix bug song song. |
| `unity-convention-check` | — | Kiểm tra code C#/Unity vừa viết có tuân thủ convention log/style bắt buộc chưa. |
| `unity-localization` | — | Tìm & thay hardcoded string, dịch nội dung, validate bảng dịch đa ngôn ngữ. |
| `add-localize-keys` | `/add-localize-keys [TableName] [file_or_folder]` | Thêm key mới vào String Table (4 file: Shared Data + en/vi/fil) và sửa source dùng `AppLocalize`. |

`CLAUDE.md` ở root: convention chung (logging, style) cho các skill Unity tham chiếu tới.

## Đồng bộ skill sang project client

Vì `vn_bombtank_client` không dùng git submodule, skill được đồng bộ 1 chiều bằng script trong `tools/`:

- macOS: `tools/watch-sync-skills.sh` (dùng `fswatch` + `rsync`, cần `brew install fswatch`)
- Windows: `tools/watch-sync-skills.ps1` (dùng `FileSystemWatcher` + `robocopy`)

Cả 2 script **auto-discover** mọi folder ở root repo có chứa `SKILL.md` — không cần khai báo danh sách skill thủ công. Khi thêm skill mới, chỉ cần tạo folder mới với `SKILL.md`, script tự nhận và sync ở lần chạy/lần đổi file tiếp theo.

Đích đồng bộ: `~/Projects/vn_bombtank_client/.claude/skills/` (mirror, xoá file ở đích nếu đã xoá ở nguồn).

Chạy trực tiếp trong terminal, dừng bằng `Ctrl+C`:

```bash
./tools/watch-sync-skills.sh
```
