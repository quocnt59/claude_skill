---
name: fake-response
description: Apply Optimistic UI / Fake Response pattern to a service method. Finds API claim methods in a feature's Service file, extracts predicted reward data from DesignSO, restructures the async flow to show fake rewards immediately, then verifies against real API response. Slash-command: `/fake-response [FeatureName] [ServiceFile.cs]`
version: 1.0.0
---

# Fake Response — Optimistic UI Pattern (bombtank_rework)

Áp dụng Optimistic UI cho các hàm claim reward trong một `*Service.cs`: hiển thị phần thưởng giả (từ DesignSO) ngay lập tức, sau đó await API, so sánh kết quả và thông báo nếu lệch.

## Cú pháp slash command

`/fake-response [FeatureName] [ServiceFile.cs]`

- `FeatureName`: tên feature (ví dụ `Vip`, `Quest`, `BattlePass`).
- `ServiceFile.cs`: đường dẫn tới file Service (ví dụ `Assets/Features/Vip/Scripts/VipService.cs`). Có thể bỏ qua nếu rõ từ ngữ cảnh.

---

## Bước 0 — Xác định target

0. Đọc checklist `Docs/Features/FakeResponse.md` để biết API nào đã làm / chưa làm và các ghi chú riêng (fake source, optimistic state, bug sync resource).
1. Lấy `FeatureName` và `ServiceFile` từ args hoặc ngữ cảnh hội thoại.
2. Đọc `ServiceFile.cs` để tìm tất cả hàm `public async void` có call API và invoke callback reward (pattern: `onRewarded?.Invoke`, `onComplete?.Invoke`, hoặc tương tự).
3. Tìm DesignSO tương ứng — thường là `DesignManager.Instance.<featureNameCamelCase>Config`, đọc SO đó để hiểu struct reward (fields `daily_rewards`, `rewards`, `points`, v.v.).
4. Tìm các UI file gọi các hàm đó (grep `<ServiceClass>.Instance.<MethodName>` hoặc `<serviceField>.<MethodName>`).
5. Liệt kê danh sách hàm phù hợp để áp dụng pattern, **hỏi user xác nhận** trước khi implement.

---

## Bước 1 — Phân tích từng hàm

Với mỗi hàm được chọn, xác định:

| Thông tin | Cách lấy |
|---|---|
| **Tên method** | Từ file Service |
| **Callback signature** | `Action<T>` của `onRewarded` / `onComplete` |
| **Fake response source** | Field trong DesignSO struct tương ứng VIP level / quest id / v.v. |
| **Optimistic local state** | Field trong `_data` cần set ngay (ví dụ `claimed_today = true`) |
| **Revert on fail** | Field đó reset về giá trị ban đầu khi API fail |
| **Guard flag name** | `_isClaiming<ActionName>` (ví dụ `_isClaimingDailyReward`) |

---

## Bước 2 — Thêm guard flags

Thêm vào fields của Service class:

```csharp
/// <summary>Guard flag preventing concurrent <ActionName> calls.</summary>
private bool _isClaiming<ActionName>;
```

Thêm reset trong `Clear()`:

```csharp
_isClaiming<ActionName> = false;
```

---

## Bước 3 — Tạo `BuildFakeResponse<MethodName>`

Tách logic build fake response thành private method riêng (đặt gần các hàm Claim):

```csharp
/// <summary>Builds predicted <description> from DesignSO for optimistic UI.</summary>
/// <param name="<key>">Lookup key (level / id / etc.).</param>
/// <returns><Return type description></returns>
private <ReturnType> BuildFakeResponse<MethodName>(<KeyType> <key>)
{
    AppLogger.Log($"[<ClassName>][BuildFakeResponse<MethodName>] <key>={<key>}");
    var config = DesignManager.Instance.<configField>.GetLevel(<key>); // hoặc GetById / v.v.
    // ... build và return fake response từ config
}
```

**Quy tắc build:**
- Nếu reward là `T[]` → aggregate thành `Dictionary<string, int>` (gộp cùng id)
- Nếu reward là scalar (int points) → trả `(int points, Dictionary<string, int> rewards)` dạng tuple
- Nếu không có reward struct → `Dictionary<string, int>` rỗng (không null)

---

## Bước 4 — Restructure hàm Claim

**Signature mới** — thêm 2 optional callback:

