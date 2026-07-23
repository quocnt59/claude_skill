---
name: worktree
description: This skill should be used when the user asks to "/worktree", "tạo worktree", "làm feature/fix bug bằng worktree", "dọn worktree", "cleanup worktree", "xoá worktree" — automates creating a new git worktree (with branch + Unity Library/ cache copy) to work on a new feature or bugfix in parallel without disturbing the current working tree, and cleaning it up afterward.
version: 1.0.0
---

# Git Worktree Automation (bombtank_rework)

Tự động hoá việc tạo/dọn git worktree để làm feature mới hoặc fix bug song song với working tree hiện tại, không cần stash/switch branch.

Repo root: `/Users/quocanh/Projects/vn_bombtank_client`. Unity project nằm ở subfolder `bombtank_rework/`. Folder `bombtank_rework/Library` (cache import của Unity, hiện ~20GB) bị gitignore — nếu không copy sang worktree mới, lần đầu mở Unity Editor ở đó sẽ reimport toàn bộ project (rất chậm).

Skill có 2 chế độ, xác định theo yêu cầu user: **A. Tạo worktree mới** (mặc định) hoặc **B. Dọn worktree**.

## A. Tạo worktree mới

### Bước 1 — Xác định loại công việc + tên
1. Hỏi (nếu chưa rõ từ ngữ cảnh): đây là **feature mới** hay **fix bug**?
2. Hỏi tên ngắn gọn, kebab-case (ví dụ `tournament`, `school-login-crash`) → dùng làm phần `<name>` của branch.
3. Suy ra branch name theo convention đang có trong repo (`fix/*`, `works/*` — không dùng `feature/*`):
   - Feature mới → `works/<name>`
   - Fix bug → `fix/<name>`
   - Nếu user tự cho branch name đầy đủ khác convention trên, dùng theo ý user, không ép.

### Bước 2 — Base branch
1. Mặc định gợi ý base = `dev`. Hỏi xác nhận, cho phép đổi (ví dụ hotfix cần base từ `main`).
2. `git fetch origin <base>` trước khi tạo, để branch mới không bị cũ so với remote.

### Bước 3 — Xác định path worktree
- Worktree luôn tạo ra **NGOÀI** repo hiện tại (sibling directory) — tuyệt đối không tạo trong `bombtank_rework/` hay bất kỳ đâu trong working tree đang mở, Unity sẽ hiểu nhầm là project lồng nhau.
- Convention path: `<thư mục cha của repo>/<tên repo>--<branch, thay "/" bằng "-">`.
  Ví dụ repo tại `/Users/quocanh/Projects/vn_bombtank_client`, branch `works/tournament` → path `/Users/quocanh/Projects/vn_bombtank_client--works-tournament`.
- Xác nhận path với user trước khi tạo (có thể đổi tên ngắn hơn nếu muốn).

### Bước 4 — Tạo worktree
```bash
git fetch origin <base>
git worktree add -b <branch> <path> origin/<base>
```
Nếu `<branch>` đã tồn tại local (resume công việc cũ) → bỏ `-b`: `git worktree add <path> <branch>`.

### Bước 5 — Copy `.claude/` (settings, skills)
`.claude/` (chứa `settings.local.json`, `skills/`, `clauderules.md`) không nằm trong gitignore nhưng cũng **chưa được git track** (untracked) → `git worktree add` sẽ KHÔNG mang folder này sang worktree mới, cần copy tay:
```bash
cp -R .claude <path>/.claude
```
Làm bước này ngay sau khi tạo worktree (Bước 4), trước khi mở Unity/Claude Code ở path mới — nếu không, Claude Code ở worktree mới sẽ thiếu skills/settings.

### Bước 6 — Copy Library/ cache (Unity import cache)
Trên macOS + APFS, dùng clone copy-on-write để copy ngay lập tức mà KHÔNG tốn thêm disk (chỉ tốn khi file thực sự đổi sau này):
```bash
cp -Rc bombtank_rework/Library <path>/bombtank_rework/Library
```
- Báo trước cho user vì Library hiện ~20GB — hỏi xác nhận muốn copy hay bỏ qua (chấp nhận Unity reimport chậm ở lần mở đầu) nếu disk đang gần đầy.
- Nếu `cp -c` lỗi (không phải APFS, hoặc 2 path khác volume) → fallback `rsync -a --info=progress2 bombtank_rework/Library/ <path>/bombtank_rework/Library/` (copy thật, tốn disk + có thể vài-vài chục phút tuỳ tốc độ disk, báo trước cho user).
- Không copy `Temp/`, `obj/`, `UserSettings/` — Unity tự sinh lại nhanh, không cần.

