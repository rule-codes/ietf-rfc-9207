#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_9207
    import Testing

    extension Allocations {
        @Test
        func `an issuer read from text holds the text and its parts`() {
            Self.record("IETF.RFC.`9207`.Issuer.init(_: String)", expected: 3) {
                do {
                    Benchmark.consume(try IETF.RFC.`9207`.Issuer("https://server.example.com"))
                } catch {}
            }
        }
    }
#endif
