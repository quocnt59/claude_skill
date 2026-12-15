---
name: update-feature
description: This skill should be used when the user asks to "/update-feature", "tạo feature mới", "cập nhật feature", "update feature", "scaffold feature", "thêm feature mới cho project", or wants to bootstrap/continue work on a gameplay Feature module (Service + Config SO + UI Window + API layer + Docs) under Assets/Features in this Unity project. Slash-command syntax is strict: `/update-feature [Name]`, e.g. `/update-feature [School]`. Maintains a living `Docs/Features/<Name>.md` (feature description, checklist, function list, bugs, changelog) as the single source of truth throughout the work.
version: 1.1.0
---

# Feature Scaffolder & Updater (bombtank_rework)

Dựng khung Feature mới dưới `bombtank_rework/Assets/Features/<Name>/`, theo convention chuẩn **School** — KHÔNG copy lỗi từ Guild (`Scrpits/`), Wedding (`Textures/`, `.idea` rác), DoubleCard (thiếu `Scripts/UI`), Auction (thiếu `SO/`).

Root: `bombtank_rework/Assets/Features`.

Chỉ cần folder rỗng, chưa muốn quyết scope → dùng `create-feature` thay thế. Feature đã có từ `create-feature` (README stub, chưa checklist) → Bước -1 xử lý như lần đầu, tiếp tục từ 0.2.

Doc sống của feature = **1 file duy nhất** `Docs/Features/<Name>.md` (không folder `ReadMe/`, không tách `API_SPEC.md`/`CONFIG_SCHEMA.md`/`REPORT.md` — cấu trúc ở Bước 1). Feature cũ còn `Editor/ReadMe/` hoặc `Editor/README.md` tách rời → Bước -1 tự migrate.

**Gọi lại nhiều lần cho cùng feature là bình thường.** Mỗi lần gọi PHẢI resume: không hỏi lại, không ghi đè, không lặp bước đã Done.

## Quy trình Spec-Driven (áp dụng cho mọi feature)

Skill này theo mô hình 9 bước Specify → Clarify → Plan → Checklist → Tasks → Analyze → Test → Implement → Converge. Map vào các Bước dưới đây:

| # | Bước Spec-Driven | Map vào | Ai làm / Ai duyệt |
|---|---|---|---|
| 1 Specify | 0.1–0.2 (Overview, đọc docs có sẵn) | AI viết → user (PO) duyệt ở 0.4/0.5 |
| 2 Clarify | 0.4 (hỏi phần còn thiếu) | AI hỏi → user trả lời |
| 3 Plan | 0.5 (Plan Mode) | AI lên kế hoạch → user duyệt qua `ExitPlanMode` |
| 4 Checklist | 0.6 — **mới** | AI tự soát, không hỏi trừ khi phát hiện thiếu/mơ hồ thật sự |
| 5 Tasks | Bước 1 + mục "Checklist tiến trình" trong Docs | AI tự chia việc thành các bước 2a/2b/2c/2d/3.x |
| 6 Analyze | 1.5 — **mới** | AI tự soát chéo, không hỏi trừ khi phát hiện mâu thuẫn |
| 7 Test | **Bỏ qua** (project chưa có convention Unit Test tự động cho feature) — giữ nguyên quy tắc cuối skill: liệt kê test case tay (happy path + edge case) sau mỗi function mới, hỏi user có muốn tạo Editor Tool/ContextMenu test nhanh | — |
| 8 Implement | Bước 2 (code) | AI code, user review qua diff |
| 9 Converge | 3.6 — **mới** | AI tự so sánh code đã viết với Docs, lặp tới khi khớp |

**Loop:** Checklist (4) hoặc Analyze (6) phát hiện thiếu/lệch nghiêm trọng (không tự suy đoán được) → quay lại 0.4 hỏi lại user, không tự bịa. Converge (9) phát hiện code còn thiếu so với Docs → quay lại Bước 2 làm tiếp, không tự khai Done.

## Paths cố định

| Vai trò | Path |
|---|---|
| Client project root | `/Users/quocanh/Projects/vn_bombtank_client/bombtank_rework` |
| Feature docs | `Docs/Features/<Name>.md` |
| Feature assets | `bombtank_rework/Assets/Features/<Name>/` |
| **BE repo** | `/Users/quocanh/Projects/vnboomtank_cfl_workers` (**READ-ONLY** — chỉ đọc để review/so sánh, tuyệt đối không tự ý sửa) |
| Postman source (BE) | `/Users/quocanh/Projects/vnboomtank_cfl_workers/docs/postman/VNBoomTank.postman_collection.json` |
| Postman dest (Client) | `bombtank_rework/Assets/Features/Backend/postman/VNBoomTank.postman_collection.json` |
| Swagger (Dev) | `https://dev-game-base.boomxorigins.com/` |
| Design JSON | `Designs/ServerConstant/<name>_config.json` |

## Cú pháp gọi lệnh (bắt buộc khi dùng slash command)

Khi user gọi bằng slash command, CHỈ nhận đúng cú pháp: `/update-feature [Name]` — tên feature đặt trong dấu ngoặc vuông `[ ]`. Ví dụ đúng: `/update-feature [School]`.

- Nếu user gọi bằng câu tự nhiên (không gõ `/update-feature`, ví dụ "cập nhật feature Tournament") → không cần cú pháp `[ ]`, xác định tên theo ngữ cảnh như Bước -1 dưới.
- Nếu gọi bằng slash command nhưng SAI cú pháp (thiếu `[ ]`, thiếu tên trong `[ ]`, hoặc dư ký tự — ví dụ `/update-feature`, `/update-feature School`, `/update-feature (School)`) → KHÔNG tự đoán tên, KHÔNG tự sửa giúp. Trả lời đúng nguyên mẫu sau rồi dừng, không làm gì thêm:
  ```
  Sai cú pháp. Dùng: /update-feature [Name]
  Ví dụ: /update-feature [School]
  ```