### Bước 7 — Kiểm tra & import Firebase package (Auth, Messaging, RemoteConfig)
`Assets/Firebase` bị gitignore (project quy ước: mỗi máy tự import Firebase riêng, không commit binary DLL lên git) → worktree mới thường THIẾU 3 package Firebase cốt lõi cần cho gameplay: **FirebaseAuth**, **FirebaseMessaging**, **FirebaseRemoteConfig**.

1. Kiểm tra đã import chưa bằng marker file (mỗi package tương ứng 1 file `.dll`):
```bash
ls <path>/bombtank_rework/Assets/Firebase/Plugins/Firebase.Auth.dll         # FirebaseAuth
ls <path>/bombtank_rework/Assets/Firebase/Plugins/Firebase.Messaging.dll    # FirebaseMessaging
ls <path>/bombtank_rework/Assets/Firebase/Plugins/Firebase.RemoteConfig.dll # FirebaseRemoteConfig
```
2. Với package nào còn thiếu, import từ `.unitypackage` tương ứng trong `/Users/quocanh/Projects/firebase_unity_sdk/` bằng Unity CLI batch mode (dùng đúng version Editor đọc từ `ProjectSettings/ProjectVersion.txt`, ví dụ `6000.3.14f1`):
```bash
UNITY_VERSION=$(grep 'm_EditorVersion:' <path>/bombtank_rework/ProjectSettings/ProjectVersion.txt | awk '{print $2}')
UNITY_BIN="/Applications/Unity/Hub/Editor/$UNITY_VERSION/Unity.app/Contents/MacOS/Unity"

# Chỉ chạy cho package đang thiếu, ví dụ thiếu cả 3:
for pkg in FirebaseAuth FirebaseMessaging FirebaseRemoteConfig; do
  "$UNITY_BIN" -batchmode -nographics -quit \
    -projectPath "<path>/bombtank_rework" \
    -importPackage "/Users/quocanh/Projects/firebase_unity_sdk/${pkg}.unitypackage" \
    -logFile "<path>/bombtank_rework/import_${pkg}.log"
done
```
- Đây coi như lần mở project đầu tiên bằng batch mode — nhờ đã copy `Library/` ở Bước 6, Unity sẽ KHÔNG phải reimport toàn bộ project từ đầu.
- Mỗi package ~100MB, import mất vài phút — chỉ import package đang thiếu, không import lại package đã có sẵn.
- Sau khi chạy xong, check log file (`import_<pkg>.log`) nếu nghi lỗi (thường do version Unity Editor cài đặt không khớp `ProjectVersion.txt`, hoặc license Unity chưa activate trên máy) — báo lỗi cụ thể cho user, không tự ý retry lặp lại nhiều lần.
- File mới sinh ra trong `Assets/Firebase` là **untracked** (đúng theo `.gitignore` của project) — không cần và không nên `git add` các file này.

### Bước 8 — Thêm/xoá define symbol `DISABLE_FIREBASE` theo kết quả import ở Bước 7
Symbol `DISABLE_FIREBASE` chỉ tồn tại để tránh lỗi compile khi project **thiếu** package Firebase (Bước 7 import lỗi/bị bỏ qua). Sau khi có kết quả import ở Bước 7, kiểm tra lại đủ 3 marker file chưa rồi quyết định:
- **Đủ cả 3 package** (FirebaseAuth, FirebaseMessaging, FirebaseRemoteConfig) → **xoá** symbol `DISABLE_FIREBASE` khỏi tất cả platform (nếu có) — Firebase đã sẵn sàng dùng bình thường, không cần disable nữa.
- **Còn thiếu package nào** → **thêm** symbol `DISABLE_FIREBASE` vào tất cả platform để code không lỗi compile do thiếu Firebase DLL.

