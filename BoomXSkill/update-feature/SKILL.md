---
name: update-feature
description: This skill should be used when the user asks to "/update-feature", "tạo feature mới", "cập nhật feature", "update feature", "scaffold feature", "thêm feature mới cho project", or wants to bootstrap/continue work on a gameplay Feature module (Service + Config SO + UI Window + API layer + Docs) under Assets/Features in this Unity project. Slash-command syntax is strict: `/update-feature [Name]`, e.g. `/update-feature [School]`. Maintains a living `REPORT.md` (feature description, function list, progress, pending parts, bugs found/fixed/remaining, changelog) throughout the work.
version: 1.0.0
---

# Feature Scaffolder & Updater (bombtank_rework)

Dựng bộ khung cho một Feature mới dưới `bombtank_rework/Assets/Features/<Name>/`, theo đúng convention hiện có trong project (tham chiếu chuẩn: feature **School**, KHÔNG copy các feature cũ có lỗi đặt tên như Guild (`Scrpits/`), Wedding (`Textures/`, `.idea` rác), DoubleCard (thiếu `Scripts/UI`), Auction (thiếu `SO/`)).

Root cố định của project này: `bombtank_rework/Assets/Features`.

Nếu user chỉ muốn có sẵn folder rỗng (chưa muốn trả lời scope/Plan Mode ngay) → dùng skill nhẹ `create-feature` thay thế, chỉ tạo placeholder rồi dừng. Nếu `Assets/Features/<Name>/` đã có sẵn từ `create-feature` (README.md chỉ là stub, chưa có checklist), Bước -1 dưới đây vẫn xử lý đúng — xem như lần đầu, tiếp tục từ Bước 0.2.

**Skill này gọi lại nhiều lần cho cùng một feature là bình thường** (feature lớn thường làm dần qua nhiều session). Mỗi lần được gọi, PHẢI resume từ trạng thái đã có — không hỏi lại những gì đã trả lời, không ghi đè file đã tồn tại, không lặp lại bước đã Done.

## Cú pháp gọi lệnh (bắt buộc khi dùng slash command)

Khi user gọi bằng slash command, CHỈ nhận đúng cú pháp: `/update-feature [Name]` — tên feature đặt trong dấu ngoặc vuông `[ ]`. Ví dụ đúng: `/update-feature [School]`.

- Nếu user gọi bằng câu tự nhiên (không gõ `/update-feature`, ví dụ "cập nhật feature Tournament") → không cần cú pháp `[ ]`, xác định tên theo ngữ cảnh như Bước -1 dưới.
- Nếu gọi bằng slash command nhưng SAI cú pháp (thiếu `[ ]`, thiếu tên trong `[ ]`, hoặc dư ký tự — ví dụ `/update-feature`, `/update-feature School`, `/update-feature (School)`) → KHÔNG tự đoán tên, KHÔNG tự sửa giúp. Trả lời đúng nguyên mẫu sau rồi dừng, không làm gì thêm:
  ```
  Sai cú pháp. Dùng: /update-feature [Name]
  Ví dụ: /update-feature [School]
  ```

## Bước -1 — Kiểm tra trạng thái đã có (luôn làm đầu tiên)

1. Nếu gọi qua slash command đúng cú pháp ở trên → `<Name>` = nội dung trong `[ ]`. Nếu gọi bằng câu tự nhiên → hỏi/suy ra tên feature từ ngữ cảnh nếu chưa rõ. Sau đó kiểm tra `Assets/Features/<Name>/` đã tồn tại chưa.
2. Nếu **chưa tồn tại** → đây là lần đầu, chạy từ Bước 0 như bình thường.
3. Nếu **đã tồn tại** → đọc `Editor/ReadMe/README.md` (mục "Checklist tiến trình", xem mẫu ở Bước 0.1) VÀ `Editor/ReadMe/REPORT.md` nếu có (mục "Mô tả feature", "Danh sách function", "Phần chưa làm", "Bug còn lại" — xem mẫu ở Bước 1) để nắm nhanh feature này làm gì và đã có function nào, không cần đọc lại toàn bộ code. Dựa vào đó:
   - Báo cho user biết đang resume, tóm tắt các mục đã Done, mục còn Pending, và bug còn lại (nếu REPORT.md có ghi) — nếu có bug còn lại liên quan trực tiếp tới phần sắp làm, ưu tiên nhắc user trước khi tiếp tục.
   - KHÔNG hỏi lại các câu ở Bước 0.4 đã có câu trả lời ghi trong README (tên feature, scope network/config/UI, điều kiện unlock, tình trạng Postman collection).
   - Nếu README chưa có checklist (feature được tạo trước khi skill có rule này) → suy ra trạng thái bằng cách quét file thực tế đã tồn tại (`Scripts/<Name>Service.cs`, `SO/`, `Scripts/UI/Window_<Name>.cs`, `Networks/API/APIClient.<Name>.cs`...) rồi viết bổ sung checklist vào README trước khi tiếp tục. Nếu REPORT.md chưa tồn tại (feature cũ trước khi skill có rule này) → tạo mới theo khung ở Bước 1, không cần dựng lại lịch sử changelog cũ.
   - Chỉ hỏi user về các mục thực sự chưa rõ/chưa có câu trả lời (ví dụ Bước 0.4 chưa từng hỏi điều kiện unlock).
   - Nếu phần Pending cần thêm quyết định kiến trúc chưa từng qua Plan Mode → lặp lại Bước 0.5 (EnterPlanMode) cho riêng phần Pending đó trước khi code tiếp. Nếu phần Pending chỉ là tiếp tục một plan đã được approve trước đó, bỏ qua, code thẳng.
