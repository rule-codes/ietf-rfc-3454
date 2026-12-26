# ietf-rfc-3454

Use this package when you prepare an internationalized string with stringprep (RFC 3454): its tables of mappings and prohibited code points, and the algorithm a profile such as SASLprep or nameprep runs.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-3454", branch: "main")`
- `.product(name: "IETF RFC 3454", package: "ietf-rfc-3454")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Lazy` here has the same name as the one of guillermomuntaner/Burritos; to use both, write:

`.product(name: "Burritos", package: "Burritos", moduleAliases: ["Lazy": "BurritosLazy"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 3454` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_3454

- `IETF.RFC.3454` (enum)
- `IETF.RFC.3454.Error` (enum)
- `IETF.RFC.3454.Profile` (struct)
- `IETF.RFC.3454.Profile.Mapping` (struct)
- `IETF.RFC.3454.Profile.Strings` (enum)
- `IETF.RFC.3454.Table` (enum)