```csharp
public async void <MethodName>(
    Action<<T>> onRewarded = null,
    Action onFailed = null,        // UI revert khi API fail
    Action onApiSuccess = null)    // UI refresh sau khi GetState() hoàn tất
```

**Flow mới bắt buộc:**

```csharp
AppLogger.Log("[<Class>][<Method>] Called");
if (_isClaiming<ActionName>) return;          // double-tap guard
_isClaiming<ActionName> = true;
try
{
    var fakeResponse = BuildFakeResponse<MethodName>(<key>);

    // --- OPTIMISTIC ---
    if (_data?.<localStateField> != null) _data.<localStateField>.<flag> = true;
    onRewarded?.Invoke(fakeResponse.<Count> > 0 ? fakeResponse : null);  // invoke ngay

    // --- API ---
    var resp = await APIManager.Instance.<Feature>.<ApiMethod>();
    if (resp.IsSuccess() && resp.data != null)
    {
        // cập nhật _data từ resp
        await GetState();

        // build realResponse từ resp
        var realResponse = ...;

        if (!OptimisticRewardHelper.CompareRewards(fakeResponse, realResponse))
            OptimisticRewardHelper.ShowMismatchNotification("<FeatureMethod>");

        onApiSuccess?.Invoke();
        return;
    }

    // --- FAIL ---
    AppLogger.LogError($"[<Class>][<Method>] API failed: {resp.message}");
    if (_data?.<localStateField> != null) _data.<localStateField>.<flag> = false; // revert
    onFailed?.Invoke();
}
catch (Exception e)
{
    AppLogger.LogError($"[<Class>][<Method>] Exception: {e}");
    if (_data?.<localStateField> != null) _data.<localStateField>.<flag> = false;
    onFailed?.Invoke();
}
finally
{
    _isClaiming<ActionName> = false;   // luôn release guard
}
```

**BẮT BUỘC bỏ** `UIManager.Instance.ShowLoadingScreen()` / `HideLoadingScreen()` khỏi hàm này — optimistic UI không block người dùng.

---

## Bước 5 — Cập nhật UI caller

Trong UI file gọi hàm Claim, sửa call site:

```csharp
<service>.<MethodName>(
    onRewarded: <originalCallback>,
    onFailed: Refresh,        // revert UI nếu API fail
    onApiSuccess: Refresh);   // sync UI với data server sau GetState()
```

Nếu original callback đã có `Refresh()` bên trong → giữ nguyên (không xóa), vẫn thêm `onApiSuccess: Refresh` để cover trường hợp level-up hoặc data thay đổi sau API.

---

## Bước 6 — Kiểm tra `using` và dependency

- `OptimisticRewardHelper` nằm tại `Assets/Scripts/Utils/OptimisticRewardHelper.cs` — không cần `using` thêm (global namespace).
- `using NHNEngine.Core;` — cần có để dùng `AppLogger`.
- Không thêm `using` cho các type đã resolve được qua global namespace.

---

## Bước 7 — Review và test cases

Sau khi implement, liệt kê test cases:

| Scenario | Expected |
|---|---|
| Happy path (API khớp DesignSO) | Popup hiện ngay, no notification |
| API trả về khác amount/id | Popup đã hiện, slide "Reward synced from server" |
| API timeout / fail | Popup không hiện (null guard), button re-enabled qua `onFailed → Refresh` |
| Double-tap | Lần 2 bị guard block (`_isClaiming = true`), không gọi API 2 lần |
| Level-up sau claim points | `onApiSuccess → Refresh` cập nhật XP bar / level badge |

---

## Quy tắc bất biến

- **Không dùng `Debug.Log`** — luôn `AppLogger.Log` / `AppLogger.LogError` với prefix `[ClassName][MethodName]`.
- **Không tự commit** — chỉ implement, không push hay commit khi chưa được yêu cầu rõ ràng.
- XML doc comment (`/// <summary>`) cho mọi method và field thêm mới — tiếng Anh.
- Explicit access modifier cho mọi field/method.
- Sau khi xong, tick `[x]` API tương ứng trong checklist `Docs/Features/FakeResponse.md` (mục C1–C3, theo Definition of Done).
- Hỏi user có muốn áp dụng cho API tiếp theo không — theo thứ tự ưu tiên trong `Docs/Features/FakeResponse.md` (C1 → C2 → C3).
