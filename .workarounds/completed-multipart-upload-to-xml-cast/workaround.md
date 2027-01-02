# Workaround: `completed-multipart-upload-to-xml-cast`

- **Issue**: https://github.com/arrrrny/zuraffa_minio/issues/68
- **Owning repo**: `arrrrny/zuraffa_minio`
- **Status**: Active

## Why

In `lib/src/minio_models_generated/core_assorted.dart`,
`CompletedPartXml.toXml()` returns `builder.buildDocument().rootElement`
(`XmlElement`), whereas `CompletedMultipartUploadXml.toXml()` casts
`(parts!.toXml() as XmlDocument).rootElement.children`, throwing a `TypeError`
at runtime whenever `parts != null`.

## What

- `example/bin/zuraffa_minio_example.dart` (`_runReq03`): verifies
  `CompletedMultipartUploadXml.fromXml(...)` directly from parsed XML and
  guards `completedMp.toXml()` behind a note referencing #68.

## Proper Implementation Plan

1. Update `CompletedMultipartUploadXml.toXml()` (or regenerate safely while
   preserving `CompleteMultipartUpload.toXml()`) so it accepts `XmlElement`
   without an invalid cast to `XmlDocument`.
2. Add a unit test verifying round-trip serialization of
   `CompletedMultipartUpload`.

## Exit Criteria

- `arrrrny/zuraffa_minio#68` is merged.
- The guard in `example/bin/zuraffa_minio_example.dart` is replaced by the
  direct `completedMp.toXml()` round-trip assertion.
