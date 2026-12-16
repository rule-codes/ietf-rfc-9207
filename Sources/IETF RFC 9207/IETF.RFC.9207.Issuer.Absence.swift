public import IETF_RFC

extension IETF.RFC.`9207`.Issuer {

    @frozen public enum Absence: Hashable, Sendable, CaseIterable {

        case allowed

        case forbidden
    }
}