4. Sau khi xác định phần Pending, chỉ thực hiện đúng phần đó theo "Thứ tự đề xuất" — không chạy lại toàn bộ từ đầu.
5. Sau MỖI bước hoàn thành (dù do Claude viết code hay user tự làm tay trong Editor), cập nhật checklist trong README.md từ `[ ]` thành `[x]` ngay VÀ thêm 1 dòng vào mục `Changelog` của REPORT.md, để lần gọi sau resume đúng.
6. Nếu trong lúc làm phát hiện bug (ở feature này hoặc file liên quan), ghi ngay vào REPORT.md — mục "Bug phát hiện" nếu chưa fix, hoặc "Bug đã fix" nếu fix luôn trong lượt này (xem mẫu ở Bước 1).

## Bước 0 — Setup + hiểu feature trước khi hỏi hoặc code (chỉ áp dụng phần chưa xong)

### 0.1 — Tạo root + Editor/~Docs + Editor/~Fake + Editor/ReadMe (nếu chưa có)

Tạo ngay `Assets/Features/<Name>/`, `Assets/Features/<Name>/Editor/~Docs/`, `Assets/Features/<Name>/Editor/~Fake/` và `Assets/Features/<Name>/Editor/ReadMe/` nếu chưa tồn tại — chỉ tạo folder trống, không rủi ro.
- `Editor/ReadMe/` chứa các file `.md` (README/API_SPEC/CONFIG_SCHEMA...) — KHÔNG có tiền tố `~`, để Unity import bình thường, xem/click trực tiếp trong Project view.
- `Editor/~Docs/` chứa file nguồn từ BE (Postman collection `.json`, design doc `.docx`...).
- `Editor/~Fake/` chứa UI mockup image do bên art cung cấp, dùng làm reference khi dựng UI cho feature (Bước 2c, Bước 3.2) — không phải asset thật của game.
- **Lưu ý kỹ thuật**: tiền tố `~` trên `~Docs`/`~Fake` KHÔNG khiến Unity bỏ qua import — đã verify thực tế `Assets/Editor/~Fake/` (folder chung có sẵn trong project) vẫn có `.meta` cho mọi file bên trong. Quy tắc Unity thật là **hậu tố** `~` (ví dụ `Temp~`) mới bị ignore, không phải tiền tố. Tên `~Docs`/`~Fake` ở đây chỉ là convention đặt tên để dễ nhận biết "đây là tài liệu/reference, không phải asset game thật" — Unity vẫn import + sinh `.meta` bình thường cho các file trong 2 folder này, không có gì đặc biệt về mặt import behavior. Không cần lo GUID conflict khi tạo file mới trong các folder này, nhưng nếu COPY file đã có `.meta` từ nơi khác vào, phải xoá `.meta` cũ đi để Unity sinh GUID mới (tránh 2 asset trùng GUID).

**CHƯA** tạo `Prefabs/`, `SO/`, `Scripts/`, `Scripts/UI/`, `Sprites/` ở bước này — các folder đó tạo ở Bước 1, sau khi scope đã rõ và plan đã được approve.

### 0.2 — Hỏi user đã có docs chưa

Hỏi user:
- `Editor/ReadMe/` của feature này đã có tài liệu gì chưa (README/API_SPEC/CONFIG_SCHEMA)? `Editor/~Docs/` đã có Postman collection/design doc chưa? (Nếu đang resume, tự đọc 2 thư mục trước — chỉ hỏi nếu thực sự trống.)
- Có tài liệu mô tả feature này ở nơi khác không (Notion, file design riêng, Postman collection chưa đưa vào project...)? Nếu có, xin user cung cấp file gốc và copy nguyên vào `Editor/~Docs/` (file nguồn, không phải `.md`) trước khi đọc ở Bước 0.3 — không tự bịa nội dung nếu user chỉ mô tả bằng lời, ưu tiên xin file/link gốc.
- Bên art đã có UI mockup cho feature này chưa? Nếu có, xin ảnh và copy vào `Editor/~Fake/` — dùng làm reference khi viết `Window_<Name>.cs` (Bước 2c) và dựng UI prefab (Bước 3.2). Nếu chưa có, ghi rõ "chưa có mockup từ art" trong README, không tự vẽ/bịa layout.

### 0.3 — Đọc toàn bộ docs để hiểu feature

Đọc hết mọi tài liệu hiện có trong `Editor/ReadMe/` (README, API_SPEC, CONFIG_SCHEMA...) và `Editor/~Docs/` (Postman collection, design doc...) và JSON config thật ở `Designs/ServerConstant/<name>_config.json` (nếu tên feature đã rõ và có khả năng liên quan) để hiểu: mục đích feature, endpoint, cấu trúc config, UI liên quan. Docs là nguồn sự thật ưu tiên hơn suy đoán — câu nào ở Bước 0.4 đã được docs trả lời thì bỏ, không hỏi lại.

