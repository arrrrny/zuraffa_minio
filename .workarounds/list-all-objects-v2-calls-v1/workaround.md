# Workaround: `list-all-objects-v2-calls-v1`

- **Issue**: https://github.com/arrrrny/zuraffa_minio/issues/64
- **Owning repo**: `arrrrny/zuraffa_minio`
- **Status**: Active

## Why

`Minio.listAllObjectsV2` (delegating to `_ListOps.listAllObjectsV2` in
`lib/src/minio/minio_list.dart`) calls `listObjects(...)` (ListObjects V1)
instead of `listObjectsV2(...)`. As a result, requests issued by
`listAllObjectsV2` omit the `list-type=2` query parameter.

## What

- `example/bin/zuraffa_minio_example.dart` (`_runReq02`): logs the observed
  missing `list-type=2` query parameter for `listAllObjectsV2` instead of
  failing, and additionally verifies `listObjectsV2` directly (which does send
  `list-type=2`).

## Proper Implementation Plan

1. Change `lib/src/minio/minio_list.dart` (`_ListOps.listAllObjectsV2`) to call
   `listObjectsV2(bucket, prefix: prefix, recursive: recursive)`.
2. Add a regression test verifying `list-type=2` is sent.

## Exit Criteria

- `arrrrny/zuraffa_minio#64` is merged.
- The workaround check in `example/bin/zuraffa_minio_example.dart` is replaced
  by the strict `list-type=2` assertion on `listAllObjectsV2`.