## Bước -1 — Kiểm tra trạng thái đã có (luôn làm đầu tiên)

1. Xác định `<Name>` (từ `[ ]` hoặc suy ra ngữ cảnh). Kiểm tra `Assets/Features/<Name>/` đã tồn tại chưa.
2. **Chưa tồn tại** → chạy từ Bước 0 bình thường.
3. **Đã tồn tại** → migrate docs cũ về `Docs/Features/<Name>.md` nếu chưa làm:
   - **Có `Editor/ReadMe/`** (scaffold cũ — nhiều file tách rời):
     1. Đọc hết file trong `Editor/ReadMe/`.
     2. Gộp vào `Docs/Features/<Name>.md` theo cấu trúc Bước 1 — giữ nguyên nội dung thật, chỉ đổi heading. 3 mục `Bug phát hiện`/`Bug còn lại`/`Bug đã fix` cũ → gộp `Bugs` với status `Open`/`Open`/`Fixed`, thêm `[ngày]` đầu dòng (lấy ngày đã ghi trong nội dung cũ nếu có, không có thì ghi `[không rõ ngày]`).
     3. File `<Name>.md` (snapshot `end-feature` cũ) → gộp vào mục `Notes` (giữ cấu trúc con, hạ heading 1 cấp). File lạ khác → di chuyển flat lên `Editor/`, không merge.
     4. Xoá `Editor/ReadMe/` và `Editor/README.md` nếu có (xoá tường minh từng file, không `rm -rf`).
     5. Báo user: đã migrate.
   - **Có `Editor/README.md`** (1 file đơn cũ):
     1. Đọc nội dung.
     2. Gộp vào `Docs/Features/<Name>.md` theo cấu trúc Bước 1.
     3. Xoá `Editor/README.md`.
     4. Báo user: đã migrate.
   - **Không có cả hai** → kiểm tra `Docs/Features/<Name>.md` đã có chưa:
     - **Có** → dùng thẳng.
     - **Không có** → tạo mới theo cấu trúc Bước 1 (suy ra từ file code thật).
4. Đọc `Docs/Features/<Name>.md` (Checklist, Overview, Danh sách function, Phần chưa làm, Bugs status `Open`) để nắm nhanh, không đọc lại toàn bộ code:
   - Báo user đang resume: Done/Pending/bug còn lại — bug liên quan phần sắp làm thì nhắc trước.
   - KHÔNG hỏi lại câu Bước 0.4 đã có trả lời trong docs.
   - Docs chưa có checklist (feature cũ) → quét file thật (`<Name>Service.cs`, `SO/`, `Window_<Name>.cs`, `APIClient.<Name>.cs`...) suy ra trạng thái, bổ sung checklist + mục Report, không dựng lại changelog cũ.
   - Chỉ hỏi mục thực sự chưa có câu trả lời.
   - Pending cần quyết định kiến trúc mới, chưa qua Plan Mode → lặp Bước 0.5 riêng phần đó. Pending chỉ tiếp tục plan đã approve → code thẳng.
5. Chỉ làm đúng phần Pending theo "Thứ tự đề xuất" — không chạy lại từ đầu.
6. Mỗi bước xong (code hoặc tay) → tick `[x]` checklist trong `Docs/Features/<Name>.md` + thêm dòng vào bảng `Changelog` ngay.
7. Phát hiện bug → thêm dòng `Bugs` `[<YYYY-MM-DD>] [Open]` (hoặc `[<YYYY-MM-DD>] [Fixed]` nếu fix luôn — ngày = ngày fix).

## Bước 0 — Setup + hiểu feature trước khi hỏi hoặc code (chỉ áp dụng phần chưa xong)

### 0.0 — Đồng bộ Postman collection chung (LUÔN chạy, mọi lần gọi)

Trước khi đọc collection ở bước nào (0.2, 0.4, 2d...), copy đè:
- Nguồn: `/Users/quocanh/Projects/vnboomtank_cfl_workers/docs/postman/VNBoomTank.postman_collection.json`
- Đích: `bombtank_rework/Assets/Features/Backend/postman/VNBoomTank.postman_collection.json`

Ghi đè nội dung, giữ path/tên file, KHÔNG đụng `.meta` (Unity giữ GUID). Không truy cập được nguồn → bỏ qua, dùng file sẵn có, không chặn tiến trình.

### 0.1 — Tạo root + Editor/~Docs + Editor/~Fake + docs file (nếu chưa có)

Tạo `Assets/Features/<Name>/`, `Editor/~Docs/`, `Editor/~Fake/` nếu chưa có — folder trống, không rủi ro.
- `Docs/Features/<Name>.md` — file duy nhất chứa doc sống (ngoài Unity project tree, không cần `.meta`). Tạo ở bước này nếu Bước -1 chưa tạo/migrate.
- `Editor/~Docs/` — design doc riêng (`.docx`...) nếu có. **Không copy Postman collection vào đây** — dùng chung file tại `Assets/Features/Backend/postman/`.
- `Editor/~Fake/` — UI mockup từ art, dùng làm reference (Bước 2c, 3.2), không phải asset thật.
- Tiền tố `~` (khác hậu tố `~` mới bị Unity ignore) không chặn import — Unity vẫn sinh `.meta` bình thường. Chỉ lưu ý: copy file đã có `.meta` từ nơi khác vào thì phải xoá `.meta` cũ, tránh trùng GUID.
- **KHÔNG tạo `Editor/README.md`** — doc sống đã chuyển sang `Docs/Features/<Name>.md`.

**CHƯA** tạo `Prefabs/`, `SO/`, `Scripts/`, `Scripts/UI/`, `Sprites/` — các folder này tạo ở Bước 1 sau khi scope rõ và plan approve.

### 0.2 — Đọc docs sẵn có, rồi hỏi phần thiếu

