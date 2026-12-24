public import IETF_RFC_6749

extension IETF.RFC.`9207` {

    @frozen public enum Authorization {}
}

extension IETF.RFC.`9207`.Authorization {

    public static func response(
        code: IETF.RFC.`6749`.Authorization.Code,
        state: IETF.RFC.`6749`.State? = nil,
        issuer: IETF.RFC.`9207`.Issuer,
        extensions: [IETF.RFC.`6749`.Parameter] = []
    ) throws(IETF.RFC.`6749`.Error) -> IETF.RFC.`6749`.Authorization.Response {
        try IETF.RFC.`6749`.Authorization.Response(
            code: code,
            state: state,
            extensions: adding(issuer, to: extensions)
        )
    }

    public static func error(
        code: IETF.RFC.`6749`.Authorization.Error.Code,
        description: String? = nil,
        uri: IETF.RFC.`3986`.URI? = nil,
        state: IETF.RFC.`6749`.State? = nil,
        issuer: IETF.RFC.`9207`.Issuer,
        extensions: [IETF.RFC.`6749`.Parameter] = []
    ) throws(IETF.RFC.`6749`.Error) -> IETF.RFC.`6749`.Authorization.Error {
        try IETF.RFC.`6749`.Authorization.Error(
            code: code,
            description: description,
            uri: uri,
            state: state,
            extensions: adding(issuer, to: extensions)
        )
    }

    public static func issuer(
        in response: IETF.RFC.`6749`.Authorization.Response
    ) throws(IETF.RFC.`6749`.Error) -> IETF.RFC.`9207`.Issuer? {
        try issuer(among: response.extensions)
    }

    public static func issuer(
        in error: IETF.RFC.`6749`.Authorization.Error
    ) throws(IETF.RFC.`6749`.Error) -> IETF.RFC.`9207`.Issuer? {
        try issuer(among: error.extensions)
    }

    public static func check(
        _ response: IETF.RFC.`6749`.Authorization.Response,
        issuer expected: IETF.RFC.`9207`.Issuer,
        absence: IETF.RFC.`9207`.Issuer.Absence
    ) throws(IETF.RFC.`6749`.Error) {
        try check(issuer(in: response), against: expected, absence: absence)
    }

    public static func check(
        _ error: IETF.RFC.`6749`.Authorization.Error,
        issuer expected: IETF.RFC.`9207`.Issuer,
        absence: IETF.RFC.`9207`.Issuer.Absence
    ) throws(IETF.RFC.`6749`.Error) {
        try check(issuer(in: error), against: expected, absence: absence)
    }
}

extension IETF.RFC.`9207`.Authorization {

    private static func adding(
        _ issuer: IETF.RFC.`9207`.Issuer,
        to extensions: [IETF.RFC.`6749`.Parameter]
    ) throws(IETF.RFC.`6749`.Error) -> [IETF.RFC.`6749`.Parameter] {
        for parameter in extensions where parameter.name == IETF.RFC.`9207`.Issuer.parameter {
            throw .repeatedParameter(parameter.name)
        }
        return [issuer.parameter] + extensions
    }

    private static func issuer(
        among parameters: [IETF.RFC.`6749`.Parameter]
    ) throws(IETF.RFC.`6749`.Error) -> IETF.RFC.`9207`.Issuer? {
        var found: IETF.RFC.`9207`.Issuer?
        for parameter in parameters where parameter.name == IETF.RFC.`9207`.Issuer.parameter {
            guard found == nil else { throw .repeatedParameter(parameter.name) }
            found = try IETF.RFC.`9207`.Issuer(parameter.value)
        }
        return found
    }

    private static func check(
        _ received: IETF.RFC.`9207`.Issuer?,
        against expected: IETF.RFC.`9207`.Issuer,
        absence: IETF.RFC.`9207`.Issuer.Absence
    ) throws(IETF.RFC.`6749`.Error) {
        guard let received else {
            if absence == .forbidden { throw .missingParameter(IETF.RFC.`9207`.Issuer.parameter) }
            return
        }
        guard received.uri.value == expected.uri.value else {
            throw .invalidParameter(
                IETF.RFC.`9207`.Issuer.parameter,
                reason: "must be '\(expected.uri.value)', found '\(received.uri.value)'"
            )
        }
    }
}
