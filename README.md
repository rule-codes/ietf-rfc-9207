# ietf-rfc-9207

Use this package when an OAuth 2.0 authorization server names itself in its authorization response, or when a client checks that name to resist mix-up attacks. Make an `IETF.RFC.`9207`.Issuer` from the server's issuer identifier; send it with `IETF.RFC.`9207`.Authorization.response(issuer:)`. A client reads it back with `IETF.RFC.`9207`.Authorization.issuer(in:)` and compares it with the issuer it sent the request to with `IETF.RFC.`9207`.Authorization.check(_:issuer:absence:)`. Malformed input throws `IETF.RFC.`6749`.Error`. The package makes no HTTP requests; the authorization code grant itself is ietf-rfc-6749, and the issuer's metadata is ietf-rfc-8414.

Class: standard.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-9207", branch: "main")`
- `.product(name: "IETF RFC 9207", package: "ietf-rfc-9207")`

## Products

- `IETF RFC 9207` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_9207

- `IETF.RFC.9207` (enum)
- `IETF.RFC.9207.Issuer` (struct)
- `IETF.RFC.9207.Issuer.Absence` (enum)

## Laws

- An issuer is an https URL with no query and no fragment, as RFC 8414 section 2 defines the issuer identifier. Other values are refused as `invalidParameter`.
- The response writes `iss` after the RFC 6749 parameters and before the other `extensions` (section 2). An extension named `iss` is refused as `repeatedParameter` when the initializer already writes it.
- Reading a response with `iss` twice is refused as `repeatedParameter`. A response without `iss` has no issuer.
- `check(issuer:absence:)` compares the issuer with the expected one by simple string comparison (section 2.4, RFC 3986 section 6.2.1). A different issuer is refused as `invalidParameter`. A missing issuer is refused as `missingParameter` when the absence is `.forbidden`, which the client passes when the server's metadata has `authorization_response_iss_parameter_supported` true; with `.allowed` it passes.
- Only the success response carries `iss` here: RFC 6749's error response holds no extension parameters.
- Writing a response and reading it back gives an equal response, with the same issuer.
