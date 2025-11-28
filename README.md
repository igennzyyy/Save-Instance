UniversalSynSaveInstance - fork / tweaks

Summary
- This repository contains a patched `saveinstance.luau` that:
  - Prefers saving the original `Source` of scripts when readable (avoids unnecessary decompilation).
  - Adds a best-effort Terrain export: tries `Terrain:Serialize()` then `Terrain:ReadVoxels()` and stores payload as a `Script` named `TerrainData` inside the saved file.

Notes about Xeno executor
- These improvements assume your executor (Xeno) allows reading `Instance.Source` for Script/ModuleScript/LocalScript. If Xeno provides that access, script source will be copied exactly.
- Terrain export works only if the executor exposes `Terrain:Serialize()` or `Terrain:ReadVoxels()`.

Files added
- `tools/restore_terrain.lua` - helper you run in Studio to restore terrain payload stored in the `TerrainData` Script.
- `README.md` - this file.

How to use
1) Save place using the patched `saveinstance.luau` as usual. The output will contain a Script named `TerrainData` if terrain export succeeded.
2) Open the saved place in Studio.
3) Run `tools/restore_terrain.lua` in Studio (Command Bar or paste into a Script and run). The helper will attempt to call `workspace.Terrain:Deserialize(payload)` automatically.

If automatic restore fails
- The payload is still present inside the `TerrainData` Script. Manually open it and run `workspace.Terrain:Deserialize(payload)` in Studio's Command Bar.
- If the payload was produced by a `ReadVoxels` fallback, you may need a custom restore that calls `Terrain:WriteVoxels` with matching Region3/resolution and voxel buffer.

Committing & pushing
In PowerShell (Windows) run:

```powershell
cd 'd:\Github\Save-Instance'
git add saveinstance.luau tools/restore_terrain.lua README.md
git commit -m "Prefer instance.Source when available; add best-effort Terrain export and restore helper"
git push origin main
```

(Adjust branch name if your repo uses `master` or another branch.)

Want me to:
- Add a more robust voxel export/restore (binary base64 + writevoxels) — I can implement that.
- Create a unit-test-like static linter for potential syntax errors.
- Prepare a release commit/CHANGELOG entry.
