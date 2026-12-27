extension IETF.RFC.`3454` {

    @frozen public enum Table: Hashable, CaseIterable {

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
        let ranges: [(first: UInt32, last: UInt32)]
        switch self {
        case .b1, .b2, .b3: return scalars(for: scalar) != nil
        case .a1: ranges = Self.a1Ranges
        case .c11: ranges = Self.c11Ranges
        case .c12: ranges = Self.c12Ranges
        case .c21: ranges = Self.c21Ranges
        case .c22: ranges = Self.c22Ranges
        case .c3: ranges = Self.c3Ranges
        case .c4: ranges = Self.c4Ranges
        case .c5: ranges = Self.c5Ranges
        case .c6: ranges = Self.c6Ranges
        case .c7: ranges = Self.c7Ranges
        case .c8: ranges = Self.c8Ranges
        case .c9: ranges = Self.c9Ranges
        case .d1: ranges = Self.d1Ranges
        case .d2: ranges = Self.d2Ranges
        }
        return IETF.RFC.`3454`.entry(of: scalar.value, in: ranges, first: { $0.first }, last: { $0.last }) != nil
    }

    public func mapping(of scalar: Unicode.Scalar) -> [Unicode.Scalar]? {
        scalars(for: scalar)?.compactMap(Unicode.Scalar.init)
    }

    func scalars(for scalar: Unicode.Scalar) -> ArraySlice<UInt32>? {
        let (table, scalars): ([(point: UInt32, start: UInt32, count: UInt32)], [UInt32])
        switch self {
        case .b1: (table, scalars) = (Self.b1Mapping, Self.b1Scalars)
        case .b2: (table, scalars) = (Self.b2Mapping, Self.b2Scalars)
        case .b3: (table, scalars) = (Self.b3Mapping, Self.b3Scalars)
        default: return nil
        }
        return IETF.RFC.`3454`.entry(of: scalar.value, in: table, first: { $0.point }, last: { $0.point })
            .map { scalars.dropFirst(Int($0.start)).prefix(Int($0.count)) }
    }
}