Tự đọc trước, không hỏi lại: `Docs/Features/<Name>.md`, `Editor/~Docs/`, Postman collection chung (lọc theo feature), JSON config thật ở `Designs/ServerConstant/<name>_config.json`. Docs ưu tiên hơn suy đoán.

Chỉ hỏi những điểm docs KHÔNG trả lời được:
- Có tài liệu ở nơi khác (Notion, file design riêng...)? Xin file gốc, copy vào `Editor/~Docs/` — không tự bịa nếu user chỉ mô tả bằng lời.
- Art đã có UI mockup chưa? Có thì copy vào `Editor/~Fake/`. Chưa có thì ghi rõ trong `Docs/Features/<Name>.md`, không tự vẽ.

### 0.4 — Hỏi clarify phần còn thiếu

Dựa trên 0.2, chỉ hỏi điểm CHƯA rõ (bỏ câu đã có trả lời):
1. **Tên feature** (PascalCase) → tên folder/class/prefix.
2. **State/network?** → cần `<Name>Service` (`IFeature`) + `APIClient.<Name>.cs`/`<Name>APIService`.
3. **Config JSON từ server?** → cần `<Name>ConfigSO` (`DesignSO`).
4. **UI?** Window toàn màn (`BaseUIGroup`) hay Popup.
5. **Điều kiện unlock?** — KHÔNG tự bịa, không mặc định tái dùng `BuildingType` feature khác.
6. **BE đã đăng ký endpoint trong collection chung chưa?** Lọc Postman collection chung theo feature. Chưa có → đối chiếu Swagger; cả 2 chưa có → dừng theo gate Bước 2d, không tự bịa.

Chưa rõ scope và docs không trả lời được → hỏi lại, không tự suy đoán.

### 0.5 — Plan Mode

Đủ thông tin (0.1–0.4) → **EnterPlanMode**: folder còn thiếu (Bước 1), file Bước 2 sẽ viết (tuỳ scope), thứ tự thực hiện, việc Bước 3 cần user làm tay. Chờ `ExitPlanMode` rồi mới sang Bước 1. Plan chưa approve → không code, dù feature nhỏ.

### 0.6 — Checklist (AI tự soát spec đủ rõ)

Sau khi plan được approve, trước khi tạo folder (Bước 1): tự đọc lại "Overview" + "Trả lời Bước 0.4" trong `Docs/Features/<Name>.md` cùng plan vừa approve, tự hỏi:
- Mỗi mục 0.4 (state/network, config JSON, UI, điều kiện unlock, Postman) đã có câu trả lời cụ thể, không còn mơ hồ chưa?
- Có mục nào plan giả định ngầm nhưng chưa thực sự được user xác nhận không?

Đủ rõ → ghi 1 dòng ngắn xác nhận, sang Bước 1. Phát hiện thiếu/mơ hồ thật sự (không tự suy đoán được) → quay lại 0.4 hỏi lại, không tự bịa để chạy tiếp.

## Bước 1 — Tạo cấu trúc thư mục còn thiếu (theo School + Docs)

Root, `~Docs/`, `~Fake/`, docs file đã tạo ở 0.1. Plan approve ở 0.5 → tạo folder còn lại theo scope:

```
Assets/Features/<Name>/
  Prefabs/
  SO/
  Scripts/
  Scripts/UI/ 
  Sprites/
  Editor/
    ~Docs/
      <Name>.docx   (design doc riêng nếu có — Postman collection dùng chung, không đặt ở đây)
    ~Fake/
      <ảnh UI mockup từ art>

Docs/Features/<Name>.md   ← doc sống duy nhất (tạo ở 0.1)
```
Chỉ tạo folder đúng scope Bước 0.4 (không SO thì bỏ `SO/`). Phần đã có từ 0.1–0.2 → chỉ bổ sung, không ghi đè.

### Nội dung `Docs/Features/<Name>.md` (file duy nhất — không tách file con)

Gộp tổng quan + checklist + API spec + config schema + report vào 1 file, theo thứ tự mục sau (xoá mục không áp dụng, VD không network thì bỏ "API Spec"):