### 0.4 — Hỏi clarify phần còn thiếu

Dựa trên những gì đã đọc ở 0.3, chỉ hỏi user những điểm CHƯA rõ trong danh sách sau (bỏ qua câu đã có câu trả lời từ docs hoặc từ README resume):
1. **Tên feature** (PascalCase, ví dụ `Tournament`) → dùng làm tên folder, tên class, prefix.
2. **Feature có state/network không?** (cần `<Name>Service` implement `IFeature`, và API layer `APIClient.<Name>.cs` / `<Name>APIService`?)
3. **Feature có config đồng bộ từ server JSON không?** (cần `<Name>ConfigSO` kế thừa `DesignSO`?)
4. **Feature có UI riêng không?** Window toàn màn (`BaseUIGroup`) hay chỉ Popup?
5. **Điều kiện unlock feature là gì?** (theo level, theo building, theo config...) — KHÔNG tự bịa, feature mới không nên mặc định tái dùng `BuildingType` của feature khác.
6. **BE đã có Postman collection cho feature này chưa?** Nếu có mà chưa đưa ở 0.2, xin file `.postman_collection.json` để lưu vào `Editor/~Docs/`. Đối chiếu thêm với Swagger UI của BE dev tại `https://dev-game-base.boomxorigins.com/` (tra endpoint/request/response mẫu ở đây nếu Postman collection thiếu chi tiết).

Nếu user chỉ nói tên feature mà chưa rõ scope và docs không trả lời được, hỏi lại — không tự suy đoán các mục trên.

### 0.5 — Plan Mode

Sau khi đủ thông tin (0.1–0.4), dùng **EnterPlanMode** để trình bày kế hoạch implementation cụ thể cho feature này trước khi tạo/sửa bất kỳ file code nào: các folder còn thiếu sẽ tạo ở Bước 1, danh sách file Bước 2 sẽ viết (Service/ConfigSO/Window/API layer — tuỳ scope), thứ tự thực hiện, và các việc Bước 3 cần user tự làm tay trong Editor. Chờ user duyệt qua `ExitPlanMode` rồi mới sang Bước 1. Nếu user chỉnh plan, cập nhật lại và trình lại tới khi được approve — không tự chuyển sang code khi plan chưa được approve, dù feature nhỏ.

## Bước 1 — Tạo cấu trúc thư mục còn thiếu (theo School + Docs)

Root, `Editor/~Docs/`, `Editor/~Fake/` và `Editor/ReadMe/` đã tạo ở Bước 0.1. Sau khi plan được approve ở Bước 0.5, tạo các folder còn lại đúng theo scope đã xác nhận:

```
Assets/Features/<Name>/
  Prefabs/
  SO/
  Scripts/
  Scripts/UI/ 
  Sprites/
  Editor/
    ~Docs/
      <Name>.postman_collection.json   (copy nguyên file BE cung cấp, không tự bịa nội dung)
      <Name>.docx                      (design doc nếu có, giữ nguyên không sửa)
    ~Fake/
      <ảnh UI mockup từ art, đặt tên theo màn hình/thành phần>
    ReadMe/
      README.md
      API_SPEC.md
      CONFIG_SCHEMA.md
      REPORT.md
```
Chỉ tạo các folder tương ứng với scope đã xác nhận ở Bước 0.4 (ví dụ feature không có SO thì bỏ `SO/`; không có API thì `Editor/ReadMe/` chỉ cần `README.md`). `Editor/~Docs/`, `Editor/~Fake/`, `Editor/ReadMe/` và các file docs đã có thể tồn tại một phần từ Bước 0.1–0.3 — chỉ bổ sung file/nội dung còn thiếu, không ghi đè nội dung đã có.

