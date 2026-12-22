extension IETF.RFC.`3454` {

    public enum Error: Swift.Error, Equatable {

        case prohibited(Unicode.Scalar)

        case unassigned(Unicode.Scalar)

        case bidirectional
    }
}

extension IETF.RFC.`3454`.Error: Swift.Hashable {}