```markdown
# <Name>

## Overview
<Mục đích feature, scope, điều kiện unlock — súc tích, dùng được làm tài liệu kỹ thuật công khai>

**Files liên quan:**
- `Assets/Features/<Name>/Scripts/<Name>Service.cs`
- `Assets/Features/<Name>/Scripts/<Name>ConfigSO.cs` (nếu có)
- `Assets/Features/<Name>/Scripts/UI/Window_<Name>.cs` (nếu có)
- `Assets/Networks/API/APIClient.<Name>.cs` (nếu có)

## Trả lời Bước 0.4 (không hỏi lại)
- Network/State: <có/không>
- Config JSON: <có/không>
- UI: <Window/Popup/không>
- Điều kiện unlock: <mô tả>
- Postman collection từ BE: <có/chưa có>

## Checklist tiến trình
(Chi tiết "làm sao" cho mỗi bước xem trong skill `update-feature` — bỏ dòng không áp dụng)
- [ ] Bước 0.1: Setup root/~Docs/~Fake + tạo docs file
- [ ] Bước 0.2: Đọc docs + xác nhận nguồn còn thiếu
- [ ] Bước 0.5: Plan Mode approve
- [ ] Bước 0.6: Checklist — AI tự soát spec đủ rõ trước khi code
- [ ] Bước 1: Tạo folder theo scope
- [ ] Bước 1.5: Analyze — AI tự soát chéo Overview/0.4/Checklist tiến trình
- [ ] Bước 2a: <Name>Service.cs
- [ ] Bước 2b: <Name>ConfigSO.cs + wiring DesignManager/ConstantDesign (bỏ nếu không có config)
- [ ] Bước 2c: Window_<Name>.cs + Generate<Name>UI.cs (bỏ nếu không có UI)
- [ ] Bước 2d: API layer — APIClient/APIService/Response (bỏ nếu không có network)
- [ ] Bước 3.1: SO asset + gán DesignManager + Import xác nhận (bắt buộc)
- [ ] Bước 3.2: UI prefab + tinh chỉnh + UIPrefabManagerSO + Generate Constant
- [ ] Bước 3.3: ShowXxx() wrapper
- [ ] Bước 3.4: Đăng ký APIManager
- [ ] Bước 3.5: Gọi InitService() trong MainMenuController
- [ ] Bước 3.6: Converge — so code thật với Docs, lặp tới khi khớp

## API Spec
<Danh sách endpoint + request/response mẫu — chỉ có mục này nếu feature có network>

## Config Schema
<Cấu trúc JSON config + mapping sang field C# — chỉ có mục này nếu có `<Name>ConfigSO`>

## Changelog
| Date & Time | Author | Summary |
|---|---|---|
| <YYYY-MM-DD HH:MM> | Claude | <Mô tả ngắn: bước nào, file nào, thay đổi gì> |

## Current State
WIP — <liệt kê những gì đã làm, những gì còn Pending>

## Phần chưa làm
<Mục Pending còn lại trong checklist, kèm lý do nếu biết (chờ BE, chờ user...)>

## Danh sách function
### Scripts/<Name>Service.cs
- `MethodName()` — <mô tả ngắn 1 dòng: làm gì, gọi từ đâu>

### Scripts/<Name>ConfigSO.cs (nếu có)
- `MethodName()` — <mô tả ngắn>

### Scripts/UI/Window_<Name>.cs (nếu có)
- `MethodName()` — <mô tả ngắn, đánh dấu riêng các `OnButtonXxx()` là handler UI>

### Networks/API/APIClient.<Name>.cs, <Name>APIService.cs (nếu có)
- `MethodName()` — <endpoint gọi tới, method HTTP>

## Bugs
- [<YYYY-MM-DD>] [Open] <mô tả bug, file/dòng liên quan, đang làm bước nào> — <lý do chưa fix>
- [<YYYY-MM-DD>] [Fixed] <mô tả bug, cách fix> (ngày = ngày fix)

## Notes
<Ràng buộc quan trọng, workaround, quyết định thiết kế không hiển nhiên — bỏ mục nếu không có>
```

Xoá mục/dòng không áp dụng. Tick `[x]` checklist ngay khi xong. Mục "API Spec" dựa trên Postman collection chung thật (lọc theo feature, không đoán field).

File là log sống, cập nhật liên tục mỗi lần gọi. Cập nhật ngay khi có phát sinh: xong việc → thêm dòng `Changelog` + tick checklist; thêm/đổi method → cập nhật `Danh sách function` (chỉ liệt kê method đã viết thật); scope đổi → cập nhật `Overview`; phát hiện bug → thêm dòng `Bugs` `[<ngày>] [Open]`; fix → sửa tại chỗ thành `[<ngày fix>] [Fixed]`. Không tự khai đã fix/Done khi chưa verify.

### Nội dung `Editor/~Docs/`
- **Không đặt Postman collection ở đây** — đọc chung từ `Assets/Features/Backend/postman/VNBoomTank.postman_collection.json` (lọc theo feature). Chưa có endpoint → ghi "chưa có trong collection chung" ở mục "API Spec" trong `Docs/Features/<Name>.md`, không tự bịa.
- `<Name>.docx` (design doc khác nếu có): giữ nguyên không sửa.

### Nội dung `Editor/~Fake/`
- Ảnh mockup từ art (Figma/PNG/JPG) — reference khi viết `Window_<Name>.cs` (2c) và dựng prefab (3.2), KHÔNG phải sprite thật.
- Giữ nguyên file gốc, không chỉnh sửa/crop. Chưa có mockup → ghi rõ trong `Docs/Features/<Name>.md`, không tự vẽ.
- Unity tự sinh `.meta` bình thường (xem Bước 0.1) — chỉ tránh copy kèm `.meta` cũ để không trùng GUID.

### 1.5 — Analyze (AI tự soát chéo trước khi code)

Sau khi tạo folder (Bước 1), trước khi viết file đầu tiên ở Bước 2: tự soát chéo "Overview"/"Trả lời Bước 0.4"/"Checklist tiến trình" trong `Docs/Features/<Name>.md` có nhất quán với nhau không — ví dụ 0.4 trả lời "có network" nhưng Checklist tiến trình thiếu dòng Bước 2d, hoặc "có config" nhưng thiếu Bước 2b.

Lệch do thiếu sót khi soạn checklist (tự sửa được, không đổi scope) → tự bổ sung/sửa lại Checklist tiến trình cho khớp, ghi 1 dòng ngắn báo đã tự sửa. Lệch do mâu thuẫn thật sự về scope (không tự suy đoán được) → quay lại 0.4 hỏi lại user, không tự quyết.

## Bước 2 — Code Claude viết được trực tiếp (an toàn, review qua diff)

Các file dưới đây KHÔNG phụ thuộc vào asset/addressable nên viết ngay được. Giữ đúng convention CLAUDE.md: PascalCase/camelCase `_field`, access modifier tường minh, `AppLogger.Log`/`AppLogger.LogError` prefix `[ClassName][MethodName]`, XML doc tiếng Anh, try-catch cho I/O/network, `using NHNEngine.Core;`.

### 2a. `Scripts/<Name>Service.cs` — Singleton + IFeature

Interface gốc (`Assets/Features/Service/IFeature.cs`):
```csharp
public interface IFeature
{
    void InitService();
    void Initialize();
    void Clear();
}
```
`Singleton<T>` (`Assets/Engine/Scripts/Utils/Singleton.cs`, `NHNEngine.Core`): `Instance` tự khởi tạo qua reflection, gọi `Initialize()`. Override `Initialize()`/`Clear()` khi cần.

