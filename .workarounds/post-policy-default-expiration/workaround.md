# Workaround: `post-policy-default-expiration`

- **Issue**: https://github.com/arrrrny/zuraffa_minio/issues/65
- **Owning repo**: `arrrrny/zuraffa_minio`
- **Status**: Active

## Why

In `lib/src/minio/minio_presigned.dart` (`_PresignedOps.presignedPostPolicy`),
`expires.add(const Duration(days: 7));` ignores the returned `DateTime`, so a
`PostPolicy` without an explicit expiration gets signed with `now` instead of
`now + 7 days`.

## What

- `example/bin/zuraffa_minio_example.dart` (`_runReq02`): logs the defective
  default expiration instead of failing, and verifies `presignedPostPolicy`
  with an explicit `setExpires(...)` value.

## Proper Implementation Plan

1. Change `lib/src/minio/minio_presigned.dart` to assign
   `expires = expires.add(const Duration(days: 7));`.
2. Add a unit test verifying the default expiration is 7 days in the future.

## Exit Criteria

- `arrrrny/zuraffa_minio#65` is merged.
- The workaround check in `example/bin/zuraffa_minio_example.dart` is replaced
  by the strict `> now + 6 days` assertion on the default expiration.