### Nội dung `Editor/ReadMe/`
- **README.md**: tổng quan feature — mục đích, scope, trạng thái (WIP/Done), liên kết tới các file code chính. PHẢI có mục **"Checklist tiến trình"** để skill resume đúng ở các lần gọi sau:
  ```markdown
  ## Trả lời Bước 0.4 (không hỏi lại)
  - Network/State: <có/không>
  - Config JSON: <có/không>
  - UI: <Window/Popup/không>
  - Điều kiện unlock: <mô tả>
  - Postman collection từ BE: <có (file kèm)/chưa có>

  ## Checklist tiến trình
  - [ ] Bước 0.1: Tạo root + Editor/~Docs + Editor/~Fake + Editor/ReadMe
  - [ ] Bước 0.2-0.3: Xác nhận nguồn docs + UI mockup (sẵn có/từ ngoài) + đọc hiểu feature
  - [ ] Bước 0.5: Plan Mode được user approve (ExitPlanMode)
  - [ ] Bước 1: Tạo cấu trúc folder còn thiếu theo scope + khởi tạo REPORT.md
  - [ ] Bước 2a: <Name>Service.cs
  - [ ] Bước 2b.1-2: <Name>Config struct + <Name>ConfigSO.cs (bỏ nếu không có config)
  - [ ] Bước 2b.3: Wiring DesignManager.cs (field, DesignsList, switch SyncDesign, unlock property)
  - [ ] Bước 2b.4: Const ConstantDesign.<Name>Config (kiểm tra có bị BuildDesignConstant ghi đè không)
  - [ ] Bước 2c: Window_<Name>.cs + Editor/Generate<Name>UI.cs (bỏ nếu không có UI)
  - [ ] Bước 2d: API layer — APIClient/APIService/Response (bỏ nếu không có network)
  - [ ] Bước 3.1: SO asset (Claude tự viết .asset sau khi user mở Unity lấy GUID script) + gán vào DesignManager (Editor, tay)
  - [ ] Bước 3.2: UI prefab (chạy MenuItem Claude viết ở 2c.3, tự dựng hierarchy) + tinh chỉnh tay theo mockup + UIPrefabManagerSO + Generate Constant (Editor, tay)
  - [ ] Bước 3.3: ShowXxx() wrapper trong UIManager.Window.cs
  - [ ] Bước 3.4: String Table + BuildLocalizeTextKey (Editor, tay)
  - [ ] Bước 3.5: GetString<Name>() trong AppLocalize.cs
  - [ ] Bước 3.6: Đăng ký APIManager
  - [ ] Bước 3.7: Gọi InitService() trong MainMenuController
  ```
  Xoá dòng nào không áp dụng cho feature này (ví dụ không có network thì xoá 2d, 3.4-3.6 không liên quan Postman). Cập nhật `[x]` ngay sau khi mỗi bước xong.
- **API_SPEC.md**: danh sách endpoint + request/response mẫu, viết dựa trên Postman collection thật (ở `Editor/~Docs/<Name>.postman_collection.json`, không tự đoán field) — mapping 1-1 với `APIClient.<Name>.cs`. Đối chiếu thêm với Swagger UI dev tại `https://dev-game-base.boomxorigins.com/` khi Postman collection thiếu field/mẫu response.
- **CONFIG_SCHEMA.md**: cấu trúc JSON config (nếu có `<Name>ConfigSO`) và mapping sang field C#.
- **REPORT.md**: log sống xuyên suốt quá trình làm feature (khác `<Name>.md` của skill `end-feature` — đó là báo cáo snapshot 1 lần khi kết thúc; REPORT.md cập nhật liên tục ở MỌI lần gọi `update-feature`, kể cả các session dở dang). Khởi tạo khung rỗng ở Bước 1:
  ```markdown
  # <Name> — Report

  ## Mô tả feature
  <Tóm tắt feature này làm gì, đối tượng/điều kiện unlock, luồng chính — lấy từ README.md/API_SPEC.md, KHÔNG tự suy đoán thêm ngoài scope đã xác nhận ở Bước 0.4>

  ## Changelog
  - <YYYY-MM-DD>: <mô tả ngắn việc đã làm trong lần gọi này (bước nào, file nào)>

  ## Tiến độ
  <Done N/M bước — xem chi tiết ở "Checklist tiến trình" trong README.md>

  ## Phần chưa làm
  <Liệt kê mục Pending còn lại trong checklist, kèm lý do nếu biết (chờ BE, chờ user quyết định...)>

  ## Danh sách function
  ### Scripts/<Name>Service.cs
  - `MethodName()` — <mô tả ngắn 1 dòng: làm gì, gọi từ đâu>

  ### Scripts/<Name>ConfigSO.cs (nếu có)
  - `MethodName()` — <mô tả ngắn>

  ### Scripts/UI/Window_<Name>.cs (nếu có)
  - `MethodName()` — <mô tả ngắn, đánh dấu riêng các `OnButtonXxx()` là handler UI>

  ### Networks/API/APIClient.<Name>.cs, <Name>APIService.cs (nếu có)
  - `MethodName()` — <endpoint gọi tới, method HTTP>

  ## Bug phát hiện
  - <mô tả bug, file/dòng liên quan, phát hiện lúc nào/đang làm bước nào>

  ## Bug đã fix
  - <mô tả bug, cách fix, ngày fix>

  ## Bug còn lại
  - <bug chưa fix + lý do chưa fix được ngay>
  ```
  Cập nhật ngay khi có phát sinh (không dồn tới cuối): mỗi lần gọi skill xong 1 phần việc → thêm dòng vào `Changelog`; mỗi khi thêm/đổi public method mới ở Bước 2 (2a/2b/2c/2d) → cập nhật `Danh sách function` đúng theo code thật vừa viết (không liệt kê method chưa tồn tại); nếu scope/mục đích feature thay đổi so với lần trước → cập nhật lại `Mô tả feature`; nếu trong lúc code phát hiện bug (ở feature này hoặc file liên quan) → thêm vào `Bug phát hiện`; nếu fix luôn trong session đó → chuyển sang `Bug đã fix` (xoá khỏi `Bug phát hiện`); nếu chưa fix được (cần user quyết định/chờ BE) → để ở `Bug còn lại`. KHÔNG tự khai đã fix hoặc tự liệt kê function chưa verify thật trong code (không suy đoán, giống nguyên tắc với checklist README).