Skeleton:
```csharp
using NHNEngine.Core;

public class <Name>Service : Singleton<<Name>Service>, IFeature
{
    public void InitService()
    {
        AppLogger.Log("[<Name>Service][InitService] Called");
        if (!DesignManager.Instance.<Name>Enable) return;
        // GetState(true).Forget(); nếu cần fetch state khi vào game
    }

    public override void Initialize()
    {
        base.Initialize();
        AppLogger.Log("[<Name>Service][Initialize] Called");
    }

    public override void Clear()
    {
        AppLogger.Log("[<Name>Service][Clear] Called");
    }
}
```
Nếu có network, mọi call bọc try-catch + `UIManager.Instance.ShowLoadingScreen()/HideLoadingScreen()` trong `finally` (xem `SchoolService.CancelOffer` làm mẫu).

### 2b. `Scripts/<Name>ConfigSO.cs` — DesignSO + wiring `DesignManager.cs` (chỉ nếu có config JSON)

Claude viết trực tiếp file `.cs` thuần (không Editor GUI), user review qua diff.

#### 2b.1 — Đọc JSON nguồn thật (không tự bịa field)

File JSON ở repo root, **ngoài** `bombtank_rework/`: `Designs/ServerConstant/<name>_config.json`. Đọc trước khi viết struct:
- Có file → map 1:1 key JSON sang field C# cùng tên (snake_case, giữ nguyên — bắt buộc vì parser dùng đúng tên field).
- Chưa có file → hỏi user JSON mẫu/field trước, không đoán.
- Object lồng → tách `struct` riêng (`<Name><NestedKey>`, theo cách `SchoolConfigSO.cs` tách `SchoolReward`/`SchoolMail`...). Mỗi field có `/// <summary>` (suy từ tên/giá trị mẫu; hỏi lại nếu không rõ).

#### 2b.2 — Viết `<Name>ConfigSO.cs`

**Newtonsoft.Json qua `Parser<T>()`/`ToJson()`** (`Assets/Scripts/Utils/UnityUtils.cs`, `Engine.Utils`), KHÔNG `JsonUtility`. Theo mẫu `SchoolConfigSO.cs`:
```csharp
using System;
using Engine.Utils;
using Newtonsoft.Json;
using NHNEngine.Core;
using Sirenix.OdinInspector;
using UnityEngine;

[Serializable]
public struct <Name>Config
{
    /// <summary>...</summary>
    public string some_field; // tên/field thật lấy từ JSON, không tự bịa

    /// <summary>...</summary>
    [TableList] public <Name>SomeItem[] some_list; // nếu JSON có array of object
}

[CreateAssetMenu(fileName = "<Name>ConfigSO", menuName = "Scriptable Objects/Design/<Name>/<Name>ConfigSO")]
public class <Name>ConfigSO : DesignSO
{
    /// <summary>Parsed <name> configuration data.</summary>
    public <Name>Config config;

    /// <inheritdoc/>
    public override void SyncDesign(string content)
    {
        AppLogger.Log("[<Name>ConfigSO][SyncDesign] Called");
        config = content.Parser<<Name>Config>();
#if UNITY_EDITOR
        SaveAsset();
#endif
    }

    /// <inheritdoc/>
    protected override void ExportJson()
    {
        AppLogger.Log("[<Name>ConfigSO][ExportJson] Called");
        WriteToFile(config.ToJson(jsonIsPretty ? Formatting.Indented : Formatting.None));
    }

    /// <inheritdoc/>
    protected override void ImportJson()
    {
        AppLogger.Log("[<Name>ConfigSO][ImportJson] Called");
        var json = ReadFile();
        if (string.IsNullOrEmpty(json)) return;
        try
        {
            config = json.Parser<<Name>Config>();
        }
        catch (Exception e)
        {
            AppLogger.LogError($"[<Name>ConfigSO][ImportJson] Failed to parse JSON: {e.Message}");
        }
    }
}
```
`[CreateAssetMenu]` giữ như đường lùi thủ công; flow chính ở Bước 3.1 là Claude tự viết `SO/<Name>ConfigSO.asset` trực tiếp.

#### 2b.3 — Tự động wiring vào `DesignManager.cs` (`Assets/Scripts/Controller/DesignManager.cs`)

Code C# thuần, Claude sửa trực tiếp bằng Edit:
1. Thêm field cạnh các field feature khác:
   ```csharp
   [FoldoutGroup("<Name>")] public <Name>ConfigSO <name>Config;
   ```
2. Thêm key vào `DesignsList` (list được `SyncDesign()` xử lý, không phải generated):
   ```csharp
   ConstantDesign.<Name>Config,
   ```
3. Thêm case vào dispatch `SyncDesign(string key, string content, bool writeFile = true)`, cạnh case `School`:
   ```csharp
   case ConstantDesign.<Name>Config: <name>Config?.SyncDesign(content); break;
   ```
4. Điều kiện unlock đã xác nhận ở 0.4 → thêm property (không copy `BuildingType` feature khác):
   ```csharp
   public bool <Name>Enable => /* điều kiện đã xác nhận ở Bước 0.4 */;
   ```

#### 2b.4 — Const `ConstantDesign.<Name>Config` (`Assets/Scripts/Generated/ConstantDesign.cs`)

**Đọc kỹ trước khi sửa:** file này bị `DesignManager.BuildDesignConstant()` (Editor-only, chạy khi `SyncDesign()` + toggle `buildConstant`) **ghi đè toàn bộ** theo key server trả về — không có generator riêng.
- BE đã đăng ký `<name>_config.json` trên server → const tự xuất hiện, không cần thêm tay.
- BE CHƯA đăng ký → thêm tạm để compile:
  ```csharp
  public const string <Name>Config = "<name>_config.json";
  ```
  Cảnh báo user: dòng này sẽ bị xoá ở lần sync kế tiếp nếu server vẫn chưa trả key → lỗi compile lại. Ghi chú vào `Docs/Features/<Name>.md` (mục Notes).

Xong 2b.1–2b.4 → cập nhật mục "Config Schema" trong `Docs/Features/<Name>.md`.

### 2c. `Scripts/UI/Window_<Name>.cs` + Prefab UI (BaseUIGroup)

