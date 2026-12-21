extension IETF.RFC.`3454` {

    public enum Error: Swift.Error, Sendable, Equatable {

        case prohibited(Unicode.Scalar)

        case unassigned(Unicode.Scalar)

        case bidirectional
    }
}
