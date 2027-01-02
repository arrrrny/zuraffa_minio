# Workaround: `complete-multipart-unsorted-parts`

- **Issue**: https://github.com/arrrrny/zuraffa_minio/issues/67
- **Owning repo**: `arrrrny/zuraffa_minio`
- **Status**: Active

## Why

`_MultipartOps.completeMultipartUpload` in `lib/src/minio/minio_multipart.dart`
serializes `parts` in caller order without sorting by `partNumber`. Unlike
`MinioUploader.close()`, passing out-of-order parts produces invalid S3 XML
order (`InvalidPartOrder`).

## What

- `example/bin/zuraffa_minio_example.dart` (`_runReq03`): logs the unsorted
  `PartNumber` order when out-of-order parts are passed, and confirms callers
  must pre-sort `parts` until #67 lands.

## Proper Implementation Plan

1. Copy and sort `parts` by `(a.partNumber ?? 0).compareTo(b.partNumber ?? 0)`
   in `_MultipartOps.completeMultipartUpload`.
2. Add a unit test verifying out-of-order inputs emit sorted `<PartNumber>` XML.

## Exit Criteria

- `arrrrny/zuraffa_minio#67` is merged.
- The workaround check in `example/bin/zuraffa_minio_example.dart` is replaced
  by the strict `[1, 2]` assertion.