### Nội dung `Editor/~Docs/`
- **`<Name>.postman_collection.json`**: file gốc BE đưa, giữ nguyên không sửa. Nếu chưa có, để trống mục này trong README (ở `Editor/ReadMe/`) và note "chưa có Postman collection từ BE" — không tự tạo file giả. Nếu BE đưa 1 collection chung cho cả project, trích riêng phần liên quan tới `<Name>` thành 1 collection con trước khi lưu (xem cách làm ở `School.postman_collection.json`).
- **`<Name>.docx`** (hoặc design doc khác): design spec nếu có, giữ nguyên không sửa.

### Nội dung `Editor/~Fake/`
- Ảnh UI mockup do bên art cung cấp (screenshot Figma, export PNG/JPG...) cho feature này — dùng làm reference khi viết `Window_<Name>.cs` (Bước 2c) và dựng UI prefab (Bước 3.2), KHÔNG phải sprite/asset thật đưa vào game.
- Giữ nguyên file gốc art đưa, không tự chỉnh sửa/crop. Nếu art chưa có mockup, ghi rõ "chưa có mockup từ art" trong README, không tự vẽ/bịa layout để thay thế.
- Unity vẫn import + tự sinh `.meta` cho các ảnh này như asset thường (tiền tố `~` không chặn import — xem lưu ý kỹ thuật ở Bước 0.1) — không cần tự tạo `.meta` tay, chỉ cần KHÔNG copy kèm `.meta` cũ từ nơi khác để tránh trùng GUID.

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
`Singleton<T>` (`Assets/Engine/Scripts/Utils/Singleton.cs`, namespace `NHNEngine.Core`): `Instance` tự khởi tạo qua reflection lần đầu gọi, rồi gọi `Initialize()`. Override `Initialize()`/`Clear()` khi cần.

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

Toàn bộ phần này Claude viết trực tiếp (không phải Editor GUI, chỉ là sửa file `.cs` thuần) — user review qua diff, KHÔNG cần làm tay trong Unity.

#### 2b.1 — Đọc JSON nguồn thật (không tự bịa field)

JSON config nằm ở repo root, **ngoài** `bombtank_rework/`: `Designs/ServerConstant/<name>_config.json` (ví dụ `Designs/ServerConstant/school_config.json`). Đọc file này bằng Read tool trước khi viết bất kỳ struct nào:
- Nếu file đã tồn tại → map 1:1 từng key JSON sang field C# cùng tên (snake_case, giữ nguyên hệt JSON — bắt buộc vì parser dùng đúng tên field, không tự đổi thành camelCase/PascalCase).
- Nếu file CHƯA tồn tại → hỏi user JSON mẫu hoặc field cần có trước, không tự đoán field.
- Object lồng trong JSON → tách thành `struct` riêng (đặt tên `<Name><NestedKey>`), theo đúng cách `SchoolConfigSO.cs` tách `SchoolReward`, `SchoolMail`, `SchoolMasterTitle`... Mỗi field có `/// <summary>` mô tả ý nghĩa (suy từ tên field + giá trị mẫu; hỏi lại nếu không rõ).

#### 2b.2 — Viết `<Name>ConfigSO.cs`

**Dùng đúng pattern thật của project — Newtonsoft.Json qua extension `Parser<T>()`/`ToJson()` (`Assets/Scripts/Utils/UnityUtils.cs`, namespace `Engine.Utils`), KHÔNG dùng `JsonUtility.FromJson`/`ToJson`.** Theo mẫu `SchoolConfigSO.cs`:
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
`[CreateAssetMenu]` vẫn giữ để có đường lùi tạo tay qua menu `Assets > Create > ...` nếu cần, nhưng flow chính ở Bước 3.1 là Claude tự viết `SO/<Name>ConfigSO.asset` trực tiếp (không cần user bấm menu này).

#### 2b.3 — Tự động wiring vào `DesignManager.cs` (`Assets/Scripts/Controller/DesignManager.cs`)

Đây là code C# thuần, Claude sửa trực tiếp bằng Edit (không đụng asset nhị phân):
1. Thêm field, đặt cạnh các field feature khác (theo mẫu dòng có `[FoldoutGroup("School")]`):
   ```csharp
   [FoldoutGroup("<Name>")] public <Name>ConfigSO <name>Config;
   ```
2. Thêm key vào `DesignsList` (field `private readonly List<string> DesignsList = new() { ... }` ở đầu class) — đây là danh sách key được `SyncDesign()` xử lý, KHÔNG phải file generated, an toàn để Claude tự thêm:
   ```csharp
   ConstantDesign.<Name>Config,
   ```
3. Thêm case vào phương thức dispatch `private void SyncDesign(string key, string content, bool writeFile = true)` — đây chính là nơi "thực hiện SyncDesign(key)" cho feature mới, đặt cạnh các case `School` làm mẫu:
   ```csharp
   case ConstantDesign.<Name>Config: <name>Config?.SyncDesign(content); break;
   ```
4. Nếu Bước 0.4 đã xác nhận điều kiện unlock, thêm luôn property (không mặc định copy `BuildingType` của feature khác):
   ```csharp
   public bool <Name>Enable => /* điều kiện đã xác nhận ở Bước 0.4 */;
   ```

#### 2b.4 — Const `ConstantDesign.<Name>Config` (`Assets/Scripts/Generated/ConstantDesign.cs`)

