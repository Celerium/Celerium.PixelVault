# Examples

Basic usage examples for the Celerium.PixelVault module.

| File | What it shows |
|------|---------------|
| [Invoke-PixelVaultExample.ps1](Invoke-PixelVaultExample.ps1) | Installs the applications, analyzes the example images, & converts them to every size |
| [Images/Original](Images/Original) | Example card scans, sprites, & animated GIFs to test with |

Run an example from the repository root:

```powershell
./examples/Invoke-PixelVaultExample.ps1 -Verbose
```

The results are written to `examples/Images/Original/converted`, which is not committed. The original images are never changed.
