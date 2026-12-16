public import IETF_RFC_6749

extension IETF.RFC.`6749`.Authorization.Response {

    public init(
        code: IETF.RFC.`6749`.Authorization.Code,
        state: IETF.RFC.`6749`.State? = nil,
        issuer: IETF.RFC.`9207`.Issuer,
        extensions: [IETF.RFC.`6749`.Parameter] = []
    ) throws(IETF.RFC.`6749`.Error) {
        for parameter in extensions where parameter.name == IETF.RFC.`9207`.Issuer.parameter {
            throw .repeatedParameter(parameter.name)
        }
        try self.init(code: code, state: state, extensions: [issuer.parameter] + extensions)
    }

    public var issuer: IETF.RFC.`9207`.Issuer? {
        get throws(IETF.RFC.`6749`.Error) {
            var found: IETF.RFC.`9207`.Issuer?
            for parameter in extensions where parameter.name == IETF.RFC.`9207`.Issuer.parameter {
                guard found == nil else { throw .repeatedParameter(parameter.name) }
                found = try IETF.RFC.`9207`.Issuer(parameter.value)
            }
            return found
        }
    }

    public func check(
        issuer expected: IETF.RFC.`9207`.Issuer,
        absence: IETF.RFC.`9207`.Issuer.Absence
    ) throws(IETF.RFC.`6749`.Error) {
        guard let issuer = try issuer else {
            if absence == .forbidden { throw .missingParameter(IETF.RFC.`9207`.Issuer.parameter) }
            return
        }
        guard issuer.uri.value == expected.uri.value else {
            throw .invalidParameter(
                IETF.RFC.`9207`.Issuer.parameter,
                reason: "must be '\(expected.uri.value)', found '\(issuer.uri.value)'"
            )
        }
    }
}