```bash
# FIREBASE_COMPLETE=true nếu đủ cả 3 package (Bước 7), false nếu còn thiếu
FIREBASE_COMPLETE=true

python3 - "$FIREBASE_COMPLETE" <<'PY'
import sys
complete = sys.argv[1] == "true"
path = "<path>/bombtank_rework/ProjectSettings/ProjectSettings.asset"
with open(path) as f:
    lines = f.readlines()

out = []
in_block = False
for line in lines:
    if line.rstrip("\n") == "  scriptingDefineSymbols:":
        in_block = True
        out.append(line)
        continue
    if in_block:
        if line.startswith("    ") and not line.startswith("      ") and ":" in line:
            key, _, val = line.partition(":")
            symbols = [s for s in val.strip().split(";") if s]
            if complete:
                symbols = [s for s in symbols if s != "DISABLE_FIREBASE"]
            elif "DISABLE_FIREBASE" not in symbols:
                symbols.append("DISABLE_FIREBASE")
            out.append(f"{key}: {';'.join(symbols)}\n")
            continue
        else:
            in_block = False
    out.append(line)

with open(path, "w") as f:
    f.writelines(out)
PY
```
- Idempotent cả 2 chiều — chạy lại không tạo trùng symbol, xoá cũng không lỗi nếu symbol không tồn tại.
- **Chỉ khi symbol THỰC SỰ được thêm** (case thiếu package) thì `ProjectSettings.asset` mới lệch so với git → đây là tuỳ chỉnh CHỈ DÀNH RIÊNG cho worktree, KHÔNG được commit/push chung với code feature/fix. Đánh dấu `skip-worktree` để git bỏ qua thay đổi này:
```bash
git -C <path> update-index --skip-worktree bombtank_rework/ProjectSettings/ProjectSettings.asset
```
  (Bỏ đánh dấu khi Firebase đã đủ package và symbol đã được xoá, để file này nhận update bình thường từ remote: `git -C <path> update-index --no-skip-worktree bombtank_rework/ProjectSettings/ProjectSettings.asset`.)

### Bước 9 — Báo kết quả
Báo path worktree, branch, base branch, đã copy `.claude/` và Library hay chưa, đã import Firebase package nào (nếu có), và trạng thái `DISABLE_FIREBASE` cuối cùng (đã thêm vì thiếu package, hay đã xoá vì đủ cả 3 — kèm skip-worktree nếu có thêm). Nhắc user mở Unity Hub → Add project → chọn `<path>/bombtank_rework` (mỗi worktree là 1 project riêng, KHÔNG mở project cũ đang chạy song song trỏ nhầm path).

## B. Dọn worktree

### Bước 1 — Xác định worktree cần xoá
1. Chạy `git worktree list` để liệt kê, hỏi user chọn worktree nào (hoặc suy ra nếu chỉ có 1 worktree phụ ngoài repo chính).
2. Không tự xoá worktree chính (repo gốc đang chạy skill).

### Bước 2 — Kiểm tra an toàn trước khi xoá
1. Kiểm tra uncommitted changes trong worktree đó (`git -C <path> status`) — nếu có, cảnh báo rõ, hỏi user muốn commit/push trước hay huỷ bỏ hẳn (KHÔNG tự `git worktree remove --force` khi có thay đổi chưa lưu).
2. Kiểm tra branch đã merge vào base chưa (`git branch --merged <base>` hoặc `git log <base>..<branch> --oneline`) — nếu **chưa merge**, cảnh báo rõ và hỏi user xác nhận thật muốn xoá (có thể mất công đang làm).

### Bước 3 — Xoá worktree
```bash
git worktree remove <path>
```
(Xoá luôn cả `Library/` bên trong path đó, không cần xoá riêng.)

### Bước 4 — Xoá branch (chỉ sau khi user xác nhận đã merge/không cần nữa)
1. Xoá branch local: `git branch -d <branch>` (dùng `-d`, để git tự chặn nếu chưa merge — muốn ép xoá branch chưa merge phải hỏi xác nhận riêng, không tự dùng `-D`).
2. Hỏi thêm: có muốn xoá luôn branch trên remote không (`git push origin --delete <branch>`) — đây là hành động ảnh hưởng shared state, PHẢI xác nhận rõ riêng trước khi chạy, không tự gộp vào bước xoá local.

## Quy tắc chung
- `git worktree add` an toàn/dễ hoàn tác (chỉ tạo checkout mới). `git worktree remove`, `git branch -d/-D`, `git push --delete` có thể mất việc đang làm hoặc ảnh hưởng remote → luôn xác nhận với user trước khi chạy các lệnh này (rule global về hành động khó hoàn tác).
- Không tự đặt tên branch/path khác với convention đã thống nhất mà không hỏi user.
- Không tự dùng `--force` cho `git worktree remove` hay `-D` cho `git branch` — nếu git chặn vì có thay đổi/chưa merge, báo lý do cho user và hỏi cách xử lý, không bypass âm thầm.
