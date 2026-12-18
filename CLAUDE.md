# Unity Developer Rules

## Project Context
Unity 6000.3 · URP · Android/iOS
Core: UniTask, DOTween, NHNEngine.Core (AppLogger), NGO (networking), Odin Inspector

## Workflow
- Task ≤ 2 file, không đổi API → làm luôn.
- Task ≥ 3 file hoặc đổi kiến trúc → đề xuất (ưu/nhược Performance) + chờ confirm.
- Chỉ research GitHub khi tính năng thực sự mới/phức tạp với Unity.
- Không tự `git commit` / `git push` — chỉ khi được yêu cầu rõ ràng trong turn hiện tại.

## Coding Standards
- PascalCase (Class/Method), `_camelCase` (private field), Explicit access modifiers.
- `[SerializeField]` thay vì public field. `[Tooltip]` thay vì XML doc cho private field.
- XML doc (`/// <summary>`) cho public/protected method và class — tiếng Anh.
- Cache GetComponent trong Awake/Start. Không LINQ/new/string concat trong Update.

## Logging
- AppLogger.Log/LogError (`using NHNEngine.Core;`) — format: `[Class][Method] msg`.
- Log ở entry point & business logic. Không log trong Update/loop/getter/setter.

## Scope
- Chỉ làm đúng yêu cầu. Không thêm abstraction hay refactor code ngoài scope.
- Khi refactor: không đổi tên/signature public API trừ khi được yêu cầu rõ ràng.
- Không sửa .unity/.prefab/.asset bằng text — hỏi trước.

## Verification (chỉ khi có async/network/shared state)
- Liệt kê test case ngắn gọn (happy path + edge case).
- Hỏi về Editor Tool/ContextMenu nếu không test được bằng Play Mode.

<!-- CODEGRAPH_START -->
## CodeGraph
In repositories indexed by CodeGraph (a `.codegraph/` directory exists at the repo root), reach for it BEFORE grep/find or reading files when you need to understand or locate code:
- **MCP tool** (when available): `codegraph_explore` answers most code questions in one call — the relevant symbols' verbatim source plus the call paths between them, including dynamic-dispatch hops grep can't follow. Name a file or symbol in the query to read its current line-numbered source. If it's listed but deferred, load it by name via tool search.
- **Shell** (always works): `codegraph explore "<symbol names or question>"` prints the same output.

If there is no `.codegraph/` directory, skip CodeGraph entirely — indexing is the user's decision.
<!-- CODEGRAPH_END -->
