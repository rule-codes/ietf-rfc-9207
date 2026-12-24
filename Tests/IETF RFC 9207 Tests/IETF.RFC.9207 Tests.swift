import IETF_RFC_9207
import Testing

enum `IETF.RFC.9207 Tests` {}

extension `IETF.RFC.9207 Tests` {
    @Suite struct `RFC Example` {}
    @Suite struct Unit {}
    @Suite struct `Edge Case` {}
}

extension `IETF.RFC.9207 Tests` {

    typealias Issuer = IETF.RFC.`9207`.Issuer

    static func uri(_ string: String) throws(IETF.RFC.`3986`.Error) -> IETF.RFC.`3986`.URI {
        try IETF.RFC.`3986`.URI(string)
    }

    static func response(_ query: String) throws(IETF.RFC.`6749`.Error) -> IETF.RFC.`6749`.Authorization.Response {
        let redirect = try IETF.RFC.`6749`.Authorization.Redirect(query: query)
        guard case .response(let response) = redirect else {
            throw IETF.RFC.`6749`.Error.missingParameter("code")
        }
        return response
    }
}

extension `IETF.RFC.9207 Tests`.`RFC Example` {

    @Test
    func `2 the authorization response names its issuer`() throws {
        let response = try `IETF.RFC.9207 Tests`.response(
            "code=x1848ZT64p4IirMPT0R-X3141MFPTuBX-VFL_cvaplMH58"
                + "&state=ZWVlNDBlYzA1NjdkMDNhYjg3ZjUxZjAyNGQzMTM2NzI"
                + "&iss=https%3A%2F%2Fhonest.as.example"
        )
        #expect(try IETF.RFC.`9207`.Authorization.issuer(in: response)?.uri.value == "https://honest.as.example")
        try IETF.RFC.`9207`.Authorization.check(response, issuer: .init("https://honest.as.example"), absence: .forbidden)
    }
}

extension `IETF.RFC.9207 Tests`.Unit {

    @Test
    func `2 iss is written after the RFC 6749 parameters and before the other extensions`() throws {
        let response = try IETF.RFC.`9207`.Authorization.response(
            code: .init("abc"),
            state: .init("xyz"),
            issuer: .init("https://server.example.com"),
            extensions: [.init(name: "session_state", value: "1")]
        )
        #expect(response.query == "code=abc&state=xyz&iss=https%3A%2F%2Fserver.example.com&session_state=1")
        #expect(try `IETF.RFC.9207 Tests`.response(response.query) == response)
    }

    @Test
    func `2.4 a response without iss passes when absence is allowed`() throws {
        let response = try IETF.RFC.`6749`.Authorization.Response(code: .init("abc"))
        #expect(try IETF.RFC.`9207`.Authorization.issuer(in: response) == nil)
        try IETF.RFC.`9207`.Authorization.check(response, issuer: .init("https://server.example.com"), absence: .allowed)
    }
}

extension `IETF.RFC.9207 Tests`.`Edge Case` {

