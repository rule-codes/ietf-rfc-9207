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
        for parameter in extensions where parameter.name == IETF.RFC.`9207`.Issuer.parameter {
            throw .repeatedParameter(parameter.name)
        }
        return try IETF.RFC.`6749`.Authorization.Response(
            code: code,
            state: state,
            extensions: [issuer.parameter] + extensions
        )
    }

    public static func issuer(
        in response: IETF.RFC.`6749`.Authorization.Response
    ) throws(IETF.RFC.`6749`.Error) -> IETF.RFC.`9207`.Issuer? {
        var found: IETF.RFC.`9207`.Issuer?
        for parameter in response.extensions where parameter.name == IETF.RFC.`9207`.Issuer.parameter {
            guard found == nil else { throw .repeatedParameter(parameter.name) }
            found = try IETF.RFC.`9207`.Issuer(parameter.value)
        }
        return found
    }

    public static func check(
        _ response: IETF.RFC.`6749`.Authorization.Response,
        issuer expected: IETF.RFC.`9207`.Issuer,
        absence: IETF.RFC.`9207`.Issuer.Absence
    ) throws(IETF.RFC.`6749`.Error) {
        guard let received = try issuer(in: response) else {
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
