extension IETF.RFC.`3454` {

    @frozen public enum Table: Sendable, Hashable, CaseIterable {

        case a1

        case b1

        case b2

        case b3

        case c11

        case c12

        case c21

        case c22

        case c3

        case c4

        case c5

        case c6

        case c7

        case c8

        case c9

        case d1

        case d2
    }
}

extension IETF.RFC.`3454`.Table {

    public func contains(_ scalar: Unicode.Scalar) -> Bool {
        switch self {
        case .b1, .b2, .b3:
            return scalars(for: scalar) != nil

        default:
            return IETF.RFC.`3454`.entry(of: scalar.value, in: ranges, width: 2, last: 1) != nil
        }
    }

    public func mapping(of scalar: Unicode.Scalar) -> [Unicode.Scalar]? {
        scalars(for: scalar)?.compactMap(Unicode.Scalar.init)
    }

    func scalars(for scalar: Unicode.Scalar) -> ArraySlice<UInt32>? {
        let (table, scalars): ([UInt32], [UInt32])
        switch self {
        case .b1: (table, scalars) = (Self.b1Mapping, Self.b1Scalars)
        case .b2: (table, scalars) = (Self.b2Mapping, Self.b2Scalars)
        case .b3: (table, scalars) = (Self.b3Mapping, Self.b3Scalars)
        default: return nil
        }
        guard let entry = IETF.RFC.`3454`.entry(of: scalar.value, in: table, width: 3, last: 0) else { return nil }
        let start = Int(table[entry + 1])
        return scalars[start..<start + Int(table[entry + 2])]
    }

    var ranges: [UInt32] {
        switch self {
        case .a1: Self.a1Ranges
        case .c11: Self.c11Ranges
        case .c12: Self.c12Ranges
        case .c21: Self.c21Ranges
        case .c22: Self.c22Ranges
        case .c3: Self.c3Ranges
        case .c4: Self.c4Ranges
        case .c5: Self.c5Ranges
        case .c6: Self.c6Ranges
        case .c7: Self.c7Ranges
        case .c8: Self.c8Ranges
        case .c9: Self.c9Ranges
        case .d1: Self.d1Ranges
        case .d2: Self.d2Ranges
        case .b1, .b2, .b3: []
        }
    }
}