**Quan trọng — đọc kỹ trước khi sửa file này:** `ConstantDesign.cs` được `DesignManager.BuildDesignConstant()` (Editor-only, chạy khi Odin toggle `buildConstant` = true trong lúc `SyncDesign()`) **ghi đè toàn bộ nội dung** dựa trên list key mà `APIManager.GetConstants()` trả về từ server — không có file generator riêng trong `Assets/Scripts/Editor`.
- Nếu backend đã đăng ký `<name>_config.json` trong danh sách constants trên server → const sẽ tự xuất hiện ở lần sync kế tiếp, KHÔNG cần Claude thêm tay.
- Nếu backend CHƯA đăng ký (đang code trước khi BE xong) → Claude có thể thêm tạm dòng sau để code compile được ngay:
  ```csharp
  public const string <Name>Config = "<name>_config.json";
  ```
  nhưng PHẢI cảnh báo rõ với user: dòng này sẽ bị `BuildDesignConstant()` xoá mất ở lần sync kế tiếp (nếu `buildConstant` đang bật và server vẫn chưa trả key này) → gây lỗi compile lại. Ghi chú việc này vào `Editor/ReadMe/README.md` để không quên theo dõi khi BE cập nhật.

Sau khi 2b.1–2b.4 xong, cập nhật `CONFIG_SCHEMA.md` trong `Editor/ReadMe/` để mô tả mapping JSON ↔ struct C# thực tế đã viết.

### 2c. `Scripts/UI/Window_<Name>.cs` + Prefab UI (BaseUIGroup)

Khác `SO/<Name>ConfigSO.asset` ở Bước 3.1 (1 MonoBehaviour phẳng), 1 prefab UI có hàng chục GameObject/hàng trăm component lồng nhau — KHÔNG tự viết tay YAML. Thay vào đó, Claude viết 1 **Editor script dùng Unity API để tự dựng hierarchy** (`Prefabs/Window_<Name>.prefab`), Unity tự serialize đúng khi user chạy 1 lần trong Editor.

#### 2c.1 — Thiết kế hierarchy UI (trước khi viết code)

Dựa trên `Editor/ReadMe/README.md`/`API_SPEC.md` (mục đích, data cần hiển thị, action cần bấm) và ảnh mockup ở `Editor/~Fake/` (nếu có) để lên danh sách: các khối UI cần có (title, list, các nút, ô input...), tên gợi ý theo convention project (`btnXxx`, `txtXxx`, `imgXxx`, `listXxx` — xem `Window_School.cs` làm mẫu), và nhóm theo `[FoldoutGroup("...")]` hợp lý (ví dụ `"Buttons"`, `"List"`). Nếu `Editor/~Fake/` chưa có mockup, thiết kế tối giản dựa trên mô tả trong docs, KHÔNG tự sáng tác thêm chức năng ngoài scope đã xác nhận ở Bước 0.4.

#### 2c.2 — `Window_<Name>.cs`