    @Test
    func `2.4 a response from another issuer is refused`() throws {
        let response = try IETF.RFC.`9207`.Authorization.response(
            code: .init("abc"),
            issuer: .init("https://attacker.example")
        )
        #expect(
            throws: IETF.RFC.`6749`.Error.invalidParameter(
                "iss",
                reason: "must be 'https://honest.as.example', found 'https://attacker.example'"
            )
        ) {
            try IETF.RFC.`9207`.Authorization.check(response, issuer: .init("https://honest.as.example"), absence: .allowed)
        }
    }

    @Test
    func `2.4 a response without iss is refused when absence is forbidden`() throws {
        let response = try IETF.RFC.`6749`.Authorization.Response(code: .init("abc"))
        #expect(throws: IETF.RFC.`6749`.Error.missingParameter("iss")) {
            try IETF.RFC.`9207`.Authorization.check(response, issuer: .init("https://server.example.com"), absence: .forbidden)
        }
    }

    @Test
    func `2.4 the comparison is a simple string comparison`() throws {
        let response = try IETF.RFC.`9207`.Authorization.response(
            code: .init("abc"),
            issuer: .init("https://Server.example.com")
        )
        #expect(throws: IETF.RFC.`6749`.Error.self) {
            try IETF.RFC.`9207`.Authorization.check(response, issuer: .init("https://server.example.com"), absence: .forbidden)
        }
    }

    @Test
    func `2 iss twice is refused`() throws {
        let response = try `IETF.RFC.9207 Tests`.response(
            "code=abc&iss=https%3A%2F%2Fa.example&iss=https%3A%2F%2Fa.example"
        )
        #expect(throws: IETF.RFC.`6749`.Error.repeatedParameter("iss")) {
            try IETF.RFC.`9207`.Authorization.issuer(in: response)
        }
    }

    @Test
    func `2 an issuer that is not https or has a query is refused`() {
        #expect(throws: IETF.RFC.`6749`.Error.invalidParameter("iss", reason: "must use the https scheme")) {
            try `IETF.RFC.9207 Tests`.Issuer("http://server.example.com")
        }
        #expect(throws: IETF.RFC.`6749`.Error.invalidParameter("iss", reason: "must have no query or fragment")) {
            try `IETF.RFC.9207 Tests`.Issuer("https://server.example.com?a=b")
        }
    }

    @Test
    func `2 an extension named iss is refused when the initializer writes iss`() {
        #expect(throws: IETF.RFC.`6749`.Error.repeatedParameter("iss")) {
            try IETF.RFC.`9207`.Authorization.response(
                code: .init("abc"),
                issuer: .init("https://server.example.com"),
                extensions: [.init(name: "iss", value: "https://server.example.com")]
            )
        }
    }
}

extension `IETF.RFC.9207 Tests`.`RFC Example` {

    @Test
    func `2_2 the error response names its issuer`() throws {
        let query =
            "error=access_denied"
            + "&state=N2JjNGJhY2JiZjRhYzA3MGJkMzNmMDE5OWJhZmJhZjA"
            + "&iss=https%3A%2F%2Fhonest.as.example"
        let redirect = try IETF.RFC.`6749`.Authorization.Redirect(query: query)
        guard case .error(let error) = redirect else {
            Issue.record("expected an error response, got \(redirect)")
            return
        }
        let issuer = try `IETF.RFC.9207 Tests`.Issuer("https://honest.as.example")
        #expect(try IETF.RFC.`9207`.Authorization.issuer(in: error) == issuer)
        try IETF.RFC.`9207`.Authorization.check(error, issuer: issuer, absence: .forbidden)
        let written = try IETF.RFC.`9207`.Authorization.error(
            code: .accessDenied,
            state: .init("N2JjNGJhY2JiZjRhYzA3MGJkMzNmMDE5OWJhZmJhZjA"),
            issuer: issuer
        )
        #expect(written.query == query)
    }
}

extension `IETF.RFC.9207 Tests`.`Edge Case` {

    @Test
    func `2_4 an error response from another issuer or without a promised iss is refused`() throws {
        let honest = try `IETF.RFC.9207 Tests`.Issuer("https://honest.as.example")
        let foreign = try IETF.RFC.`9207`.Authorization.error(
            code: .accessDenied,
            issuer: .init("https://attacker.example")
        )
        #expect(throws: IETF.RFC.`6749`.Error.self) {
            try IETF.RFC.`9207`.Authorization.check(foreign, issuer: honest, absence: .allowed)
        }
        let unnamed = try IETF.RFC.`6749`.Authorization.Error(code: .accessDenied)
        try IETF.RFC.`9207`.Authorization.check(unnamed, issuer: honest, absence: .allowed)
        #expect(throws: IETF.RFC.`6749`.Error.missingParameter("iss")) {
            try IETF.RFC.`9207`.Authorization.check(unnamed, issuer: honest, absence: .forbidden)
        }
    }
}