Prefab UI có nhiều GameObject/component lồng nhau — KHÔNG viết tay YAML. Claude viết 1 **Editor script dùng Unity API dựng hierarchy** (`Prefabs/Window_<Name>.prefab`), Unity tự serialize khi user chạy 1 lần trong Editor.

#### 2c.1 — Thiết kế hierarchy UI (trước khi viết code)

Dựa trên `Docs/Features/<Name>.md` ("Overview"/"API Spec") và mockup `Editor/~Fake/` (nếu có) → lên danh sách khối UI (title/list/nút/input), tên theo convention (`btnXxx`/`txtXxx`/`imgXxx`/`listXxx` — xem `Window_School.cs`), nhóm `[FoldoutGroup]` hợp lý. Chưa có mockup → thiết kế tối giản theo docs, không tự sáng tác thêm chức năng ngoài scope 0.4.

#### 2c.2 — `Window_<Name>.cs`

`BaseUIGroup : BaseUIElement`. Override `Initialize(string key)`/`SetData(IUIData uiData)`, gọi `base.*` trước. Field theo convention `Window_School.cs` (public field, `[FoldoutGroup]`, nút qua `OnButtonXxx()` gắn tay vào `onClick` trong Inspector — KHÔNG `AddListener` trong code):
```csharp
using Engine.Scripts.UI;
using NHNEngine.Core;
using Sirenix.OdinInspector;
using TMPro;
using UnityEngine.UI;

public class Window_<Name> : BaseUIGroup
{
    [FoldoutGroup("Buttons")] public Button btnClose;
    [FoldoutGroup("Texts")] public TMP_Text txtTitle;
    // ...các field khác theo hierarchy đã thiết kế ở 2c.1

    private <Name>Service service => <Name>Service.Instance;

    public override void Initialize(string key)
    {
        base.Initialize(key);
        AppLogger.Log("[Window_<Name>][Initialize] Called");
    }

    public override void SetData(IUIData uiData)
    {
        base.SetData(uiData);
        AppLogger.Log("[Window_<Name>][SetData] Called");
    }

    public void OnButtonClose()
    {
        AppLogger.Log("[Window_<Name>][OnButtonClose] Called");
        OnClose();
    }
}
```

#### 2c.3 — `Editor/Generate<Name>UI.cs` (Editor script tự dựng prefab)

1 MenuItem dựng hierarchy đã thiết kế ở 2c.1 bằng Unity API (`GameObject`/`AddComponent`/`RectTransform`, KHÔNG YAML tay), gán field public trên `Window_<Name>`, lưu thành prefab:
```csharp
using UnityEditor;
using UnityEngine;
using UnityEngine.UI;
using TMPro;

public static class Generate<Name>UI
{
    private const string DefaultFontPath = "Assets/Fonts/Inter_24pt-SemiBold SDF/Inter_24pt-SemiBold SDF.asset";

    [MenuItem("Tools/New Feature/<Name>/Generate UI Prefab")]
    public static void Generate()
    {
        AppLogger.Log("[Generate<Name>UI][Generate] Called");
        var font = AssetDatabase.LoadAssetAtPath<TMP_FontAsset>(DefaultFontPath);

        var root = new GameObject("Window_<Name>", typeof(RectTransform));
        var rootRect = root.GetComponent<RectTransform>();
        rootRect.anchorMin = Vector2.zero;
        rootRect.anchorMax = Vector2.one;
        rootRect.offsetMin = rootRect.offsetMax = Vector2.zero;

        var window = root.AddComponent<Window_<Name>>(); // tự thêm UITransition qua [RequireComponent]

        // Ví dụ dựng 1 title text — lặp lại pattern này cho từng field đã thiết kế ở 2c.1
        var titleGO = new GameObject("Text_Title", typeof(RectTransform));
        titleGO.transform.SetParent(root.transform, false);
        var titleText = titleGO.AddComponent<TextMeshProUGUI>();
        titleText.font = font; // PHẢI dùng font project (hỗ trợ dấu tiếng Việt), không để trống (mặc định LiberationSans SDF không có dấu)
        titleText.text = "<Name>";
        window.txtTitle = titleText;

        // ... dựng tiếp các GameObject khác (button/list/image) theo 2c.1, gán field tương ứng vào `window`

        var prefabPath = $"Assets/Features/<Name>/Prefabs/Window_<Name>.prefab";
        PrefabUtility.SaveAsPrefabAsset(root, prefabPath);
        Object.DestroyImmediate(root);
        AppLogger.Log($"[Generate<Name>UI][Generate] Saved to {prefabPath}");
    }
}
```
Lưu ý:
- Đặt trong `Assets/Features/<Name>/Editor/` (Editor-only).
- KHÔNG dùng ảnh mockup `Editor/~Fake/` làm sprite thật — để `Image.sprite = null`/màu placeholder, note cần gán sprite thật từ `Sprites/` sau.
- `Button` chỉ tạo component + label, KHÔNG `AddListener` trong generator — user gắn `OnButtonXxx()` vào `onClick` trong Inspector (đúng 2c.2).
- KHÔNG tự gán `transition`/preset `UITransition` — để user chọn tay ở 3.2.
- MenuItem chỉ dựng bản thô — pixel-perfect vẫn cần tinh chỉnh tay ở 3.2.

### 2d. API layer (chỉ nếu feature gọi server — đối chiếu với Postman collection chung của project)

**Bắt buộc trước khi viết `APIClient.<Name>.cs`/`<Name>APIService.cs`/`<Name>Response.cs` — cả 2 điều kiện, thiếu 1 là KHÔNG viết:**
1. **Có nguồn thật**: Postman collection chung (`Assets/Features/Backend/postman/VNBoomTank.postman_collection.json`, lọc theo feature) và/hoặc Swagger UI dev (`https://dev-game-base.boomxorigins.com/`). Cả 2 đều chưa có endpoint → KHÔNG bịa URL/field — dừng, báo user, xin xác nhận.
2. **User đã đồng ý** danh sách endpoint + field cụ thể sắp viết (duyệt riêng, tách biệt approve plan tổng ở 0.5). Chưa đồng ý → dừng chờ, không viết trước.