`BaseUIGroup : BaseUIElement`. Override `Initialize(string key)` và `SetData(IUIData uiData)`, luôn gọi `base.*` trước. Field UI khai theo convention `Window_School.cs` (public field, `[FoldoutGroup]`, nút bấm qua public method `OnButtonXxx()` gắn tay vào `Button.onClick` trong Inspector — KHÔNG dùng `AddListener` trong code):
```csharp
using Engine.Scripts.UI;
using Features.Localization;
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

Viết 1 MenuItem tự dựng hierarchy đã thiết kế ở 2c.1 bằng Unity API (`GameObject`/`AddComponent`/`RectTransform`, KHÔNG viết tay YAML), gán luôn các field public trên `Window_<Name>` vừa tạo, rồi lưu thành prefab:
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
Lưu ý khi viết generator này:
- Đặt trong `Assets/Features/<Name>/Editor/` (Editor-only, không build vào game).
- Ảnh/Sprite: KHÔNG dùng ảnh mockup trong `Editor/~Fake/` làm sprite thật của UI (dù Unity vẫn import được, đó chỉ là ảnh tham khảo layout/nội dung) — để `Image.sprite = null` hoặc màu placeholder, note trong README cần gán sprite thật từ `Sprites/` sau khi có asset từ art.
- Nút bấm (`Button`) chỉ tạo component + label, KHÔNG gọi `AddListener` trong generator — người dùng tự gắn `OnButtonXxx()` vào `onClick` trong Inspector (đúng convention 2c.2), hoặc generator có thể gán sẵn qua `UnityEventTools.AddPersistentListener` nếu muốn tự động hoá luôn, nhưng phải note rõ cho user kiểm tra lại trong Inspector.
- KHÔNG tự gán `transition`/show-hide preset trên `UITransition` — để user chọn tay ở Bước 3.2 (đây là lựa chọn phong cách, không suy được từ docs/mockup).
- Chạy MenuItem này chỉ tạo bản dựng thô theo đúng hierarchy/field đã thiết kế — vị trí/kích thước pixel-perfect theo mockup vẫn cần user tinh chỉnh tay sau đó (Bước 3.2).

### 2d. API layer (chỉ nếu feature gọi server — đối chiếu với Postman collection ở `Editor/~Docs/`)

`APIClient.<Name>.cs` (partial class, namespace `Networks.API`) — theo mẫu `APIClient.School.cs`. URL const và field request/response PHẢI khớp với Postman collection thật (`Editor/~Docs/<Name>.postman_collection.json`), không tự đoán:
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

Sau khi viết xong `APIClient.<Name>.cs`, cập nhật `API_SPEC.md` trong `Editor/ReadMe/` để liệt kê endpoint đã implement, đối chiếu với Postman collection (đánh dấu endpoint nào BE có nhưng client chưa dùng, hoặc client cần nhưng BE chưa có).

## Bước 3 — Việc cần user thao tác trong Unity Editor

Các việc này cần mở Unity vì đụng addressable, String Table binding, hoặc asset lớn nhiều feature khác tham chiếu (`DesignManager.asset`, `UIPrefabManagerSO`) — rủi ro vỡ reference nếu tự sửa mù. Một phần (SO asset ở 3.1, hierarchy prefab ở 3.2) đã được Claude tự động qua code/Editor script viết ở Bước 2, phần còn lại liệt kê rõ để user tự làm, Claude chỉ nhắc và hỗ trợ phần code còn lại sau khi user xác nhận đã xong:

1. Tạo asset `SO/<Name>ConfigSO.asset` — phần này Claude tự viết file được, chỉ cần 1 mốc tay ở giữa để lấy GUID thật của script:
   1. **(Tay, nhẹ)** Mở Unity Editor 1 lần để nó compile `<Name>ConfigSO.cs` viết ở Bước 2b.2 — Unity tự sinh `Scripts/<Name>ConfigSO.cs.meta` chứa GUID thật của script. Báo lại cho Claude khi Unity đã compile xong (không cần vào menu Create Asset).
   2. **(Claude tự làm)** Đọc GUID từ dòng `guid:` trong `Scripts/<Name>ConfigSO.cs.meta` — không tự bịa/tự sinh GUID.
   3. **(Claude tự làm)** Viết trực tiếp `SO/<Name>ConfigSO.asset` (text YAML), lấy 1 SO asset đã có sẵn trong project làm khuôn cấu trúc (ví dụ `Assets/Features/School/SO/SchoolConfigSO.asset`):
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
          <map trực tiếp field JSON tại Designs/ServerConstant/<name>_config.json sang YAML (đúng key/value/kiểu dữ liệu, đã đọc thật ở Bước 2b.1) — nếu JSON server CHƯA có sẵn, để `config: {}` và ghi rõ trong README cần bấm Import tay sau khi BE cung cấp JSON>
      ```
      `fileID: 11500000` và anchor `&11400000` là hằng số Unity dùng cho MonoBehaviour gốc của 1 SO asset, không phải GUID — giữ nguyên như mẫu, không tự đổi. KHÔNG tạo `SO/<Name>ConfigSO.asset.meta` — để trống, Unity tự sinh GUID cho asset này ở lần mở/refresh Editor tiếp theo (không tự sinh GUID tay cho phần này).
   4. **(Tay)** Mở lại/refresh Unity để nó nhận diện asset mới và tự sinh `.asset.meta`, rồi kéo `SO/<Name>ConfigSO.asset` vào field `<name>Config` đã thêm ở Bước 2b.3 trên instance `DesignManager` — bước gán reference này vẫn làm tay vì đụng file `DesignManager.asset` lớn, nhiều feature khác đang tham chiếu.
   5. **(Tay, khuyến nghị)** Bấm nút `Import` trên Inspector của asset để Unity chạy lại đúng `ImportJson()` thật từ JSON — double-check phần Claude tự convert JSON→YAML ở bước 3 không lệch field/kiểu dữ liệu.
2. UI prefab cho `Window_<Name>` — phần dựng hierarchy đã tự động qua Editor script viết ở Bước 2c.3, chỉ còn phần tay:
   1. **(Tay)** Mở Unity, chạy menu `Tools > New Feature > <Name> > Generate UI Prefab` (viết ở Bước 2c.3) → sinh `Prefabs/Window_<Name>.prefab` với hierarchy + field đã gán sẵn.
   2. **(Tay)** Mở prefab, đối chiếu với mockup ở `Editor/~Fake/`, tinh chỉnh vị trí/kích thước/màu cho khớp pixel (generator chỉ dựng bản thô theo đúng cấu trúc, không pixel-perfect), gán sprite thật từ `Sprites/` nếu đã có, gán transition preset trên `UITransition` nếu muốn hiệu ứng show/hide.
   3. **(Tay)** Kéo prefab vào `UIPrefabManagerSO.prefabs` (asset quản lý toàn bộ UI, tại `Assets/Engine/...`), bấm nút Editor **"Generate Constant"** → sinh `UIConstantKey.<NAME>` trong `Assets/Scripts/Generated/UIConstants.cs`.
3. Thêm wrapper trong `Assets/Scripts/UI/UIManager.Window.cs`:
   ```csharp
   public void Show<Name>()
   {
       LoadAndShowUI(UIConstantKey.<NAME>);
   }
   ```
   (chỉ viết được SAU khi bước 2 đã sinh `UIConstantKey.<NAME>`, nếu không sẽ lỗi compile).
