# Microsoft Store MSIX Packaging Guide

My Little Pet Plus (v1.6.0+, free on the [Microsoft Store](https://apps.microsoft.com/detail/9PD69QVBF32D)) uses an unsigned onedir PyInstaller MSIX workflow built from `teja-pet/plus_main.py`.

## Packaging Files

- `packaging/MyLittlePetPlusStore.spec` — PyInstaller onedir spec outputting `release-store/MyLittlePetPlus/MyLittlePetPlus.exe` with bundled `_internal/assets` and `pet.ico`.
- `packaging/prepare_store.py` — Validates payload hygiene (rejects `.env`, `.pfx`, `.pem`, `.key`, save files, or symlinks), generates `StoreAssets/` logos, writes `AppxManifest.xml` (`1.6.0.0`, `runFullTrust`, `mediumIL`), and records SHA-256 hashes in `<stage>-inventory.json`.
- `packaging/verify_store_package.py` — Verifies every file inside the packed `.msix` matches the staged SHA-256 inventory with zero extra files.
- `packaging/Build-StorePreview.ps1` — Runs the full clean PyInstaller build, staging, Microsoft-signed `makeappx.exe` packing, and package verification without signing, installing, or uploading.
- `packaging/store-identity.example.json` — Template for local Partner Center identity fields. Copy to `packaging/store-identity.local.json` (gitignored) for real Store candidates.

## Save Location

The packaged Plus app writes player saves to `%LOCALAPPDATA%/MyLittlePetPlus/save` and automatically migrates legacy saves from `%LOCALAPPDATA%/MyLittlePetPlusTest/save` when present.

## Reproducible Local Commands

### 1. Run packaging safety tests

```powershell
python -m unittest discover -s packaging/tests
```

### 2. Build a local preview MSIX (not for Store submission)

```powershell
powershell -ExecutionPolicy Bypass -File packaging/Build-StorePreview.ps1 `
  -MakeAppx "C:\Program Files (x86)\Windows Kits\10\bin\10.0.26100.0\x64\makeappx.exe"
```

Outputs `release-store/NOT-FOR-SUBMISSION-Plus-Preview-<timestamp>.msix` (gitignored).

### 3. Build an unsigned Microsoft Store candidate

Copy `packaging/store-identity.example.json` to `packaging/store-identity.local.json`, fill in your exact Partner Center `name`, `publisher` (`CN=...`), `publisherDisplayName`, and `displayName`, then run:

```powershell
powershell -ExecutionPolicy Bypass -File packaging/Build-StorePreview.ps1 `
  -MakeAppx "C:\Program Files (x86)\Windows Kits\10\bin\10.0.26100.0\x64\makeappx.exe" `
  -IdentityFile packaging/store-identity.local.json
```

Outputs `release-store/UNSIGNED-STORE-CANDIDATE-<timestamp>.msix` (gitignored) ready for Windows App Certification Kit testing and Partner Center upload (where Microsoft signs the Store package).
