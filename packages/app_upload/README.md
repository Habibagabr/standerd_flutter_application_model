# app_upload

Uploads files, large ones included, with progress, cancel and retry.

- `DioFileUploader` streams the file from disk (never all in memory) as
  multipart/form-data through the app's Dio. Dio's send timeout is off for
  uploads; a stalled connection (no byte sent for 60 s) fails instead.
- `UploadController` (a Cubit) holds the uploads for the UI.
- **No background uploads.** When the user leaves the app, running uploads
  stop and become *interrupted*; the app shows this when they come back.
  If the app was closed mid-upload, `restore()` finds it on the next start.
- Picking a file uses the system picker: **no storage permission** needed.

## Turn it on in an app
1. `pubspec.yaml`: `app_upload: {path: packages/app_upload}`.
2. Keep `lib/capabilities/upload/` and its `registerUploadCapability()`
   line in `lib/capabilities/capabilities.dart`; set `ApiEndpoints.upload`.

## Turn it off
Remove the dependency, delete `lib/capabilities/upload/` and the
`registerUploadCapability()` line.

## Resuming large uploads
A retry starts from the beginning. Resuming from the last byte needs the
server to support chunked / resumable uploads (e.g. tus); add it in
`DioFileUploader` once the API does.