4. Tạo String Table Collection mới trong Unity Localization (table name PascalCase = tên feature, ví dụ `Tournament`), tạo các locale asset `_vi`/`_en`/`_fil` tương ứng dưới `Assets/Localization/StringTables/`. Chạy tool sinh key (`Assets/Scripts/Editor/BuildLocalizeTextKey.cs`) để sinh `LocalizeKey.Table.<NAME>` + các `LocalizeKey.Key.*`.
   - **Lưu ý bug đã gặp**: nếu value tiếng Việt có dấu bị ghi vào `.asset` mà KHÔNG bọc `"..."` trong YAML, `\uXXXX` sẽ hiện thô ngoài UI thay vì decode. Xem skill `unity-localization` phần D để check nhanh sau khi tạo/import bản dịch mới.
5. Thêm vào `AppLocalize.cs` (Claude viết được ngay sau khi Table đã tồn tại ở bước 4):
   ```csharp
   public string GetString<Name>(string localizationKey)
   {
       return GetString(localizationKey, LocalizeKey.Table.<NAME>);
   }
   ```
6. Đăng ký API service trong `Assets/Scripts/Networks/API/APIManager.cs`:
   ```csharp
   /// <summary><Name> feature API service.</summary>
   public <Name>APIService <Name> { get; private set; }
   ```
   và trong `Initialize()`: `<Name> = new <Name>APIService(apiClient, new AuthTokenProvider());`
7. Gọi `InitService()` ở startup — thêm `<Name>Service.Instance.InitService();` vào `FirstGetAPI()` trong `Assets/Scripts/Controller/MainMenuController.cs`, cùng chỗ với `SchoolService.Instance.InitService();`.

## Thứ tự đề xuất

Nếu resume, xem Bước -1 để nhảy đúng điểm Pending — danh sách dưới đây chỉ là thứ tự tham chiếu (chi tiết "làm sao" xem ở từng Bước tương ứng, không lặp lại ở đây):

1. Bước 0.1 → 0.5 — setup root/docs, hỏi + đọc docs/mockup, clarify phần thiếu, EnterPlanMode (chờ approve).
2. Bước 1 — tạo folder còn thiếu theo scope đã approve.
3. Bước 2a / 2b / 2d — viết `<Name>Service.cs`, `<Name>ConfigSO.cs` + wiring `DesignManager`/`ConstantDesign`, API layer.
4. Bước 3.1 — user mở Unity lấy GUID script → Claude viết `SO/<Name>ConfigSO.asset` → user gán vào `DesignManager`.
5. Bước 2c → 3.2 — thiết kế + viết `Window_<Name>.cs`/`Generate<Name>UI.cs` → user chạy MenuItem, tinh chỉnh, gán `UIPrefabManagerSO`.
6. Bước 3.3 — wrapper `ShowXxx()` (cần `UIConstantKey.<NAME>` đã sinh ở bước 5).
7. Bước 3.4 → 3.5 — String Table (tay) → `GetString<Name>()`.
8. Bước 3.6 → 3.7 — đăng ký `APIManager` + `MainMenuController`.
9. Cập nhật `API_SPEC.md`/`CONFIG_SCHEMA.md`, gợi ý chạy skill `unity-convention-check`.

Xuyên suốt các bước trên: sau mỗi phần việc hoàn thành, mỗi khi thêm method mới, hoặc mỗi khi phát hiện/fix bug, cập nhật ngay `REPORT.md` (Mô tả feature, Danh sách function, Changelog, Bug phát hiện/đã fix/còn lại) — xem mẫu ở Bước 1.

## Quy tắc chung
- Skill có thể được gọi lại nhiều lần cho cùng một feature — luôn kiểm tra checklist trong `Editor/ReadMe/README.md` và `REPORT.md` trước (Bước -1), không hỏi lại câu đã trả lời, không ghi đè file đã có, không lặp lại bước đã Done.
- `REPORT.md` là log sống, cập nhật ngay khi có phát sinh (không dồn cuối buổi) — không tự khai đã fix bug hoặc đã Done một phần việc trong REPORT.md nếu chưa verify thật trong code (cùng nguyên tắc với checklist README).
- Trước khi tạo/sửa bất kỳ file code nào (Bước 1 trở đi), PHẢI đã qua Bước 0.5 — kế hoạch được user approve qua `ExitPlanMode`. Không bỏ qua Plan Mode dù feature nhỏ.
- Không tự sửa file `.asset`/YAML nhị phân trừ khi user xác nhận rõ nội dung (rủi ro vỡ GUID/addressable). Ngoại lệ: `SO/<Name>ConfigSO.asset` theo đúng quy trình ở Bước 3.1 (GUID đọc thật từ Unity sinh ra, không tự bịa) — không áp dụng cho asset khác (`DesignManager.asset`, prefab, String Table...).
- Không tự bịa điều kiện unlock, tên URL API, cấu trúc JSON config, hay nội dung Postman collection — hỏi user hoặc lấy từ tài liệu/backend nếu chưa rõ. Nếu chưa có Postman collection, ghi rõ "chưa có" trong `README.md`, không tạo file giả.
- Sau khi viết xong mỗi function mới, liệt kê test case (happy path + edge case) và hỏi có muốn tạo Editor Tool/Inspector Button để test nhanh không (theo rule global).
