# Workaround: `optional-xml-child-from-xml-null`

- **Issue**: https://github.com/arrrrny/zuraffa_minio/issues/69
- **Owning repo**: `arrrrny/zuraffa_minio`
- **Status**: Active

## Why

76 call sites in `lib/src/minio_models_generated/` invoke
`*Xml.fromXml(getProp(xml, ...))` unconditionally without checking for `null`.
As a result, absent optional nested XML elements (such as `cORSRules` on an
empty `CORSConfiguration`) deserialize into non-null all-null model instances
instead of `null`.

## What

- `example/lib/model_checks.dart` (`runReq07`): logs the non-null empty
  `CORSRule` returned for an empty `CORSConfiguration` instead of failing, and
  asserts its fields are all `null`.

## Proper Implementation Plan

1. Guard optional child `getProp(xml, ...)` lookups in the generated `*Xml`
   deserializers (and fix the generator source so regeneration preserves it).
2. Add unit tests covering empty `CORSConfiguration` and
   `WebsiteConfiguration` round-trips.

## Exit Criteria

- `arrrrny/zuraffa_minio#69` is merged.
- The workaround check in `example/lib/model_checks.dart` is replaced by the
  strict `expectEq(..., null, ...)` assertion.
