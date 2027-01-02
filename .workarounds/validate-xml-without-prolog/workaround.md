# Workaround: `validate-xml-without-prolog`

- **Issue**: https://github.com/arrrrny/zuraffa_minio/issues/66
- **Owning repo**: `arrrrny/zuraffa_minio`
- **Status**: Active

## Why

`validate()` in `lib/src/minio_helpers.dart` only parses S3 `<Error>` XML when
`response.body.startsWith('<?xml')`. Responses omitting the optional XML
declaration fall back to `response.reasonPhrase`, losing `<Code>` and
`<Message>`.

## What

- `example/bin/zuraffa_minio_example.dart` (`_runReq02`): logs the fallback
  message when `<?xml` is omitted instead of failing, and confirms `<Error>` XML
  with the prolog parses properly.

## Proper Implementation Plan

1. Parse trimmed XML bodies starting with `<?xml` or `<Error` in `validate()`,
   catching `XmlException` cleanly.
2. Catch `XmlException` in `validateStreamed()` and throw
   `MinioInvalidXMLError`.
3. Add unit tests for both helpers.

## Exit Criteria

- `arrrrny/zuraffa_minio#66` is merged.
- The workaround check in `example/bin/zuraffa_minio_example.dart` is replaced
  by the strict assertion expecting `'Denied without prolog'`.
