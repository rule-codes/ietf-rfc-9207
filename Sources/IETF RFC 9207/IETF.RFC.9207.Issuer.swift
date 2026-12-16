public import IETF_RFC_6749

extension IETF.RFC.`9207` {

    @frozen public struct Issuer: Hashable, Sendable {

        public let uri: IETF.RFC.`3986`.URI

        public init(_ uri: IETF.RFC.`3986`.URI) throws(IETF.RFC.`6749`.Error) {
            guard uri.scheme?.value.lowercased() == "https" else {
                throw .invalidParameter(Self.parameter, reason: "must use the https scheme")
            }
            guard uri.query == nil, uri.fragment == nil else {
                throw .invalidParameter(Self.parameter, reason: "must have no query or fragment")
            }
            self.uri = uri
        }
    }
}

extension IETF.RFC.`9207`.Issuer {

    public static let parameter = "iss"

    public init(_ value: String) throws(IETF.RFC.`6749`.Error) {
        let uri: IETF.RFC.`3986`.URI
        do throws(IETF.RFC.`3986`.Error) {
            uri = try IETF.RFC.`3986`.URI(value)
        } catch {
            throw .invalidParameter(Self.parameter, reason: "\(error)")
        }
        try self.init(uri)
    }

    public var parameter: IETF.RFC.`6749`.Parameter {
        .init(name: Self.parameter, value: uri.value)
    }
}

extension IETF.RFC.`9207`.Issuer: CustomStringConvertible {
    public var description: String { uri.value }
}
