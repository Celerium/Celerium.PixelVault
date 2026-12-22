# How to contribute to this module

## **Did you find a bug?**

* **Ensure the bug was not already reported** by searching on GitHub under [Issues](https://github.com/Celerium/Celerium.PixelVault/issues).

* If you're unable to find an open issue addressing the problem, [open a new one](https://github.com/Celerium/Celerium.PixelVault/issues/new). Be sure to include a **title and clear description**, as much relevant information as possible, and a **code sample** or an **executable test case** demonstrating the expected behavior that is not occurring.

## **Did you write a patch that fixes a bug?**

* Open a new GitHub pull request (PR) with the patch.

* Ensure the PR description clearly describes the problem and solution. Include the relevant issue number if applicable.

## **Do you intend to add a new feature or change an existing one?**

* Suggest your change by creating a GitHub issue tagged with "Enhancement"

* Create a branch and start working on your new feature, following feedback from the community.

* Once the new feature is ready, submit a pull request. If the feature is accepted and has passed all CI testing, the pull request will be approved.

## **Working on the module**

* Read [AGENTS.md](https://github.com/Celerium/Celerium.PixelVault/blob/main/AGENTS.md) first, it holds the naming, help, logging, testing, & build rules for this repository.

* Commands use PascalCase, the `PixelVault` noun prefix, & a matching `PV` alias, for example `Get-PixelVaultAspectRatio` & `Get-PVAspectRatio`. Every function in `Celerium.PixelVault/Private` & `Celerium.PixelVault/Public` is exported.

* Size presets, display profiles, card types, & the download sources of the portable applications live in `Celerium.PixelVault/Resources/PixelVaultPresets.psd1`. Add a device or a size there instead of in a function.

* Install the prerequisites, the portable applications, & run the tests before opening a pull request:

  ```powershell
  ./build/Install-Prerequisites.ps1
  Import-Module ./Celerium.PixelVault/Celerium.PixelVault.psd1
  Install-PixelVaultApplication
  ./build/Invoke-PesterTests.ps1 -Version 1.0.0 -BuildTarget notBuilt
  ```

  The module supports 64-bit (x64) Windows only. The tests must pass on Windows PowerShell 5.1 and PowerShell 7+ on Windows. Tests tagged `Integration` run the portable applications & are skipped when they are not installed. Tests tagged `Online` check the documentation links & are excluded by default.

* Regenerate the documentation with `./build/Invoke-HelpContent.ps1`, do not edit `docs` by hand. New functions must be added to `docs/functions.csv`. `./build/New-Command.ps1 -Name <Verb-Noun> -Category <Category>` scaffolds a new function with its help & manifest entry.

* Never commit the portable applications (`build/Applications` is ignored) or any credential.

Thanks! :heart:

---

> Based off of the Ruby on Rails project [contribution guide](https://github.com/rails/rails/blob/master/CONTRIBUTING.md).