`APIClient.<Name>.cs` (partial class, namespace `Networks.API`) — theo mẫu `APIClient.School.cs` (đã qua gate ở trên):
```csharp
using System;
using Cysharp.Threading.Tasks;
using Networks.API.Responses;
using Proyecto26;

namespace Networks.API
{
    public partial class APIClient
    {
        private const string <Name>StateUrl = "/api/protected/v1/<name>/state";

        /// <summary>Fetches the current <name> feature state.</summary>
        public UniTask<<Name>StateResponse> <Name>StateGet(string uid, string accessToken)
        {
            var tcs = new UniTaskCompletionSource<<Name>StateResponse>();
            var url = GetEndpointUrl(GameKey, <Name>StateUrl);
            if (string.IsNullOrEmpty(url)) { tcs.TrySetException(new Exception("<Name>StateGet: empty URL")); return tcs.Task; }
            var req = BuildRequestHelper(url, accessToken, uid);
            req.DebugFile = "<Name>StateGet";
            RestClient.Get<<Name>StateResponse>(req).Then(r => { Log($"<Name>StateGet: {r.ToJson()}"); tcs.TrySetResult(r); })
                .Catch(e => Catch(tcs, e, "<Name>StateGet failed", true));
            return tcs.Task;
        }
    }
}
```

`Services/<Name>APIService.cs` — theo mẫu `SchoolAPIService.cs`:
```csharp
using Cysharp.Threading.Tasks;
using Networks.API.Responses;

namespace Networks.API
{
    public class <Name>APIService : APIServiceBase
    {
        public <Name>APIService(APIClient api, ITokenProvider tokens) : base(api, tokens)
        {
        }

        /// <summary>Fetches the current <name> feature state.</summary>
        public UniTask<<Name>StateResponse> <Name>StateGet()
        {
            return WithAuth((id, tk) => api.<Name>StateGet(id, tk));
        }
    }
}
```

`Responses/<Name>Response.cs` — theo mẫu `SchoolResponse.cs`:
```csharp
using System;

namespace Networks.API.Responses
{
    [Serializable]
    public class <Name>StateResponse : BaseAPIResponse
    {
        [Serializable]
        public class Data
        {
            // fields — khớp với response mẫu trong Postman collection
        }

        public Data data;
    }
}
```

Xong `APIClient.<Name>.cs` → cập nhật mục "API Spec" trong `Docs/Features/<Name>.md`: endpoint đã implement, đánh dấu endpoint BE có mà client chưa dùng hoặc ngược lại.

## Bước 3 — Việc cần user thao tác trong Unity Editor

Cần mở Unity vì đụng addressable/asset lớn nhiều feature tham chiếu (`DesignManager.asset`, `UIPrefabManagerSO`) — tự sửa mù dễ vỡ reference. 3.1/3.2 đã tự động phần lớn qua code Bước 2, phần còn lại user tự làm tay:

1. Tạo asset `SO/<Name>ConfigSO.asset` — Claude tự viết, chỉ cần 1 mốc tay lấy GUID:
   1. **(Tay, nhẹ)** Mở Unity 1 lần để compile `<Name>ConfigSO.cs` (2b.2) → sinh `.cs.meta` chứa GUID. Báo Claude khi xong.
   2. **(Claude)** Đọc GUID từ `guid:` trong `.cs.meta` — không tự bịa.
   3. **(Claude)** Viết `SO/<Name>ConfigSO.asset` (YAML), theo khuôn 1 SO asset có sẵn (VD `Assets/Features/School/SO/SchoolConfigSO.asset`):
      ```yaml
      %YAML 1.1
      %TAG !u! tag:unity3d.com,2011:
      --- !u!114 &11400000
      MonoBehaviour:
        m_ObjectHideFlags: 0
        m_CorrespondingSourceObject: {fileID: 0}
        m_PrefabInstance: {fileID: 0}
        m_PrefabAsset: {fileID: 0}
        m_GameObject: {fileID: 0}
        m_Enabled: 1
        m_EditorHideFlags: 0
        m_Script: {fileID: 11500000, guid: <GUID đọc ở bước 2>, type: 3}
        m_Name: <Name>ConfigSO
        m_EditorClassIdentifier: Assembly-CSharp::<Name>ConfigSO
        jsonIsPretty: 1
        filePath: ../Designs/ServerConstant/<name>_config.json
        config:
          <map trực tiếp field JSON sang YAML (đọc thật ở 2b.1) — JSON server chưa có thì để `config: {}`, ghi rõ trong README cần Import tay sau>
      ```
      `fileID`/`&11400000` là hằng số Unity, không phải GUID — giữ nguyên. KHÔNG tạo `.asset.meta` — Unity tự sinh khi refresh.
   4. **(Tay)** Refresh Unity, kéo `SO/<Name>ConfigSO.asset` vào field `<name>Config` trên `DesignManager` (đụng file lớn nhiều feature tham chiếu nên vẫn làm tay).
   5. **(Tay, BẮT BUỘC)** Bấm `Import` trên Inspector để chạy lại `ImportJson()` thật, double-check convert JSON→YAML không lệch. Rủi ro cao nhất trong pipeline (sai 1 field/indent Unity không báo lỗi rõ) — KHÔNG tick `[x]` checklist 3.1 nếu chưa xác nhận Import không lỗi.
2. UI prefab `Window_<Name>` — hierarchy đã tự động qua 2c.3, còn phần tay:
   1. **(Tay)** Chạy menu `Tools > New Feature > <Name> > Generate UI Prefab` → sinh `Prefabs/Window_<Name>.prefab`.
   2. **(Tay)** Mở prefab, đối chiếu mockup `Editor/~Fake/`, tinh chỉnh pixel, gán sprite thật từ `Sprites/`, gán transition preset nếu cần.
   3. **(Tay)** Kéo prefab vào `UIPrefabManagerSO.prefabs`, bấm **"Generate Constant"** → sinh `UIConstantKey.<NAME>`.
