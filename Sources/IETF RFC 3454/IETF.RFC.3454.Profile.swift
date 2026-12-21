internal import Unicode_Normalization

extension IETF.RFC.`3454` {

    @frozen public struct Profile: Sendable, Hashable {

        public let mappings: [Mapping]

        public let normalized: Bool

        public let prohibited: [IETF.RFC.`3454`.Table]

        public let bidirectional: Bool

        public let unassigned: IETF.RFC.`3454`.Table

        public init(
            mappings: [Mapping],
            normalized: Bool,
            prohibited: [IETF.RFC.`3454`.Table],
            bidirectional: Bool,
            unassigned: IETF.RFC.`3454`.Table
        ) {
            self.mappings = mappings
            self.normalized = normalized
            self.prohibited = prohibited
            self.bidirectional = bidirectional
            self.unassigned = unassigned
        }
    }
}

extension IETF.RFC.`3454`.Profile {

    public func prepare(_ string: String, as strings: Strings) throws(IETF.RFC.`3454`.Error) -> String {
        let mapped = try map(string, as: strings)
        let output = normalized ? Unicode.Normalization.Form.kc.normalize(mapped) : mapped
        for scalar in output {
            if prohibits(scalar) { throw .prohibited(scalar) }
            if strings == .stored, unassigned.contains(scalar) { throw .unassigned(scalar) }
        }
        if bidirectional { try Self.check(output) }
        var view = String.UnicodeScalarView()
        view.append(contentsOf: output)
        return String(view)
    }

    func map(_ string: String, as strings: Strings) throws(IETF.RFC.`3454`.Error) -> [Unicode.Scalar] {
        var mapped: [Unicode.Scalar] = []
        for scalar in string.unicodeScalars {
            if strings == .stored, unassigned.contains(scalar) { throw .unassigned(scalar) }
            mapped.append(contentsOf: map(scalar) ?? [scalar])
        }
        return mapped
    }

    func prohibits(_ scalar: Unicode.Scalar) -> Bool {
        prohibited.contains { $0.contains(scalar) }
    }

    func map(_ scalar: Unicode.Scalar) -> [Unicode.Scalar]? {
        for mapping in mappings where mapping.table.contains(scalar) {
            return mapping.replacement ?? mapping.table.mapping(of: scalar)
        }
        return nil
    }

    static func check(_ scalars: [Unicode.Scalar]) throws(IETF.RFC.`3454`.Error) {
        if let scalar = scalars.first(where: IETF.RFC.`3454`.Table.c8.contains) { throw .prohibited(scalar) }
        guard scalars.contains(where: IETF.RFC.`3454`.Table.d1.contains) else { return }
        guard !scalars.contains(where: IETF.RFC.`3454`.Table.d2.contains),
            let first = scalars.first, IETF.RFC.`3454`.Table.d1.contains(first),
            let last = scalars.last, IETF.RFC.`3454`.Table.d1.contains(last)
        else { throw .bidirectional }
    }
}
