# APK Projects

Windows scripts for decoding APKs with Apktool, editing resources such as launcher icons, and rebuilding and signing the resulting APKs. Use APKs and artwork you have permission to modify.

## Requirements

- Windows PowerShell and a Java JDK. Make sure `java` and `apktool` are on your `PATH`. See the [Apktool installation guide](https://apktool.org/docs/install/).
- Android SDK Build Tools with `zipalign.exe` and `apksigner.bat`. The signing script expects `C:\Android\build-tools\35.0.0`. Update `$buildTools` in `sign-apks.ps1` if your installation uses a different path.
- Your own signing keystore saved locally as `custom.keystore`. Set `$keyAlias` in `sign-apks.ps1` to the alias in your keystore and enter your password when prompted. You can create a keystore with the JDK's `keytool`.

## Decode, edit, and rebuild

1. Put the APK you want to edit in `original/`.
2. Run `decode.bat`. It creates a folder for each APK in `Game asset code/` and skips folders that already exist.
3. Edit the resources in `Game asset code/<apk-name>/res/`. Follow the icon guide below if you want to change the launcher icon.
4. Run `run.bat` to rebuild the APKs into `input/`, then align, sign, and verify them. Check the signing output and look for `output/<apk-name>-signed.apk`.

## Create a launcher icon

1. Open [IconKitchen](https://icon.kitchen/) and select **Android**.
2. Upload a square image with a transparent background, or choose an icon from the built-in clip art. Set a background and adjust the padding so the artwork fits the different launcher shapes in the preview.
3. Set the filename to `ic_launcher`, enable **Themed** for a monochrome icon, and download and extract the ZIP.
4. Copy the exported launcher resources into `Game asset code/<apk-name>/res/`, merging the matching `mipmap-*` folders. Replace `ic_launcher.png` for each density and keep the adaptive icon XML and its foreground, background, and monochrome resources together. Check that each resource referenced by the XML exists.
5. Check the app's `AndroidManifest.xml` for `android:icon` and, if present, `android:roundIcon`. Match the generated names to those references. The existing `mhrise` project uses `@mipmap/ic_launcher`.
6. Run `run.bat` and check the rebuilt app's icon on an Android device or emulator.

Roman Nurik's [Android Asset Studio GitHub repository](https://github.com/romannurik/AndroidAssetStudio) contains IconKitchen's predecessor and directs users to IconKitchen.

## Prepare the GitHub upload

Commit this README and the `.bat` and `.ps1` scripts. Keep `custom.keystore` and signing passwords private. Leave APKs in `original/`, `input/`, and `output/` and decoded app files in `Game asset code/` out of the upload unless you intend to distribute those files and have permission to do so.