3. Wrapper trong `UIManager.Window.cs` (chỉ viết SAU khi có `UIConstantKey.<NAME>`):
   ```csharp
   public void Show<Name>()
   {
       LoadAndShowUI(UIConstantKey.<NAME>);
   }
   ```
4. Đăng ký `APIManager.cs`:
   ```csharp
   /// <summary><Name> feature API service.</summary>
   public <Name>APIService <Name> { get; private set; }
   ```
   trong `Initialize()`: `<Name> = new <Name>APIService(apiClient, new AuthTokenProvider());`
5. Gọi `InitService()` ở startup — thêm `<Name>Service.Instance.InitService();` vào `FirstGetAPI()` (`MainMenuController.cs`), cạnh `SchoolService.Instance.InitService();`.

**Localization ngoài phạm vi skill này** — cần đa ngôn ngữ UI, dùng skill `unity-localization` riêng sau khi `Window_<Name>.cs`/prefab đã có.

### 3.6 — Converge (AI so code với Docs, lặp tới khi khớp)

Sau khi Bước 2 + phần tay Bước 3 đã xong (theo báo cáo của user): tự đọc lại code thật đã viết (`<Name>Service.cs`, `<Name>ConfigSO.cs`, `Window_<Name>.cs`, `APIClient.<Name>.cs`...) rồi so với `Docs/Features/<Name>.md` ("Overview", "API Spec", "Config Schema", "Checklist tiến trình"):
- Mọi dòng `[ ]` trong Checklist tiến trình áp dụng cho scope đã chốt đều đã tick `[x]` thật (đã verify, không tự khai) chưa?
- Method/endpoint liệt kê trong "Danh sách function"/"API Spec" có khớp với code thật không (không thiếu, không thừa)?

Khớp hết → cập nhật "Current State" thành Done (hoặc liệt kê rõ phần còn lại ngoài scope lần này), báo user. Còn thiếu so với Docs (bug, method chưa viết, endpoint chưa nối) → quay lại Bước 2 làm tiếp, không tự khai Done khi chưa khớp.

## Thứ tự đề xuất

Resume → xem Bước -1 để nhảy đúng điểm Pending. Danh sách dưới chỉ là thứ tự tham chiếu (chi tiết "làm sao" ở từng Bước, không lặp lại):

1. 0.0 (luôn trước) → 0.1 → 0.5 — sync Postman, setup root/docs, hỏi/đọc, clarify, EnterPlanMode.
2. 0.6 — Checklist: tự soát spec đủ rõ trước khi tạo folder.
3. Bước 1 — tạo folder theo scope đã approve.
4. 1.5 — Analyze: tự soát chéo Overview/0.4/Checklist tiến trình trước khi code.
5. 2a/2b/2d — `<Name>Service.cs`, `<Name>ConfigSO.cs` + wiring, API layer.
6. 3.1 — GUID script → Claude viết `.asset` → gán `DesignManager`.
7. 2c → 3.2 — `Window_<Name>.cs`/`Generate<Name>UI.cs` → MenuItem, tinh chỉnh, gán `UIPrefabManagerSO`.
8. 3.3 — wrapper `ShowXxx()`.
9. 3.4 → 3.5 — đăng ký `APIManager` + `MainMenuController`.
10. 3.6 — Converge: so code thật với Docs, lặp tới khi khớp.
11. Cập nhật "API Spec"/"Config Schema", gợi ý `unity-convention-check` + `unity-localization` (nếu có UI đa ngôn ngữ).

Xuyên suốt: xong việc/thêm method/phát hiện bug → cập nhật ngay `Docs/Features/<Name>.md` (Changelog, checklist, Danh sách function, Bugs, Current State).

## Quy tắc chung
- Gọi lại nhiều lần cho 1 feature: luôn kiểm tra checklist + Report trước (Bước -1), không hỏi lại, không ghi đè, không lặp bước Done.
- 3 gate tự soát (0.6 Checklist, 1.5 Analyze, 3.6 Converge): AI tự làm, không hỏi user trừ khi phát hiện thiếu/mâu thuẫn thật sự không tự suy đoán được — khi đó quay lại 0.4 (Checklist/Analyze) hoặc Bước 2 (Converge), không tự bịa để chạy tiếp qua gate.
- `Docs/Features/<Name>.md` là log sống, cập nhật ngay khi phát sinh — không khai đã fix/Done khi chưa verify.
- Trước khi code (Bước 1+) lần đầu: PHẢI qua Bước 0.5 (`ExitPlanMode`), dù feature nhỏ. Chỉ approve **1 lần cho toàn bộ kiến trúc** — resume tiếp phần đã approve thì code thẳng; chỉ lặp 0.5 khi phát sinh quyết định kiến trúc MỚI.
- Không tự sửa `.asset`/YAML nhị phân trừ khi user xác nhận. Ngoại lệ: `SO/<Name>ConfigSO.asset` theo đúng quy trình 3.1 (GUID đọc thật, không bịa) — không áp dụng asset khác.
- Không tự bịa điều kiện unlock hay cấu trúc JSON config — hỏi user/lấy từ tài liệu nếu chưa rõ.
- **API/Request/Response (2d): tuyệt đối không bịa** khi thiếu docs/Postman **hoặc** thiếu user đồng ý — thiếu 1 trong 2 là dừng (chi tiết ở đầu 2d). Gate riêng, tách biệt Plan Mode 0.5.
- Viết xong function mới → liệt kê test case (happy path + edge case), hỏi có muốn tạo Editor Tool/Inspector Button test nhanh không.
- Mỗi lần gọi có tiến triển thực sự → cập nhật `Docs/Features/<Name>.md`. Không skip dù feature nhỏ.
